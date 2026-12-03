import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/gd_colors.dart';

/// Visible attribution for the OpenStreetMap tiles.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gd;
    return Align(
      alignment: Alignment.bottomRight,
      child: GestureDetector(
        onTap: () => unawaited(
          launchUrl(
            Uri.https('www.openstreetmap.org', '/copyright'),
            mode: LaunchMode.externalApplication,
          ).catchError((_) => false),
        ),
        child: ColoredBox(
          color: c.surface.withValues(alpha: 0.85),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            child: Text(
              '© OpenStreetMap contributors',
              style: context.gdText.caption.copyWith(
                fontSize: 10,
                color: c.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
