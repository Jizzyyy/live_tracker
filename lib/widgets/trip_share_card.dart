import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/trip_history_model.dart';
import '../src/core/constants.dart';
import '../utils/app_theme.dart';
import '../utils/map_bounds_helper.dart';
import '../utils/speed_heatmap_segmenter.dart';

class TripShareCard extends StatelessWidget {
  final CompletedTrip trip;
  final GlobalKey boundaryKey;
  final bool isDark;

  const TripShareCard({
    super.key,
    required this.trip,
    required this.boundaryKey,
    this.isDark = true,
  });

  static Future<void> captureAndShare(
    GlobalKey key,
    CompletedTrip trip,
  ) async {
    try {
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/live_tracker_${trip.id}.png');
      await file.writeAsBytes(pngBytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          subject: 'Live Tracker - ${trip.formattedDate}',
          text:
              'Check out my route with Live Tracker! ${trip.formattedDistance} in ${trip.formattedDuration}',
        ),
      );
    } catch (e) {
      debugPrint('Error capturing share card: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final points =
        trip.routePoints.map((p) => LatLng(p.latitude, p.longitude)).toList();
    final bounds = calculateSafeBounds(points);
    final colors = isDark ? EditorialColors.dark : EditorialColors.light;

    final mapTileUrl =
        isDark ? MapTileUrls.esriDarkCanvas : MapTileUrls.esriLightCanvas;
    final hasCustomTitle =
        trip.customTitle != null && trip.customTitle!.trim().isNotEmpty;

    return RepaintBoundary(
      key: boundaryKey,
      child: Container(
        width: 360,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppTheme.rSheet),
          border: Border.all(color: colors.hairlineBorder, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.1),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Editorial Header
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipOval(
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      height: 28,
                      width: 28,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.explore_outlined,
                        color: colors.inkPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasCustomTitle
                              ? trip.customTitle!.trim()
                              : 'Route Journal',
                          style: AppTextStyles.editorialHeadline(
                            fontSize: 19,
                            color: colors.inkPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          trip.formattedDate,
                          style: AppTextStyles.caption(
                            fontSize: 11,
                            color: colors.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Map Route Preview
            Container(
              height: 215,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                borderRadius: AppTheme.borderRadiusInner,
                border: Border.all(color: colors.hairlineBorder),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.rInner - 1),
                child: FlutterMap(
                  options: MapOptions(
                    initialCameraFit: CameraFit.bounds(
                      bounds: bounds,
                      padding: const EdgeInsets.all(32),
                    ),
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: mapTileUrl,
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName:
                          'VellumLiveTracker/1.0 (contact: kadhafiinl@github)',
                    ),
                    PolylineLayer(
                      polylines: trip.routePoints.length >= 2
                          ? SpeedHeatmapSegmenter.segmentRoute(trip.routePoints)
                              .map((seg) {
                              return Polyline(
                                points: seg.points,
                                strokeWidth: 4.2,
                                color: seg.color.withValues(alpha: 0.95),
                              );
                            }).toList()
                          : [
                              Polyline(
                                points: points,
                                strokeWidth: 4.0,
                                color: colors.inkPrimary,
                              ),
                            ],
                    ),
                    MarkerLayer(
                      markers: [
                        if (points.isNotEmpty)
                          Marker(
                            point: points.first,
                            width: 24,
                            height: 24,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.statusOnline,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.flag_rounded,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                        if (points.length > 1)
                          Marker(
                            point: points.last,
                            width: 24,
                            height: 24,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.statusDanger,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.sports_score_rounded,
                                color: Colors.white,
                                size: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Stats Grid
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatColumn(
                        label: 'DISTANCE',
                        value: trip.formattedDistance,
                        valueColor: colors.statusOnline,
                        labelColor: colors.inkSecondary,
                      ),
                      _StatColumn(
                        label: 'DURATION',
                        value: trip.formattedDuration,
                        valueColor: colors.inkPrimary,
                        labelColor: colors.inkSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: colors.hairlineBorder),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatColumn(
                        label: 'AVG PACE',
                        value: trip.formattedPace,
                        valueColor: colors.inkPrimary,
                        labelColor: colors.inkSecondary,
                      ),
                      _StatColumn(
                        label: trip.elevationGainMeters > 0
                            ? 'ELEV GAIN'
                            : 'MAX SPEED',
                        value: trip.elevationGainMeters > 0
                            ? trip.formattedElevationGain
                            : trip.formattedMaxSpeed,
                        valueColor: trip.elevationGainMeters > 0
                            ? colors.statusOnline
                            : colors.statusDanger,
                        labelColor: colors.inkSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: colors.hairlineBorder),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _StatColumn(
                        label: 'MOVING TIME',
                        value: trip.formattedMovingDuration,
                        valueColor: colors.inkPrimary,
                        labelColor: colors.inkSecondary,
                      ),
                      _StatColumn(
                        label: trip.maxClimbGradientPercent > 0
                            ? 'MAX GRADE'
                            : 'TOP SPEED',
                        value: trip.maxClimbGradientPercent > 0
                            ? trip.formattedMaxGradient
                            : trip.formattedMaxSpeed,
                        valueColor: colors.statusWarning,
                        labelColor: colors.inkSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Editorial Footer
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppTheme.rSheet - 1),
                ),
                border: Border(top: BorderSide(color: colors.hairlineBorder)),
              ),
              child: Center(
                child: Text(
                  'LIVE TRACKER • CREATED BY KADHAFIINL',
                  style: AppTextStyles.hudLabel(
                    fontSize: 9,
                    letterSpacing: 2.2,
                    color: colors.inkSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final Color labelColor;

  const _StatColumn({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.hudLabel(
            fontSize: 9.5,
            letterSpacing: 1.4,
            color: labelColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.monoMetric(
            fontSize: 20,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
