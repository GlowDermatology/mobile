import 'package:flutter/material.dart';

import 'gd_colors.dart';
import 'gd_legacy_palette.dart';

typedef GdPaletteVariant = ({String name, GdColors colors});

class GdPalette {
  const GdPalette(this.id, {required this.light, required this.dark});

  final String id;
  final GdPaletteVariant light, dark;

  GdPaletteVariant variant(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

final gdDefaultPalette = GdPalette(
  'mint-pine',
  light: _variant(
    'Mint & Pine',
    0xEFF8F3,
    0xFFFFFF,
    0xDCEFE4,
    0x1B624D,
    0x172D25,
    0x174C3D,
  ),
  dark: _variant(
    'Pine & Mist',
    0x101B17,
    0x192922,
    0x233D32,
    0x89D7B5,
    0xEAF6EF,
    0x204438,
    dark: true,
  ),
);

final gdPalettes = List<GdPalette>.unmodifiable([
  gdDefaultPalette,
  GdPalette(
    'jade',
    light: _variant(
      'Porcelain & Jade',
      0xF7FAFB,
      0xFFFFFF,
      0xDDF3F0,
      0x006B63,
      0x172A2D,
      0x124641,
    ),
    dark: _variant(
      'Graphite & Jade',
      0x10181C,
      0x19262C,
      0x203B40,
      0x75D8CC,
      0xEAF5F6,
      0x174047,
      dark: true,
    ),
  ),
  GdPalette(
    'sage',
    light: _variant(
      'Soft Sage',
      0xF1F4EC,
      0xFFFFFF,
      0xE0E9D9,
      0x4A6545,
      0x252F24,
      0x394E35,
    ),
    dark: _variant(
      'Moss & Sage',
      0x171C16,
      0x22291F,
      0x343F2F,
      0xBCD3A2,
      0xEEF3E8,
      0x3B4932,
      dark: true,
    ),
  ),
  GdPalette(
    'lilac',
    light: _variant(
      'Cool Lilac',
      0xF7F4FA,
      0xFFFFFF,
      0xEDE4F6,
      0x654887,
      0x2B2435,
      0x46325D,
    ),
    dark: _variant(
      'Aubergine & Lilac',
      0x1A1521,
      0x261E30,
      0x392D49,
      0xD6B8F3,
      0xF3ECFA,
      0x3A2A50,
      dark: true,
    ),
  ),
  GdPalette(
    'legacy',
    light: (name: 'Legacy', colors: gdLegacyPalette.light),
    dark: (name: 'Legacy', colors: gdLegacyPalette.dark),
  ),
]);

GdPalette gdPaletteForId(String? id) => gdPalettes.firstWhere(
  (palette) => palette.id == id,
  orElse: () => gdDefaultPalette,
);

GdPaletteVariant _variant(
  String name,
  int canvasRgb,
  int surfaceRgb,
  int selectionRgb,
  int primaryRgb,
  int textRgb,
  int bannerRgb, {
  bool dark = false,
}) {
  Color rgb(int value) => Color(0xFF000000 | value);
  final canvas = rgb(canvasRgb);
  final surface = rgb(surfaceRgb);
  final selected = rgb(selectionRgb);
  final primary = rgb(primaryRgb);
  final ink = rgb(textRgb);
  final banner = rgb(bannerRgb);
  final muted = Color.lerp(ink, surface, 0.27)!;
  return (
    name: name,
    colors: GdColors(
      primary: primary,
      accentInk: primary,
      selectionTint: selected,
      onPrimary: dark ? canvas : Colors.white,
      surface: canvas,
      surfaceRaised: surface,
      ink: ink,
      inkMuted: muted,
      line: Color.lerp(surface, ink, 0.17)!,
      lineStrong: Color.lerp(ink, surface, 0.40)!,
      nav: surface,
      navInk: ink,
      navInkMuted: muted,
      banner: banner,
      bannerInk: dark ? ink : Colors.white,
      bannerInkSoft: dark ? Color.lerp(ink, primary, 0.34)! : selected,
      imageWell: Color.lerp(canvas, selected, 0.58)!,
      skeleton: Color.lerp(selected, ink, 0.10)!,
      success: dark ? const Color(0xFF8ED6A5) : const Color(0xFF236645),
      successSoft: dark ? const Color(0xFF244334) : const Color(0xFFE0F1E7),
      danger: dark ? const Color(0xFFFFADB0) : const Color(0xFF9D2D38),
      dangerStrong: dark ? const Color(0xFFFFC0C2) : const Color(0xFF8C2933),
      dangerSoft: dark ? const Color(0xFF492E32) : const Color(0xFFFBE8E9),
      onDanger: dark ? canvas : Colors.white,
      warning: dark ? const Color(0xFFF2BC73) : const Color(0xFF81500F),
      warningSoft: dark ? const Color(0xFF45341F) : const Color(0xFFF9ECD8),
      scrim: (dark ? canvas : ink).withValues(alpha: dark ? 0.70 : 0.40),
      shadow: dark ? Colors.black : ink,
    ),
  );
}
