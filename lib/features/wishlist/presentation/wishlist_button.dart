import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router.dart';
import '../../../app/theme/gd_colors.dart';
import '../../../core/links/pending_action.dart';
import '../../../core/widgets/gd_widgets.dart';
import '../../auth/application/session_controller.dart';
import '../application/wishlist_controller.dart';
import 'wishlist_text.dart';

class WishlistButton extends ConsumerWidget {
  const WishlistButton({
    super.key,
    required this.productId,
    required this.name,
    this.removeOnly = false,
  });

  final int productId;
  final String name;
  final bool removeOnly;

  Future<void> _press(BuildContext context, WidgetRef ref) async {
    if (!ref.read(sessionProvider).signedIn) {
      final action = PendingSaveToWishlist(productId);
      final pending = ref.read(pendingActionProvider.notifier);
      pending.set(action);
      showSnack(context, WishlistText.signInToSave.of(context));
      await goSignIn(context);
      pending.cancel(action);
      return;
    }
    try {
      final state = ref.read(wishlistProvider);
      if (!removeOnly && state.hasError && !state.hasValue) {
        ref.invalidate(wishlistProvider);
      }
      await ref
          .read(wishlistProvider.notifier)
          .setSaved(productId, saved: removeOnly ? false : null);
      tick();
    } on Object catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(sessionProvider.select((s) => s.signedIn));
    final (saved, busy) = signedIn
        ? ref.watch(
            wishlistProvider.select((s) {
              final value = s.value;
              return (
                value?.ids.contains(productId) ?? false,
                value?.pending.contains(productId) == true ||
                    (!removeOnly && s.isLoading),
              );
            }),
          )
        : (false, false);
    final label =
        (removeOnly || saved ? WishlistText.remove : WishlistText.save).fmt(
          context,
          {'name': name},
        );
    final c = context.gd;
    return Semantics(
      identifier: 'wishlist.${removeOnly ? 'remove' : 'toggle'}.$productId',
      toggled: removeOnly ? null : saved,
      child: IconButton.filled(
        tooltip: label,
        style: IconButton.styleFrom(
          backgroundColor: c.surfaceRaised,
          foregroundColor: saved && !removeOnly ? c.goldInk : c.ink,
          disabledBackgroundColor: c.surfaceRaised,
          disabledForegroundColor: c.inkMuted,
        ),
        onPressed: busy ? null : () => _press(context, ref),
        icon: Icon(
          removeOnly
              ? Icons.delete_outline_rounded
              : (saved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded),
          size: 21,
        ),
      ),
    );
  }
}
