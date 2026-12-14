import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';

import '../utils/app_theme.dart';
import '../utils/ui_helpers.dart';

class MapCompassControl extends StatelessWidget {
  final MapController mapController;
  const MapCompassControl({super.key, required this.mapController});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return StreamBuilder<MapEvent>(
      stream: mapController.mapEventStream.where(
        (event) =>
            event is MapEventRotate ||
            event is MapEventRotateEnd ||
            event is MapEventRotateStart,
      ),
      builder: (context, snapshot) {
        final rotation = mapController.camera.rotation;
        if (rotation == 0.0) return const SizedBox.shrink();

        return EditorialMapButton(
          size: 40,
          onTap: () {
            HapticFeedback.selectionClick();
            mapController.rotate(0.0);
          },
          child: Transform.rotate(
            angle: -rotation * (3.1415926535897932 / 180),
            child: Icon(
              Icons.navigation_rounded,
              size: 19,
              color: colors.inkPrimary,
            ),
          ),
        );
      },
    );
  }
}
