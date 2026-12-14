import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../providers/tracker_providers.dart';
import '../utils/app_theme.dart';
import '../utils/custom_snackbar.dart';
import '../utils/ui_helpers.dart';

class AutoCenterButton extends ConsumerWidget {
  final MapController mapController;
  const AutoCenterButton({super.key, required this.mapController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posAsync = ref.watch(locationStreamProvider);
    final isAutoFollow = ref.watch(autoFollowProvider);
    final colors = AppTheme.of(context);

    return EditorialMapButton(
      size: 48,
      backgroundColor: isAutoFollow ? colors.pillPrimaryBg : null,
      onTap: () {
        HapticFeedback.selectionClick();
        final pos = posAsync.valueOrNull;
        if (pos != null) {
          mapController.move(LatLng(pos.latitude, pos.longitude), 16.0);
          ref.read(autoFollowProvider.notifier).state = true;
          CustomSnackbar.show(
            context,
            message: 'Auto-follow aktif',
            type: SnackbarType.success,
          );
        } else {
          CustomSnackbar.show(
            context,
            message: 'Menunggu sinyal GPS...',
            type: SnackbarType.warning,
          );
        }
      },
      child: Icon(
        posAsync.hasValue
            ? (isAutoFollow
                ? Icons.my_location_rounded
                : Icons.location_searching_rounded)
            : Icons.location_disabled_rounded,
        size: 20,
        color: isAutoFollow ? colors.pillPrimaryFg : colors.inkSecondary,
      ),
    );
  }
}
