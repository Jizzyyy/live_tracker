import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trip_history_model.dart';
import '../providers/tracker_providers.dart';
import '../utils/app_theme.dart';

class ElevationChart extends ConsumerStatefulWidget {
  final CompletedTrip trip;
  final bool isDark;
  final double? externalCursorFraction;

  const ElevationChart({
    super.key,
    required this.trip,
    required this.isDark,
    this.externalCursorFraction,
  });

  @override
  ConsumerState<ElevationChart> createState() => _ElevationChartState();
}

class _ElevationChartState extends ConsumerState<ElevationChart> {
  double? _selectedXFraction;
  late List<double> _altitudes;
  double _minAlt = 0.0;
  double _maxAlt = 0.0;
  bool _hasValidData = false;

  @override
  void initState() {
    super.initState();
    _initAltitudeData();
  }

  @override
  void didUpdateWidget(ElevationChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip != widget.trip) {
      _initAltitudeData();
    }
  }

  void _initAltitudeData() {
    final pointsWithAlt =
        widget.trip.routePoints.where((p) => p.altitude != null).toList();
    if (pointsWithAlt.length < 2) {
      _altitudes = const [];
      _hasValidData = false;
      return;
    }
    _altitudes = pointsWithAlt.map((p) => p.altitude!).toList();
    _minAlt = _altitudes.reduce((a, b) => a < b ? a : b);
    _maxAlt = _altitudes.reduce((a, b) => a > b ? a : b);
    _hasValidData = true;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    if (!_hasValidData) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        alignment: Alignment.center,
        child: Text(
          s.noElevationData,
          style: AppTextStyles.body(fontSize: 12.5, color: colors.inkSecondary),
        ),
      );
    }

    final effectiveFraction =
        _selectedXFraction ?? widget.externalCursorFraction;

    int? selectedIndex;
    double? selectedAlt;
    double? selectedDistKm;
    if (effectiveFraction != null) {
      selectedIndex = (effectiveFraction * (_altitudes.length - 1))
          .round()
          .clamp(0, _altitudes.length - 1);
      selectedAlt = _altitudes[selectedIndex];

      final totalDistM = widget.trip.distanceMeters;
      final distFraction =
          (selectedIndex / (_altitudes.length - 1)).clamp(0.0, 1.0);
      selectedDistKm = (totalDistM * distFraction) / 1000;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              s.elevationProfile.toUpperCase(),
              style: AppTextStyles.hudLabel(
                fontSize: 10.5,
                letterSpacing: 1.5,
                color: colors.inkSecondary,
              ),
            ),
            if (selectedAlt != null && selectedDistKm != null)
              Text(
                'KM ${selectedDistKm.toStringAsFixed(2)} • ${selectedAlt.toStringAsFixed(1)} m',
                style: AppTextStyles.monoMetric(
                  fontSize: 12,
                  color: colors.inkPrimary,
                ),
              )
            else
              Text(
                '${widget.trip.formattedMinAltitude} / ${widget.trip.formattedMaxAltitude}',
                style: AppTextStyles.monoMetric(
                  fontSize: 11,
                  color: colors.inkSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 112,
          width: double.infinity,
          child: GestureDetector(
            onHorizontalDragUpdate: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null) {
                final localX = details.localPosition.dx;
                setState(() {
                  _selectedXFraction = (localX / box.size.width).clamp(0.0, 1.0);
                });
              }
            },
            onHorizontalDragEnd: (_) =>
                setState(() => _selectedXFraction = null),
            onTapDown: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null) {
                final localX = details.localPosition.dx;
                setState(() {
                  _selectedXFraction = (localX / box.size.width).clamp(0.0, 1.0);
                });
              }
            },
            onTapUp: (_) => setState(() => _selectedXFraction = null),
            child: CustomPaint(
              painter: _ElevationChartPainter(
                altitudes: _altitudes,
                minAlt: _minAlt,
                maxAlt: _maxAlt,
                lineColor: colors.inkPrimary,
                guideColor: colors.inkSecondary,
                dotBorderColor: colors.surface,
                selectedFraction: effectiveFraction,
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Badge(
              icon: Icons.trending_up_rounded,
              label: s.gain,
              value: widget.trip.formattedElevationGain,
              accentColor: colors.statusOnline,
            ),
            _Badge(
              icon: Icons.trending_down_rounded,
              label: s.loss,
              value: widget.trip.formattedElevationLoss,
              accentColor: colors.statusDanger,
            ),
            _Badge(
              icon: Icons.vertical_align_bottom_rounded,
              label: 'MIN',
              value: widget.trip.formattedMinAltitude,
              accentColor: colors.inkPrimary,
            ),
            _Badge(
              icon: Icons.vertical_align_top_rounded,
              label: 'MAX',
              value: widget.trip.formattedMaxAltitude,
              accentColor: colors.statusWarning,
            ),
          ],
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _Badge({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: accentColor),
            const SizedBox(width: 4),
            Text(
              label.toUpperCase(),
              style: AppTextStyles.hudLabel(
                fontSize: 9,
                letterSpacing: 1.0,
                color: colors.inkSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.monoMetric(
            fontSize: 12.5,
            color: colors.inkPrimary,
          ),
        ),
      ],
    );
  }
}

class _ElevationChartPainter extends CustomPainter {
  final List<double> altitudes;
  final double minAlt;
  final double maxAlt;
  final Color lineColor;
  final Color guideColor;
  final Color dotBorderColor;
  final double? selectedFraction;

  _ElevationChartPainter({
    required this.altitudes,
    required this.minAlt,
    required this.maxAlt,
    required this.lineColor,
    required this.guideColor,
    required this.dotBorderColor,
    this.selectedFraction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (altitudes.isEmpty) return;

    final range = (maxAlt - minAlt).abs() < 1.0 ? 1.0 : (maxAlt - minAlt);
    final width = size.width;
    final height = size.height;

    final linePath = Path();
    final fillPath = Path();

    final stepX = width / (altitudes.length - 1);

    for (int i = 0; i < altitudes.length; i++) {
      final x = i * stepX;
      final normalizedAlt = (altitudes[i] - minAlt) / range;
      final y = height - 10 - (normalizedAlt * (height - 20));

      if (i == 0) {
        linePath.moveTo(x, y);
        fillPath.moveTo(x, height);
        fillPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(width, height);
    fillPath.close();

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        lineColor.withValues(alpha: 0.18),
        lineColor.withValues(alpha: 0.0),
      ],
    );

    final fillPaint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, width, height))
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, linePaint);

    if (selectedFraction != null) {
      final scrubX = selectedFraction! * width;
      final index = (selectedFraction! * (altitudes.length - 1))
          .round()
          .clamp(0, altitudes.length - 1);
      final normalizedAlt = (altitudes[index] - minAlt) / range;
      final scrubY = height - 10 - (normalizedAlt * (height - 20));

      final guidePaint = Paint()
        ..color = guideColor.withValues(alpha: 0.55)
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      canvas.drawLine(Offset(scrubX, 0), Offset(scrubX, height), guidePaint);

      final dotPaint = Paint()
        ..color = lineColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(scrubX, scrubY), 4.5, dotPaint);

      final dotRingPaint = Paint()
        ..color = dotBorderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(Offset(scrubX, scrubY), 4.5, dotRingPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ElevationChartPainter oldDelegate) {
    return oldDelegate.selectedFraction != selectedFraction ||
        oldDelegate.altitudes != altitudes ||
        oldDelegate.lineColor != lineColor;
  }
}
