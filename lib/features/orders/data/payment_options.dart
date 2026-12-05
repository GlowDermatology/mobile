import '../../settings/data/public_settings.dart';

/// One provider row of the payment screen: always offered, usable only when
/// the order total is inside the provider's range (`payment_limits`).
class ProviderOption {
  const ProviderOption({
    required this.provider,
    this.limit,
    this.enabled = true,
  });
  final String provider;

  /// The provider's range, when it has one.
  final PaymentLimit? limit;
  final bool enabled;
}

/// [providers] in the server's order, each marked disabled when [total] is
/// outside its limit. Nothing is hidden.
List<ProviderOption> providerOptions(
  List<String> providers,
  Map<String, PaymentLimit> limits,
  int total,
) => [
  for (final p in providers)
    ProviderOption(
      provider: p,
      limit: limits[p],
      enabled: limits[p]?.allows(total) ?? true,
    ),
];

/// The provider to preselect: the user's [chosen] one, else the order's
/// [current] one, else the first; disabled options are always skipped.
/// Null when no option is usable.
String? defaultProvider(
  List<ProviderOption> options, {
  String? chosen,
  String? current,
}) {
  bool usable(String? p) =>
      p != null && options.any((o) => o.provider == p && o.enabled);
  if (usable(chosen)) return chosen;
  if (usable(current)) return current;
  for (final o in options) {
    if (o.enabled) return o.provider;
  }
  return null;
}
