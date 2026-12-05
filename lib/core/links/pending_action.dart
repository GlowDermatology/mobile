import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Something a guest wanted to do before being asked to sign in.
/// Replayed once after sign-in succeeds.
sealed class PendingAction {
  const PendingAction();
}

class PendingAddToCart extends PendingAction {
  const PendingAddToCart(this.productId);
  final int productId;
}

class PendingSaveToWishlist extends PendingAction {
  const PendingSaveToWishlist(this.productId);
  final int productId;
}

class PendingActionController extends Notifier<PendingAction?> {
  @override
  PendingAction? build() => null;
  void set(PendingAction action) => state = action;
  void cancel(PendingAction action) {
    if (ref.mounted && identical(state, action)) state = null;
  }

  PendingAction? take() {
    final a = state;
    state = null;
    return a;
  }
}

final pendingActionProvider =
    NotifierProvider<PendingActionController, PendingAction?>(
      PendingActionController.new,
    );
