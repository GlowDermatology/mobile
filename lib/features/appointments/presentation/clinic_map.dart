import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/gd_colors.dart';
import '../../../app/theme/gd_theme.dart';
import '../../../core/config/app_config.dart';
import '../../../core/format/geo.dart';
import '../../../core/widgets/map_attribution.dart';
import '../data/appointment_models.dart';
import 'appointments_text.dart';

typedef ClinicMapOpener = Future<bool> Function(Uri url);

final clinicMapOpenerProvider = Provider<ClinicMapOpener>(
  (ref) =>
      (url) => launchUrl(url, mode: LaunchMode.externalApplication),
);

class ClinicMapButton extends ConsumerWidget {
  const ClinicMapButton({super.key, required this.clinic});

  final ClinicLocation clinic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pin = toPin(clinic.latitude, clinic.longitude);
    final address = clinic.address.trim();
    if (pin == null && address.isEmpty) return const SizedBox.shrink();

    return TextButton.icon(
      key: ValueKey('clinic.map.${clinic.id}'),
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => _ClinicMapSheet(
          clinic: clinic,
          pin: pin,
          address: address,
          open: ref.read(clinicMapOpenerProvider),
        ),
      ),
      icon: const Icon(Icons.map_outlined),
      label: Text(AppointmentsText.viewClinicMap.of(context)),
    );
  }
}

class _ClinicMapSheet extends StatefulWidget {
  const _ClinicMapSheet({
    required this.clinic,
    required this.pin,
    required this.address,
    required this.open,
  });

  final ClinicLocation clinic;
  final GeoPin? pin;
  final String address;
  final ClinicMapOpener open;

  @override
  State<_ClinicMapSheet> createState() => _ClinicMapSheetState();
}

class _ClinicMapSheetState extends State<_ClinicMapSheet> {
  bool _opening = false;
  bool _failed = false;

  Future<bool> _tryOpen(Uri url) async {
    try {
      return await widget.open(url);
    } on Object {
      return false;
    }
  }

  Future<void> _open(Uri url, {Uri? fallback}) async {
    if (_opening) return;
    setState(() {
      _opening = true;
      _failed = false;
    });
    final opened =
        await _tryOpen(url) ||
        (fallback != null && mounted && await _tryOpen(fallback));
    if (!mounted) return;
    setState(() {
      _opening = false;
      _failed = !opened;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.clinic;
    final pin = widget.pin;
    final address = widget.address;
    final name = clinic.name.trim();
    final coordinates = pin == null ? null : '${pin.latitude},${pin.longitude}';
    final query = coordinates ?? address;
    final google = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    final yandex = Uri.https('yandex.ru', '/maps/', {
      if (pin == null) 'text': address,
      if (pin != null) ...{'pt': '${pin.longitude},${pin.latitude}', 'z': '17'},
    });
    final platform = Theme.of(context).platform;
    final android = !kIsWeb && platform == TargetPlatform.android;
    final ios = !kIsWeb && platform == TargetPlatform.iOS;

    Widget action(String label, VoidCallback onTap) => ListTile(
      title: Text(label),
      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
      enabled: !_opening,
      onTap: onTap,
    );

    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          Text(
            name.isEmpty ? AppointmentsText.clinic.of(context) : name,
            style: context.gdText.heading,
          ),
          if (address.isNotEmpty) Text(address, style: context.gdText.bodyMd),
          if (clinic.directions.trim().isNotEmpty)
            Text(clinic.directions, style: context.gdText.bodySm),
          const SizedBox(height: 12),
          if (pin case final point?)
            _ClinicMapPreview(pin: point)
          else
            Text(
              AppointmentsText.mapUsesAddress.of(context),
              style: context.gdText.caption,
            ),
          action('Google Maps', () => _open(google)),
          action(
            AppointmentsText.yandexMaps.of(context),
            () => android || ios
                ? _open(
                    yandex.replace(
                      scheme: 'yandexmaps',
                      host: 'maps.yandex.ru',
                      path: '/',
                      query: yandex.query.replaceAll('+', '%20'),
                    ),
                    fallback: yandex,
                  )
                : _open(yandex),
          ),
          if (android)
            action(
              AppointmentsText.otherMapApps.of(context),
              () => _open(
                Uri(
                  scheme: 'geo',
                  path: coordinates ?? '0,0',
                  query:
                      '${coordinates == null ? '' : 'z=17&'}'
                      'q=${Uri.encodeComponent(query)}',
                ),
                fallback: google,
              ),
            ),
          if (ios)
            action(
              'Apple Maps',
              () => _open(
                Uri.https('maps.apple.com', '/', {
                  'll': ?coordinates,
                  'q': coordinates == null || name.isEmpty ? query : name,
                }),
              ),
            ),
          if (_failed)
            Semantics(
              liveRegion: true,
              child: Text(
                AppointmentsText.cannotOpenMap.of(context),
                style: context.gdText.bodySm.copyWith(color: context.gd.danger),
              ),
            ),
        ],
      ),
    );
  }
}

class _ClinicMapPreview extends StatelessWidget {
  const _ClinicMapPreview({required this.pin});

  final GeoPin pin;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(pin.latitude, pin.longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(GdRadius.md),
      child: SizedBox(
        height: 180,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 16,
            backgroundColor: context.gd.imageWell,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: AppConfig.mapTileUrl,
              userAgentPackageName: 'uz.glowderma.app',
              maxNativeZoom: 19,
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 36,
                  height: 36,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on,
                    size: 36,
                    color: context.gd.goldInk,
                    shadows: const [Shadow(color: Colors.white, blurRadius: 4)],
                  ),
                ),
              ],
            ),
            const MapAttribution(),
          ],
        ),
      ),
    );
  }
}
