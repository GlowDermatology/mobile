import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/gd_colors.dart';
import '../../../app/theme/gd_palettes.dart';
import 'profile_text.dart';

Future<void> showPaletteSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _PaletteSheet(),
    );

class _PaletteSheet extends ConsumerStatefulWidget {
  const _PaletteSheet();

  @override
  ConsumerState<_PaletteSheet> createState() => _PaletteSheetState();
}

class _PaletteSheetState extends ConsumerState<_PaletteSheet> {
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _select(GdPalette palette) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final saved = await ref.read(paletteProvider.notifier).set(palette);
    if (!mounted) return;
    if (saved) {
      if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.pop(context);
    } else {
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(paletteProvider);
    final c = context.gd;
    return FractionallySizedBox(
      heightFactor: 0.80,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                ProfileText.colorPalette.of(context),
                style: context.gdText.heading,
              ),
            ),
            if (_saveFailed)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    ProfileText.paletteSaveFailed.of(context),
                    style: context.gdText.bodySm.copyWith(color: c.danger),
                  ),
                ),
              ),
            for (final palette in gdPalettes)
              Semantics(
                identifier: 'settings.palette.${palette.id}',
                child: ListTile(
                  selected: palette.id == active.id,
                  selectedColor: c.accentInk,
                  enabled: !_saving,
                  onTap: () => _select(palette),
                  trailing: palette.id == active.id
                      ? const Icon(Icons.check_rounded)
                      : null,
                  title: Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _PalettePreview(
                        mode: ProfileText.themeLight.of(context),
                        variant: palette.light,
                      ),
                      _PalettePreview(
                        mode: ProfileText.themeDark.of(context),
                        variant: palette.dark,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PalettePreview extends StatelessWidget {
  const _PalettePreview({required this.mode, required this.variant});

  final String mode;
  final GdPaletteVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = variant.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(variant.name, style: context.gdText.label),
        Text(mode, style: context.gdText.caption),
        const SizedBox(height: 4),
        Wrap(
          spacing: 3,
          children: [
            for (final color in [
              c.surface,
              c.surfaceRaised,
              c.selectionTint,
              c.primary,
              c.ink,
            ])
              Container(
                width: 17,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(color: context.gd.lineStrong),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
