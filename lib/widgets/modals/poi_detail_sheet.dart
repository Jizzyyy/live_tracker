import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/geo_bearing_helper.dart';
import '../../utils/ui_helpers.dart';

class PoiDetailSheet extends ConsumerWidget {
  final SharedPoi poi;

  const PoiDetailSheet({super.key, required this.poi});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    final posAsync = ref.watch(locationStreamProvider);
    double? distMeters;
    double? bearingDeg;
    String? cardinal;
    String? etaStr;

    if (posAsync.hasValue) {
      final pos = posAsync.value!;
      final myPos = LatLng(pos.latitude, pos.longitude);
      final poiPos = LatLng(poi.latitude, poi.longitude);

      distMeters = const Distance().as(LengthUnit.Meter, myPos, poiPos);
      bearingDeg = GeoBearingHelper.calculateBearing(myPos, poiPos);
      cardinal = GeoBearingHelper.bearingToCardinal(bearingDeg);

      final speedKmh = pos.speed * 3.6;
      final effectiveSpeedMps = speedKmh > 5.0 ? pos.speed : (30.0 / 3.6);
      if (effectiveSpeedMps > 0 && distMeters > 0) {
        final etaSeconds = (distMeters / effectiveSpeedMps).round();
        if (etaSeconds < 60) {
          etaStr = '< 1 mnt';
        } else {
          final m = etaSeconds ~/ 60;
          final h = m ~/ 60;
          final remM = m % 60;
          etaStr = h > 0 ? '$h jam $remM mnt' : '$m mnt';
        }
      }
    }

    final categoryConfig = switch (poi.category) {
      PoiCategory.rendezvous => (
          name: 'Titik Kumpul',
          icon: Icons.flag_rounded,
          color: colors.inkPrimary,
        ),
      PoiCategory.fuel => (
          name: 'SPBU',
          icon: Icons.local_gas_station_rounded,
          color: colors.statusWarning,
        ),
      PoiCategory.hazard => (
          name: 'Bahaya / Rintangan',
          icon: Icons.warning_amber_rounded,
          color: colors.statusDanger,
        ),
      PoiCategory.rest => (
          name: 'Rest Area',
          icon: Icons.hotel_rounded,
          color: colors.statusOnline,
        ),
    };

    return EditorialSheetContainer(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialSheetHeader(
              title: poi.title,
              subtitle:
                  'Kategori: ${categoryConfig.name} • Oleh ${poi.createdBy}',
              icon: categoryConfig.icon,
              iconColor: categoryConfig.color,
            ),
            const SizedBox(height: 16),
            EditorialCard(
              elevated: true,
              borderRadius: AppTheme.borderRadiusInner,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.coordinatesLabel.toUpperCase(),
                            style: AppTextStyles.hudLabel(
                              fontSize: 10,
                              color: colors.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${poi.latitude.toStringAsFixed(5)}, ${poi.longitude.toStringAsFixed(5)}',
                            style: AppTextStyles.monoMetric(
                              fontSize: 12.5,
                              color: colors.inkPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (distMeters != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              s.distanceLabel.toUpperCase(),
                              style: AppTextStyles.hudLabel(
                                fontSize: 10,
                                color: colors.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              distMeters < 1000
                                  ? '${distMeters.toStringAsFixed(0)} m'
                                  : '${(distMeters / 1000).toStringAsFixed(2)} km',
                              style: AppTextStyles.monoMetric(
                                fontSize: 13,
                                color: categoryConfig.color,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  if (distMeters != null) ...[
                    const SizedBox(height: 12),
                    Divider(color: colors.hairlineBorder),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (bearingDeg != null && cardinal != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.bearingLabel.toUpperCase(),
                                style: AppTextStyles.hudLabel(
                                  fontSize: 10,
                                  color: colors.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.explore_outlined,
                                    size: 14,
                                    color: categoryConfig.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${bearingDeg.toStringAsFixed(0)}° $cardinal',
                                    style: AppTextStyles.monoMetric(
                                      fontSize: 12.5,
                                      color: colors.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        if (etaStr != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                s.etaLabel.toUpperCase(),
                                style: AppTextStyles.hudLabel(
                                  fontSize: 10,
                                  color: colors.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.access_time_rounded,
                                    size: 14,
                                    color: colors.statusOnline,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    etaStr,
                                    style: AppTextStyles.monoMetric(
                                      fontSize: 12.5,
                                      color: colors.statusOnline,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            EditorialPillButton(
              label: s.lockTargetVectorButton,
              icon: Icons.navigation_rounded,
              expand: true,
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: () {
                HapticFeedback.mediumImpact();
                ref.read(navigationTargetProvider.notifier).state =
                    LatLng(poi.latitude, poi.longitude);
                ref.read(navigationTargetLabelProvider.notifier).state =
                    poi.title;
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 10),
            EditorialPillButton(
              label: s.deletePoiButton,
              icon: Icons.delete_outline_rounded,
              variant: EditorialButtonVariant.ghost,
              expand: true,
              padding: const EdgeInsets.symmetric(vertical: 13),
              onPressed: () {
                HapticFeedback.lightImpact();
                ref.read(roomProvider.notifier).deletePoi(poi.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
