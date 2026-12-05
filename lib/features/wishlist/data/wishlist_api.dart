import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/json.dart';
import '../../../core/network/page.dart';
import '../../catalog/data/catalog_models.dart';

/// The customer's saved products (customer API §2.16).
class WishlistApi {
  WishlistApi(this._api);
  final ApiClient _api;

  Future<Set<int>> ids() async {
    final ids = asJson(await _api.get('me/wishlist/ids/'))['ids'];
    return ids is List ? ids.map(asIntOrNull).whereType<int>().toSet() : {};
  }

  Future<Page<ProductCard>> products(int page) async => Page.fromJson(
    asJson(await _api.get('me/wishlist/', query: {'page': page})),
    ProductCard.fromJson,
  );

  Future<void> setSaved(int productId, bool saved) async {
    final path = 'me/wishlist/$productId/';
    if (saved) {
      await _api.put(path);
    } else {
      await _api.delete(path);
    }
  }
}

final wishlistApiProvider = Provider<WishlistApi>(
  (ref) => WishlistApi(ref.watch(apiClientProvider)),
);
