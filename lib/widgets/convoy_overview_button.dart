import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../providers/tracker_providers.dart';
import '../utils/app_theme.dart';
import '../utils/custom_snackbar.dart';
import '../utils/map_bounds_helper.dart';
import '../utils/ui_helpers.dart';

class ConvoyOverviewButton extends ConsumerWidget {
  final MapController mapController;

  const ConvoyOverviewButton({super.key, required this.mapController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members =
        ref.watch(roomProvider.select((r) => r.members.values.toList()));
    final colors = AppTheme.of(context);

    if (members.isEmpty) return const SizedBox.shrink();

    return EditorialMapButton(
      size: 44,
      onTap: () {
        HapticFeedback.selectionClick();
        final pos = ref.read(locationStreamProvider).valueOrNull;
        final allPoints = <LatLng>[];

        if (pos != null) {
          allPoints.add(LatLng(pos.latitude, pos.longitude));
        }

        for (final m in members) {
          if (m.hasValidCoordinates) {
            allPoints.add(LatLng(m.latitude, m.longitude));
          }
        }

        if (allPoints.isEmpty) return;

        final bounds = calculateSafeBounds(allPoints, minDeltaDegrees: 0.008);

        ref.read(autoFollowProvider.notifier).state = false;

        mapController.fitCamera(
          CameraFit.bounds(
            bounds: bounds,
            padding: const EdgeInsets.all(72),
          ),
        );

        CustomSnackbar.show(
          context,
          message: 'Tampilan Konvoi: ${allPoints.length} anggota di peta',
          type: SnackbarType.info,
        );
      },
      child: Icon(
        Icons.groups_rounded,
        size: 21,
        color: colors.inkPrimary,
      ),
    );
  }
}
