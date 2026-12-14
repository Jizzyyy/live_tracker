import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../models/tracker_models.dart';
import '../providers/tracker_providers.dart';
import '../utils/app_theme.dart';
import '../utils/custom_snackbar.dart';
import '../utils/ui_helpers.dart';

class TelemetryBottomDock extends ConsumerStatefulWidget {
  const TelemetryBottomDock({super.key});

  @override
  ConsumerState<TelemetryBottomDock> createState() =>
      _TelemetryBottomDockState();
}

class _TelemetryBottomDockState extends ConsumerState<TelemetryBottomDock>
    with SingleTickerProviderStateMixin {
  late final AnimationController _expandCtrl;
  late final Animation<double> _expandAnimation;
  late final Animation<double> _chevronAnimation;

  @override
  void initState() {
    super.initState();
    _expandCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandCtrl,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _chevronAnimation =
        Tween<double>(begin: 0.0, end: 0.5).animate(_expandAnimation);
  }

  @override
  void dispose() {
    _expandCtrl.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    HapticFeedback.selectionClick();
    if (_expandCtrl.isDismissed) {
      _expandCtrl.forward();
      ref.read(telemetryExpandedProvider.notifier).state = true;
    } else {
      _expandCtrl.reverse();
      ref.read(telemetryExpandedProvider.notifier).state = false;
    }
  }

  Future<void> _handleStop(BuildContext context, WidgetRef ref) async {
    HapticFeedback.heavyImpact();
    final s = ref.read(appStringsProvider);
    final saved = await ref.read(tripSessionProvider.notifier).stopSession();
    if (context.mounted) {
      CustomSnackbar.show(
        context,
        message: saved ? s.routeSaved : s.routeTooShort,
        type: saved ? SnackbarType.success : SnackbarType.warning,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);
    final enableBlur =
        ref.watch(appSettingsProvider.select((st) => st.enableGlassBlur));

    return RepaintBoundary(
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -200) {
                  _expandCtrl.forward();
                  ref.read(telemetryExpandedProvider.notifier).state = true;
                } else if (velocity > 200) {
                  _expandCtrl.reverse();
                  ref.read(telemetryExpandedProvider.notifier).state = false;
                }
              },
              child: PremiumGlass(
                borderRadius: BorderRadius.circular(AppTheme.rSheet),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                enableBlur: enableBlur,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Grab Handle & Chevron
                    GestureDetector(
                      onTap: _toggleExpanded,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 34,
                              height: 4,
                              decoration: BoxDecoration(
                                color:
                                    colors.inkSecondary.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 6),
                            RotationTransition(
                              turns: _chevronAnimation,
                              child: Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 18,
                                color: colors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Primary Telemetry Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    s.speedLabel,
                                    style: AppTextStyles.hudLabel(
                                      fontSize: 10,
                                      letterSpacing: 1.8,
                                      color: colors.inkSecondary,
                                    ),
                                  ),
                                  Consumer(
                                    builder: (context, ref, _) {
                                      final isAutoPaused = ref.watch(
                                        tripSessionProvider
                                            .select((st) => st.isAutoPaused),
                                      );
                                      final sessionActive = ref.watch(
                                        tripSessionProvider.select(
                                          (st) =>
                                              st.state ==
                                              TripSessionState.active,
                                        ),
                                      );
                                      if (!sessionActive || !isAutoPaused) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(left: 8),
                                        child: EditorialBadge(
                                          label: s.autoPaused,
                                          color: colors.statusWarning,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Consumer(
                                builder: (context, ref, _) {
                                  final speedStr = ref.watch(
                                    tripSessionProvider
                                        .select((st) => st.formattedSpeed),
                                  );
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        speedStr,
                                        style: AppTextStyles.monoMetric(
                                          fontSize: 40,
                                          color: colors.inkPrimary,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        'km/h',
                                        style: AppTextStyles.caption(
                                          fontSize: 13,
                                          color: colors.inkSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Consumer(
                              builder: (context, ref, _) {
                                final dist = ref.watch(
                                  tripSessionProvider
                                      .select((st) => st.formattedDistance),
                                );
                                return _MiniMetric(
                                  icon: Icons.route_outlined,
                                  value: dist,
                                  color: colors.statusOnline,
                                );
                              },
                            ),
                            const SizedBox(height: 6),
                            Consumer(
                              builder: (context, ref, _) {
                                final dur = ref.watch(
                                  tripSessionProvider
                                      .select((st) => st.formattedDuration),
                                );
                                return _MiniMetric(
                                  icon: Icons.timer_outlined,
                                  value: dur,
                                  color: colors.inkSecondary,
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Expandable Group Telemetry Section
                    SizeTransition(
                      sizeFactor: _expandAnimation,
                      axis: Axis.vertical,
                      child: FadeTransition(
                        opacity: _expandAnimation,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(color: colors.hairlineBorder),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    s.groupTelemetry,
                                    style: AppTextStyles.hudLabel(
                                      fontSize: 10.5,
                                      letterSpacing: 1.5,
                                      color: colors.inkSecondary,
                                    ),
                                  ),
                                  Consumer(
                                    builder: (context, ref, _) {
                                      final count = ref.watch(
                                        roomProvider
                                            .select((r) => r.members.length),
                                      );
                                      return EditorialBadge(
                                        label: s.membersActive(count),
                                        color: count > 0
                                            ? colors.statusOnline
                                            : colors.inkSecondary,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Consumer(
                                builder: (context, ref, _) {
                                  final members = ref.watch(
                                    roomProvider.select(
                                        (r) => r.members.values.toList()),
                                  );
                                  if (members.isEmpty) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6.0),
                                      child: Text(
                                        s.noMembersInRoom,
                                        style: AppTextStyles.body(
                                          fontSize: 12.5,
                                          color: colors.inkSecondary,
                                        ),
                                      ),
                                    );
                                  }

                                  final myPos = ref
                                      .watch(locationStreamProvider)
                                      .valueOrNull;
                                  const distCalc = Distance();

                                  return Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: members.take(4).map((m) {
                                      final displayName = (m.name != null &&
                                              m.name!.trim().isNotEmpty)
                                          ? m.name!.trim()
                                          : 'User ${m.id}';

                                      String distStr = '';
                                      if (!m.hasValidCoordinates) {
                                        distStr = 'GPS...';
                                      } else if (myPos != null) {
                                        final d = distCalc.as(
                                          LengthUnit.Meter,
                                          LatLng(
                                              myPos.latitude, myPos.longitude),
                                          LatLng(m.latitude, m.longitude),
                                        );
                                        distStr = d < 1000
                                            ? '${d.toStringAsFixed(0)} m'
                                            : '${(d / 1000).toStringAsFixed(1)} km';
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 2.0),
                                        child: InkWell(
                                          borderRadius:
                                              AppTheme.borderRadiusMd,
                                          onTap: () {
                                            HapticFeedback.selectionClick();
                                            ref
                                                .read(focusedMemberProvider
                                                    .notifier)
                                                .state = m;
                                            _expandCtrl.reverse();
                                            ref
                                                .read(telemetryExpandedProvider
                                                    .notifier)
                                                .state = false;
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 5,
                                            ),
                                            child: Row(
                                              children: [
                                                CircleAvatar(
                                                  radius: 12,
                                                  backgroundColor:
                                                      colors.pillSecondaryBg,
                                                  child: Text(
                                                    displayName
                                                        .substring(0, 1)
                                                        .toUpperCase(),
                                                    style: AppTextStyles.caption(
                                                      fontSize: 10.5,
                                                      color: colors
                                                          .pillSecondaryFg,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        displayName,
                                                        style: AppTextStyles
                                                            .title(
                                                          fontSize: 13,
                                                          color:
                                                              colors.inkPrimary,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      if (distStr.isNotEmpty)
                                                        Text(
                                                          distStr,
                                                          style: AppTextStyles
                                                              .hudLabel(
                                                            fontSize: 10,
                                                            letterSpacing: 0.4,
                                                            color: colors
                                                                .inkSecondary,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                                if (m.batteryPercent !=
                                                    null) ...[
                                                  Icon(
                                                    m.batteryPercent! <= 20
                                                        ? Icons
                                                            .battery_alert_rounded
                                                        : Icons
                                                            .battery_charging_full_rounded,
                                                    size: 13,
                                                    color: m.batteryPercent! <=
                                                            20
                                                        ? colors.statusDanger
                                                        : colors.statusOnline,
                                                  ),
                                                  const SizedBox(width: 3),
                                                  Text(
                                                    '${m.batteryPercent}%',
                                                    style:
                                                        AppTextStyles.monoMetric(
                                                      fontSize: 11,
                                                      color:
                                                          colors.inkSecondary,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                ],
                                                Text(
                                                  '${(m.speedKmh ?? 0).toStringAsFixed(1)} km/h',
                                                  style:
                                                      AppTextStyles.monoMetric(
                                                    fontSize: 12,
                                                    color: colors.inkPrimary,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Icon(
                                                  Icons.my_location_rounded,
                                                  size: 14,
                                                  color: colors.inkSecondary,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Trip Action Buttons
                    Consumer(
                      builder: (context, ref, _) {
                        final sessionState = ref.watch(
                          tripSessionProvider.select((st) => st.state),
                        );

                        if (sessionState == TripSessionState.inactive) {
                          return EditorialPillButton(
                            label: s.startTracking,
                            icon: Icons.play_arrow_rounded,
                            expand: true,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            onPressed: () {
                              HapticFeedback.mediumImpact();
                              ref
                                  .read(tripSessionProvider.notifier)
                                  .toggleSession();
                            },
                          );
                        }

                        if (sessionState == TripSessionState.active) {
                          return Row(
                            children: [
                              Expanded(
                                child: EditorialPillButton(
                                  label: s.pause,
                                  icon: Icons.pause_rounded,
                                  variant: EditorialButtonVariant.secondary,
                                  expand: true,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    ref
                                        .read(tripSessionProvider.notifier)
                                        .toggleSession();
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: EditorialPillButton(
                                  label: s.finish,
                                  icon: Icons.stop_rounded,
                                  variant: EditorialButtonVariant.danger,
                                  expand: true,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 13),
                                  onPressed: () => _handleStop(context, ref),
                                ),
                              ),
                            ],
                          );
                        }

                        // Paused State
                        return Row(
                          children: [
                            Expanded(
                              child: EditorialPillButton(
                                label: s.resume,
                                icon: Icons.play_arrow_rounded,
                                variant: EditorialButtonVariant.primary,
                                expand: true,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                onPressed: () {
                                  HapticFeedback.mediumImpact();
                                  ref
                                      .read(tripSessionProvider.notifier)
                                      .toggleSession();
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: EditorialPillButton(
                                label: s.finish,
                                icon: Icons.stop_rounded,
                                variant: EditorialButtonVariant.ghost,
                                expand: true,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 13),
                                onPressed: () => _handleStop(context, ref),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _MiniMetric({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(
          value,
          style: AppTextStyles.monoMetric(
            fontSize: 13.5,
            color: colors.inkPrimary,
          ),
        ),
      ],
    );
  }
}
