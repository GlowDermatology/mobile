import 'package:flutter/material.dart';

/// Semantic colors for Flutter controls and Glow Derma widgets.
@immutable
class GdColors extends ThemeExtension<GdColors> {
  const GdColors({
    required this.primary,
    required this.accentInk,
    required this.selectionTint,
    required this.onPrimary,
    required this.surface,
    required this.surfaceRaised,
    required this.ink,
    required this.inkMuted,
    required this.line,
    required this.lineStrong,
    required this.nav,
    required this.navInk,
    required this.navInkMuted,
    required this.banner,
    required this.bannerInk,
    required this.bannerInkSoft,
    required this.imageWell,
    required this.skeleton,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerStrong,
    required this.dangerSoft,
    required this.warning,
    required this.warningSoft,
    required this.scrim,
    required this.onDanger,
    required this.shadow,
    this.solidNavSelection = false,
    this.logoBackgroundOverride,
    this.logoMarkOverride,
    this.bannerOverlayOverride,
    this.bannerOverlayStartAlpha = 0.80,
    this.onAccentOverride,
    this.mediaBackground = const Color(0xFF101B17),
    this.onMedia = const Color(0xFFEAF6EF),
  });

  final Color primary, accentInk, selectionTint, onPrimary;
  final Color surface, surfaceRaised, ink, inkMuted, line, lineStrong;
  final Color nav, navInk, navInkMuted, banner, bannerInk, bannerInkSoft;
  final Color imageWell, skeleton;
  final Color success,
      successSoft,
      danger,
      dangerStrong,
      dangerSoft,
      warning,
      warningSoft,
      scrim;
  final Color onDanger, shadow, mediaBackground, onMedia;
  final bool solidNavSelection;
  final Color? logoBackgroundOverride, logoMarkOverride, bannerOverlayOverride;
  final Color? onAccentOverride;
  final double bannerOverlayStartAlpha;

  Color get navSelectedFill => solidNavSelection ? primary : selectionTint;
  Color get navSelectedLabel => solidNavSelection ? primary : accentInk;
  Color get navSelectedInk => solidNavSelection ? onPrimary : accentInk;
  Color get logoBackground => logoBackgroundOverride ?? banner;
  Color get logoMark => logoMarkOverride ?? bannerInk;
  Color get bannerOverlay => bannerOverlayOverride ?? banner;

  Color get onAccent => onAccentOverride ?? onPrimary;

  Color get gold => primary;
  Color get goldInk => accentInk;
  Color get goldSoft => selectionTint;
  Color get onGold => onPrimary;

  @override
  GdColors copyWith() => this;

  @override
  GdColors lerp(ThemeExtension<GdColors>? other, double t) =>
      t < 0.5 || other is! GdColors ? this : other;
}

extension GdThemeContext on BuildContext {
  GdColors get gd => Theme.of(this).extension<GdColors>()!;
  GdText get gdText => GdText(gd);
}

/// The type scale of `globals.css`: Cormorant Garamond for display sizes (24 px
/// and up), Manrope for everything else.
@immutable
class GdText {
  const GdText(this.c);
  final GdColors c;

  static const display = 'CormorantGaramond';
  static const body = 'Manrope';

  static TextStyle _style(
    String family,
    double size,
    double height,
    FontWeight weight,
    Color color, {
    double spacing = 0,
  }) => TextStyle(
    fontFamily: family,
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    letterSpacing: spacing,
    color: color,
  );

  TextStyle get displayLg =>
      _style(display, 34, 40, FontWeight.w600, c.ink, spacing: -0.34);
  TextStyle get title => _style(display, 26, 32, FontWeight.w600, c.ink);
  TextStyle get heading => _style(body, 18, 24, FontWeight.w700, c.ink);
  TextStyle get subheading => _style(body, 16, 22, FontWeight.w600, c.ink);
  TextStyle get bodyMd => _style(body, 15, 22, FontWeight.w400, c.ink);
  TextStyle get bodySm => _style(body, 13, 18, FontWeight.w400, c.inkMuted);
  TextStyle get label => _style(body, 14, 18, FontWeight.w600, c.ink);
  TextStyle get caption => _style(body, 12, 16, FontWeight.w500, c.inkMuted);
  TextStyle get overline =>
      _style(body, 11, 14, FontWeight.w700, c.inkMuted, spacing: 0.88);
  TextStyle get price => _style(body, 17, 22, FontWeight.w700, c.ink);
  TextStyle get priceLg =>
      _style(body, 24, 30, FontWeight.w800, c.ink, spacing: -0.24);
}
