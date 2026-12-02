import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow_derma/app/providers.dart';
import 'package:glow_derma/app/theme/gd_colors.dart';
import 'package:glow_derma/app/theme/gd_palettes.dart';
import 'package:glow_derma/app/theme/gd_theme.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPreferences extends Mock implements SharedPreferences {}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const expected = <String, List<List<int>>>{
    'mint-pine': [
      [0xEFF8F3, 0xFFFFFF, 0xDCEFE4, 0x1B624D, 0x172D25, 0xFFFFFF],
      [0x101B17, 0x192922, 0x233D32, 0x89D7B5, 0xEAF6EF, 0x192922],
    ],
    'jade': [
      [0xF7FAFB, 0xFFFFFF, 0xDDF3F0, 0x006B63, 0x172A2D, 0xFFFFFF],
      [0x10181C, 0x19262C, 0x203B40, 0x75D8CC, 0xEAF5F6, 0x19262C],
    ],
    'sage': [
      [0xF1F4EC, 0xFFFFFF, 0xE0E9D9, 0x4A6545, 0x252F24, 0xFFFFFF],
      [0x171C16, 0x22291F, 0x343F2F, 0xBCD3A2, 0xEEF3E8, 0x22291F],
    ],
    'lilac': [
      [0xF7F4FA, 0xFFFFFF, 0xEDE4F6, 0x654887, 0x2B2435, 0xFFFFFF],
      [0x1A1521, 0x261E30, 0x392D49, 0xD6B8F3, 0xF3ECFA, 0x261E30],
    ],
    'legacy': [
      [0xFBF8F2, 0xFFFFFF, 0xF6EBD0, 0xC9A24B, 0x2A2418, 0x2B2620],
      [0x0D1322, 0x151C2F, 0x1C2438, 0xE2BC6A, 0xF3EEE2, 0x1B2338],
    ],
  };

  for (final palette in gdPalettes) {
    for (final (index, brightness) in [
      Brightness.light,
      Brightness.dark,
    ].indexed) {
      test(
        '${palette.id} ${brightness.name} resolves shared and Material colors',
        () {
          final theme = buildTheme(brightness, palette: palette);
          final c = theme.extension<GdColors>()!;
          final colors = [
            c.surface,
            c.surfaceRaised,
            c.selectionTint,
            c.primary,
            c.ink,
            c.nav,
          ];
          expect(
            colors.map((color) => color.toARGB32() & 0xFFFFFF),
            expected[palette.id]![index],
          );
          expect(theme.scaffoldBackgroundColor, c.surface);
          expect(theme.colorScheme.primary, c.primary);
          expect(theme.colorScheme.onPrimary, c.onPrimary);
          expect(theme.colorScheme.primaryContainer, c.selectionTint);
          expect(
            c.navSelectedFill,
            palette.id == 'legacy' ? c.primary : c.selectionTint,
          );
          if (palette.id == 'legacy') return;

          for (final surface in [c.surface, c.surfaceRaised, c.selectionTint]) {
            expect(_contrast(c.ink, surface), greaterThanOrEqualTo(4.5));
            expect(_contrast(c.inkMuted, surface), greaterThanOrEqualTo(4.5));
            expect(_contrast(c.accentInk, surface), greaterThanOrEqualTo(4.5));
            expect(_contrast(c.lineStrong, surface), greaterThanOrEqualTo(3));
          }
          expect(_contrast(c.onPrimary, c.primary), greaterThanOrEqualTo(4.5));
          expect(_contrast(c.onDanger, c.danger), greaterThanOrEqualTo(4.5));
          expect(
            _contrast(c.success, c.successSoft),
            greaterThanOrEqualTo(4.5),
          );
          expect(_contrast(c.danger, c.dangerSoft), greaterThanOrEqualTo(4.5));
          expect(
            _contrast(c.warning, c.warningSoft),
            greaterThanOrEqualTo(4.5),
          );
          final brightOverlay = Color.alphaBlend(
            c.bannerOverlay.withValues(alpha: c.bannerOverlayStartAlpha),
            Colors.white,
          );
          expect(
            _contrast(c.bannerInk, brightOverlay),
            greaterThanOrEqualTo(4.5),
          );
        },
      );
    }
  }

  test('defaults without an ID or for an unrecognized ID', () async {
    for (final values in <Map<String, Object>>[
      {},
      {'gd.palette': 'future'},
    ]) {
      SharedPreferences.setMockInitialValues(values);
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);
      expect(container.read(paletteProvider), same(gdDefaultPalette));
    }
  });

  test(
    'saved preset survives a preference reload and preserves brightness',
    () async {
      SharedPreferences.setMockInitialValues({'gd.theme': 'dark'});
      final prefs = await SharedPreferences.getInstance();
      final initial = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      final sage = gdPaletteForId('sage');
      expect(await initial.read(paletteProvider.notifier).set(sage), isTrue);
      expect(initial.read(themeModeProvider), ThemeMode.dark);
      initial.dispose();
      await prefs.reload();

      final restarted = ProviderContainer(
        overrides: [prefsProvider.overrideWithValue(prefs)],
      );
      addTearDown(restarted.dispose);
      expect(restarted.read(paletteProvider), same(sage));
      expect(restarted.read(themeModeProvider), ThemeMode.dark);
      await restarted.read(themeModeProvider.notifier).set(ThemeMode.light);
      expect(restarted.read(paletteProvider), same(sage));
    },
  );

  test('failed save keeps the previous preset and can be retried', () async {
    final prefs = _MockPreferences();
    when(() => prefs.getString('gd.palette')).thenReturn('sage');
    when(() => prefs.setString('gd.palette', 'jade'))
        .thenAnswer((_) async => false);
    when(() => prefs.setString('gd.palette', 'sage'))
        .thenAnswer((_) async => true);
    final container = ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    final jade = gdPaletteForId('jade');
    expect(await container.read(paletteProvider.notifier).set(jade), isFalse);
    expect(container.read(paletteProvider).id, 'sage');
    verify(() => prefs.setString('gd.palette', 'sage')).called(1);

    when(() => prefs.setString('gd.palette', 'jade'))
        .thenAnswer((_) async => true);
    expect(await container.read(paletteProvider.notifier).set(jade), isTrue);
    expect(container.read(paletteProvider), same(jade));
  });
}
