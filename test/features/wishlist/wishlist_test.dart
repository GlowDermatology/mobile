import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow_derma/app/app.dart';
import 'package:glow_derma/app/providers.dart';
import 'package:glow_derma/core/device/device_identity.dart';
import 'package:glow_derma/core/i18n/tr.dart';
import 'package:glow_derma/core/links/deep_links.dart';
import 'package:glow_derma/core/links/pending_action.dart';
import 'package:glow_derma/core/network/api_client.dart';
import 'package:glow_derma/core/network/api_exception.dart';
import 'package:glow_derma/core/network/json.dart';
import 'package:glow_derma/core/storage/secure_store.dart';
import 'package:glow_derma/features/auth/application/session_controller.dart';
import 'package:glow_derma/features/auth/data/auth_models.dart';
import 'package:glow_derma/features/cart/application/cart_controller.dart';
import 'package:glow_derma/features/cart/data/cart_models.dart';
import 'package:glow_derma/features/catalog/data/catalog_api.dart';
import 'package:glow_derma/features/catalog/data/catalog_models.dart';
import 'package:glow_derma/features/notifications/data/unread_count.dart';
import 'package:glow_derma/features/settings/data/public_settings.dart';
import 'package:glow_derma/features/wishlist/application/wishlist_controller.dart';
import 'package:glow_derma/features/wishlist/data/wishlist_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/scripted_adapter.dart';
import '../auth/fakes.dart' as auth;
import '../catalog/catalog_models_test.dart' show cardJson;
import '../catalog/fakes.dart';

class _Session extends auth.FakeSession {
  void signOutLocally() => state = const AuthState(signedIn: false);

  @override
  Future<void> registerDevice({
    String? fcmToken,
    bool pushEnabled = false,
  }) async {}
}

class _NoLinks extends DeepLinks {
  @override
  void start(void Function(String) go) {}
}

class _DelayedWishlist implements WishlistApi {
  final saved = <int>{7};
  final writes = <(int, bool)>[];
  var response = Completer<void>();

  @override
  Future<Set<int>> ids() async => {...saved};

  @override
  Future<Never> products(int page) => throw UnimplementedError();

  @override
  Future<void> setSaved(int productId, bool saved) {
    writes.add((productId, saved));
    return response.future;
  }
}

