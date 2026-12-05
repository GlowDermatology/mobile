import 'package:flutter_test/flutter_test.dart';
import 'package:glow_derma/features/orders/data/payment_options.dart';
import 'package:glow_derma/features/settings/data/public_settings.dart';

void main() {
  const limits = {'alifpay': PaymentLimit(min: 500, max: 200000000)};
  const all = ['click', 'payme', 'uzum', 'alifpay'];

  group('providerOptions', () {
    test('keeps the server order and enables everything inside the range', () {
      final o = providerOptions(all, limits, 784400);
      expect(o.map((e) => e.provider), all);
      expect(o.every((e) => e.enabled), isTrue);
      expect(o.last.limit?.max, 200000000);
      expect(o.first.limit, isNull);
    });

    test('a total outside the range disables the provider, never hides it', () {
      final low = providerOptions(all, limits, 499);
      expect(low.map((e) => e.provider), all);
      expect(low.last.enabled, isFalse);
      expect(low.take(3).every((e) => e.enabled), isTrue);
      final high = providerOptions(all, limits, 200000001);
      expect(high.last.enabled, isFalse);
    });

    test('the bounds themselves are allowed', () {
      expect(providerOptions(all, limits, 500).last.enabled, isTrue);
      expect(providerOptions(all, limits, 200000000).last.enabled, isTrue);
    });

    test('no limits means everything is enabled', () {
      expect(providerOptions(all, const {}, 1).every((e) => e.enabled), isTrue);
    });
  });

  group('defaultProvider', () {
    test('the first enabled one; the order provider and the choice win', () {
      final o = providerOptions(all, limits, 784400);
      expect(defaultProvider(o), 'click');
      expect(defaultProvider(o, current: 'uzum'), 'uzum');
      expect(defaultProvider(o, chosen: 'alifpay', current: 'uzum'), 'alifpay');
    });

    test('a disabled provider is never the default', () {
      final o = providerOptions(['alifpay', 'click'], limits, 100);
      expect(defaultProvider(o), 'click');
      expect(defaultProvider(o, chosen: 'alifpay'), 'click');
      expect(defaultProvider(o, current: 'alifpay'), 'click');
    });

    test('null when nothing is usable', () {
      final o = providerOptions(['alifpay'], limits, 100);
      expect(defaultProvider(o), isNull);
      expect(defaultProvider(const []), isNull);
    });

    test('an unlisted choice is ignored', () {
      final o = providerOptions(['click'], const {}, 1000);
      expect(defaultProvider(o, chosen: 'payme'), 'click');
    });
  });
}
