import 'package:flutter/material.dart';

import '../models/tracker_models.dart';
import '../utils/app_theme.dart';
import '../utils/geo_bearing_helper.dart';

class CustomUserMarker extends StatefulWidget {
  final MemberLocation location;
  final Color color;
  final bool isLocalUser;

  const CustomUserMarker({
    super.key,
    required this.location,
    required this.color,
    this.isLocalUser = false,
  });

  @override
  State<CustomUserMarker> createState() => _CustomUserMarkerState();
}

class _CustomUserMarkerState extends State<CustomUserMarker>
    with SingleTickerProviderStateMixin {
  AnimationController? _haloCtrl;
  double _currentTurns = 0.0;
  bool _hasInitialTurns = false;

  @override
  void initState() {
    super.initState();
    _updateHalo();
    final initialHeading = widget.location.heading;
    if (initialHeading != null) {
      _currentTurns = initialHeading / 360.0;
      _hasInitialTurns = true;
    }
  }

  @override
  void didUpdateWidget(CustomUserMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location.speedKmh != widget.location.speedKmh) {
      _updateHalo();
    }
    if (oldWidget.location.heading != widget.location.heading &&
        widget.location.heading != null) {
      _updateHeading(widget.location.heading!);
    }
  }

  void _updateHeading(double targetDeg) {
    if (!_hasInitialTurns) {
      _currentTurns = targetDeg / 360.0;
      _hasInitialTurns = true;
      return;
    }
    final currentDeg = _currentTurns * 360.0;
    final delta =
        GeoBearingHelper.calculateShortestAngleDelta(currentDeg, targetDeg);
    _currentTurns = (currentDeg + delta) / 360.0;
  }

  void _updateHalo() {
    final speed = widget.location.speedKmh ?? 0.0;
    if (speed > 8.0) {
      if (_haloCtrl == null) {
        _haloCtrl = AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1200),
        );
        _haloCtrl!.repeat(reverse: true);
      }
    } else if (_haloCtrl != null) {
      _haloCtrl!.stop();
      _haloCtrl!.dispose();
      _haloCtrl = null;
    }
  }

  @override
  void dispose() {
    _haloCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isStale = !widget.isLocalUser && widget.location.isStale;
    final isIdle = widget.location.isIdle || isStale;
    final displayName =
        (widget.location.name != null && widget.location.name!.trim().isNotEmpty)
            ? widget.location.name!.trim()
            : (widget.isLocalUser ? 'YOU' : 'User ${widget.location.id}');
    final effectiveColor = isStale ? colors.inkSecondary : widget.color;
    final iconData = widget.isLocalUser
        ? Icons.person_pin_circle_rounded
        : Icons.person_rounded;

    Widget buildRotatingRing(double haloIntensity) {
      return Opacity(
        opacity: isStale ? 0.45 : 1.0,
        child: CustomPaint(
          size: const Size(56, 56),
          painter: _RingAndChevronPainter(
            bodyColor: colors.surface,
            color: effectiveColor,
            haloIntensity: isStale ? 0.0 : haloIntensity,
            isIdle: isIdle,
          ),
        ),
      );
    }

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          AnimatedRotation(
            turns: _currentTurns,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            child: _haloCtrl != null
                ? AnimatedBuilder(
                    animation: _haloCtrl!,
                    builder: (context, _) => buildRotatingRing(_haloCtrl!.value),
                  )
                : buildRotatingRing(0.0),
          ),
          Opacity(
            opacity: isStale ? 0.45 : 1.0,
            child: Icon(
              iconData,
              size: 20,
              color: isIdle
                  ? colors.inkSecondary.withValues(alpha: 0.7)
                  : effectiveColor,
            ),
          ),
          Positioned(
            top: -8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.94),
                borderRadius: AppTheme.borderRadiusPill,
                border: Border.all(
                  color: isStale
                      ? colors.hairlineBorder
                      : widget.color.withValues(alpha: 0.65),
                  width: 0.9,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                displayName,
                style: AppTextStyles.caption(
                  fontSize: 8.5,
                  color: isStale ? colors.inkSecondary : colors.inkPrimary,
                  fontWeight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.3),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RingAndChevronPainter extends CustomPainter {
  final Color bodyColor;
  final Color color;
  final double haloIntensity;
  final bool isIdle;

  _RingAndChevronPainter({
    required this.bodyColor,
    required this.color,
    required this.haloIntensity,
    required this.isIdle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final coreRadius = size.width * 0.34;

    if (haloIntensity > 0) {
      final haloRadius = coreRadius + (size.width * 0.14 * haloIntensity);
      canvas.drawCircle(
        center,
        haloRadius,
        Paint()
          ..color = color.withValues(alpha: 0.22 * haloIntensity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }

    canvas.drawCircle(
      center,
      coreRadius,
      Paint()
        ..color = bodyColor
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      center,
      coreRadius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    final tipY = cy - coreRadius - 8;
    final baseY = cy - coreRadius + 2;
    final path = Path()
      ..moveTo(cx, tipY)
      ..lineTo(cx + 6.5, baseY)
      ..lineTo(cx, baseY - 2.5)
      ..lineTo(cx - 6.5, baseY)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_RingAndChevronPainter old) =>
      old.bodyColor != bodyColor ||
      old.color != color ||
      old.haloIntensity != haloIntensity ||
      old.isIdle != isIdle;
}
