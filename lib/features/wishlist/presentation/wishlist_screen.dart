import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/gd_theme.dart';
import '../../../core/i18n/strings.dart';
import '../../../core/widgets/gd_widgets.dart';
import '../../catalog/presentation/widgets/product_card_tile.dart';
import '../application/wishlist_controller.dart';
import 'wishlist_text.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(wishlistProductsProvider);
    final controller = ref.read(wishlistProductsProvider.notifier);
    return Scaffold(
      appBar: GdHeader(title: WishlistText.title.of(context)),
      body: products.when(
        skipLoadingOnRefresh: false,
        loading: () => const GdLoading(),
        error: (error, _) => GdErrorView(
          error: error,
          onRetry: () => ref.invalidate(wishlistProductsProvider),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () async {
            ref.read(wishlistProvider.notifier).refresh();
            await controller.refresh();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (list.items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: GdEmptyView(
                    icon: Icons.favorite_border_rounded,
                    title: WishlistText.emptyTitle.of(context),
                    body: WishlistText.emptyBody.of(context),
                    action: GdButton(
                      label: WishlistText.browse.of(context),
                      onPressed: () => context.go('/catalog'),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    GdSpace.page,
                    8,
                    GdSpace.page,
                    24,
                  ),
                  sliver: SliverGrid.builder(
                    gridDelegate: productGridDelegate(context),
                    itemCount: list.items.length,
                    itemBuilder: (context, index) {
                      final product = list.items[index];
                      return ProductCardTile(
                        key: ValueKey(product.id),
                        product: product,
                        wishlistEntry: true,
                      );
                    },
                  ),
                ),
              if (list.hasMore)
                SliverToBoxAdapter(
                  child: Center(
                    child: TextButton(
                      onPressed: list.loadingMore ? null : controller.loadMore,
                      child: list.loadingMore
                          ? const CircularProgressIndicator()
                          : Text(
                              list.moreError == null
                                  ? WishlistText.loadMore.of(context)
                                  : Strings.retry.of(context),
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
