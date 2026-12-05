import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/page.dart';
import '../../auth/application/session_controller.dart';
import '../../catalog/data/catalog_models.dart';
import '../../loyalty/application/paged.dart';
import '../data/wishlist_api.dart';

typedef WishlistState = ({Set<int> ids, Set<int> pending});

/// Shared by the catalog hearts, product details, and saved list.
class WishlistController extends AsyncNotifier<WishlistState> {
  final _writing = <int>{};
  int _generation = 0;

  @override
  Future<WishlistState> build() async {
    ref.onDispose(() {
      _generation++;
      _writing.clear();
    });
    final signedIn = ref.watch(sessionProvider.select((s) => s.signedIn));
    final ids = signedIn ? await ref.watch(wishlistApiProvider).ids() : <int>{};
    return (ids: ids, pending: <int>{});
  }

  void refresh() {
    if (_writing.isEmpty && !state.isLoading) ref.invalidateSelf();
  }

  /// A null target toggles the loaded state. Explicit save and remove actions
  /// remain available even if the initial read fails.
  Future<void> setSaved(int productId, {bool? saved}) async {
    final generation = _generation;
    if (!ref.read(sessionProvider).signedIn || !_writing.add(productId)) return;

    bool isCurrent() =>
        ref.mounted &&
        generation == _generation &&
        ref.read(sessionProvider).signedIn;

    bool? wasSaved;
    try {
      if (state.isLoading || !state.hasValue) {
        try {
          await future;
        } on Object {
          if (saved == null) rethrow;
        }
      }
      if (!isCurrent()) return;
      wasSaved = state.value?.ids.contains(productId);
      final target = saved ?? !(wasSaved ?? false);
      _update(productId, target);
      await ref.read(wishlistApiProvider).setSaved(productId, target);
      if (isCurrent()) ref.invalidate(wishlistProductsProvider);
    } on Object {
      if (!isCurrent()) return;
      if (wasSaved != null) _update(productId, wasSaved);
      rethrow;
    } finally {
      if (isCurrent()) {
        _writing.remove(productId);
        final current = state.value;
        if (current != null) {
          state = AsyncData((ids: current.ids, pending: {..._writing}));
        } else {
          refresh();
        }
      }
    }
  }

  void _update(int productId, bool saved) {
    final current = state.value;
    if (current == null) return;
    final ids = {...current.ids};
    if (saved) {
      ids.add(productId);
    } else {
      ids.remove(productId);
    }
    state = AsyncData((ids: ids, pending: {..._writing}));
  }
}

final wishlistProvider =
    AsyncNotifierProvider<WishlistController, WishlistState>(
      WishlistController.new,
      retry: (_, _) => null,
    );

class WishlistProductsController extends PagedNotifier<ProductCard> {
  @override
  Future<PagedState<ProductCard>> build() {
    ref.watch(languageProvider);
    return super.build();
  }

  @override
  Future<Page<ProductCard>> fetchPage(int page) =>
      ref.read(wishlistApiProvider).products(page);

  @override
  int keyOf(ProductCard item) => item.id;
}

final wishlistProductsProvider =
    AsyncNotifierProvider.autoDispose<
      WishlistProductsController,
      PagedState<ProductCard>
    >(WishlistProductsController.new, retry: (_, _) => null);
