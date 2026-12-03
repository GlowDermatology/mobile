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
    final brightness = Theme.of(context).brightness;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.80,
      ),
      child: SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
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
                  leading: _PaletteSwatch(
                    colors: palette.variant(brightness).colors,
                  ),
                  title: Text(palette.variant(brightness).name),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaletteSwatch extends StatelessWidget {
  const _PaletteSwatch({required this.colors});

  final GdColors colors;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 42,
        height: 20,
        child: Row(
          children: [
            for (final color in [
              colors.surface,
              colors.selectionTint,
              colors.primary,
            ])
              Expanded(child: ColoredBox(color: color)),
          ],
        ),
      ),
    ),
  );
}