void main() {
  test('a failed write restores the heart and a stale write cannot update the next session', () async {
    final session = _Session();
    final api = _DelayedWishlist();
    final container = ProviderContainer.test(
      overrides: [
        sessionProvider.overrideWith(() => session),
        wishlistApiProvider.overrideWithValue(api),
      ],
    );
    container.read(sessionProvider);
    await session.signedIn(auth.tokens());
    expect((await container.read(wishlistProvider.future)).ids, {7});
    final controller = container.read(wishlistProvider.notifier);

    final remove = controller.setSaved(7);
    expect(container.read(wishlistProvider).requireValue.ids, isEmpty);
    await controller.setSaved(7);
    expect(api.writes, [(7, false)]);
    const failure = ApiException(status: 500, code: 'error', message: 'Failed');
    final rejected = expectLater(remove, throwsA(same(failure)));
    api.response.completeError(failure);
    await rejected;
    expect(container.read(wishlistProvider).requireValue.ids, {7});

    api.response = Completer<void>();
    final save = controller.setSaved(8);
    expect(container.read(wishlistProvider).requireValue.ids, {7, 8});
    session.signOutLocally();
    expect((await container.read(wishlistProvider.future)).ids, isEmpty);
    api.saved
      ..clear()
      ..add(9);
    await session.signedIn(auth.tokens('Another customer'));
    expect((await container.read(wishlistProvider.future)).ids, {9});
    api.response.completeError(failure);
    await save;
    expect(container.read(wishlistProvider).requireValue.ids, {9});
  });

  testWidgets(
    'guest save resumes after sign-in, then wishlist can add to cart and remove',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      tester.view.physicalSize = const Size(400, 1100);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final catalogCard = cardJson(id: 7)..['main_image_url'] = null;
      final catalog = FakeCatalogApi(
        detail: ProductDetail.fromJson(catalogCard),
      )..pagesFor = (_, _) => pageOf([7], page: 1, pageCount: 1);
      final authApi = auth.FakeAuthApi()
        ..answer('login', LoginSignedIn(auth.tokens()));
      final saved = <int>{};
      final adapter = ScriptedAdapter((request) {
        switch ((request.method, request.path)) {
          case ('GET', 'me/wishlist/ids/'):
            return ScriptedAdapter.json(200, {'ids': saved.toList()});
          case ('PUT', 'me/wishlist/7/'):
            final added = saved.add(7);
            return ScriptedAdapter.json(added ? 201 : 200, {'product_id': 7});
          case ('DELETE', 'me/wishlist/7/'):
            saved.remove(7);
            return ScriptedAdapter.json(204, {});
          case ('GET', 'me/wishlist/'):
            return ScriptedAdapter.json(200, {
              'results': [if (saved.contains(7)) catalogCard],
              'count': saved.length,
              'page': request.queryParameters['page'],
              'page_size': 20,
              'page_count': 1,
            });
          case ('POST', 'cart/items/'):
            return ScriptedAdapter.json(200, {
              'items': [
                {'product_id': 7, 'quantity': 1},
              ],
              'item_count': 1,
              'quantity_total': 1,
            });
          default:
            return ScriptedAdapter.json(200, {});
        }
      });
      final container = ProviderContainer.test(
        overrides: [
          languageProvider.overrideWith(FakeLanguage.new),
          cartProvider.overrideWith(() => FakeCart(Cart.empty)),
          catalogApiProvider.overrideWithValue(catalog),
          unreadCountProvider.overrideWith(() => FakeUnread(0)),
          publicSettingsProvider.overrideWith(
            (ref) async => const PublicSettings({'terms_version': '2026-10'}),
          ),
          sessionProvider.overrideWith(_Session.new),
          authApiProvider.overrideWithValue(authApi),
          prefsProvider.overrideWithValue(prefs),
          deepLinksProvider.overrideWithValue(_NoLinks()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              device: DeviceIdentity(
                id: 'test-device',
                platform: 'android',
                appVersion: '1.0.0',
                model: 'Pixel',
                os: 'Android',
              ),
              tokens: TokenStore(secureStorage),
              language: () => AppLanguage.uz,
              baseUrl: 'https://api.test/api/v1/',
              adapter: adapter,
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const GlowDermaApp(),
        ),
      );
      await tester.pumpAndSettle();

      Future<void> tap(String id) async {
        await tester.tap(find.bySemanticsIdentifier(id));
        await tester.pumpAndSettle();
      }

      Future<void> enter(String id, String value) async {
        final field = find.descendant(
          of: find.bySemanticsIdentifier(id),
          matching: find.byType(EditableText),
        );
        await tester.enterText(field, value);
        await tester.pumpAndSettle();
      }

      await tap('catalog.product.7');
      await tap('wishlist.toggle.7');
      expect(
        container.read(pendingActionProvider),
        isA<PendingSaveToWishlist>(),
      );
      await tap('auth.close');
      expect(container.read(pendingActionProvider), isNull);
      expect(adapter.requests, isEmpty);

      await tap('wishlist.toggle.7');
      await tap('auth.channel.phone');
      await enter('auth.phone', '901234567');
      await enter('auth.password', 'Malika2026!');
      await tap('auth.signIn');
      expect(container.read(pendingActionProvider), isNull);
      expect(saved, {7});
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      expect(
        adapter.requests.where((request) => request.method == 'PUT').length,
        1,
      );

      await tap('product.back');
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
      await tap('home.wishlist');
      await tap('catalog.add.7');
      final cartAdd = adapter.requests.singleWhere(
        (r) => r.path == 'cart/items/',
      );
      expect(asJson(cartAdd.data), {'product_id': 7, 'quantity': 1});
      expect(cartAdd.headers['Idempotency-Key'], isNotEmpty);
      expect(saved, {7});
      await tap('wishlist.remove.7');
      expect(find.text('Hali hech narsa saqlanmagan'), findsOneWidget);
      expect(saved, isEmpty);
      expect(
        adapter.requests.singleWhere((r) => r.method == 'DELETE').path,
        'me/wishlist/7/',
      );
    },
  );
}
