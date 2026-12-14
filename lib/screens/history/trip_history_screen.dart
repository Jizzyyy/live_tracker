import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/custom_snackbar.dart';
import '../../utils/ui_helpers.dart';
import 'trip_detail_screen.dart';

class TripHistoryScreen extends ConsumerWidget {
  const TripHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rawTrips = ref.watch(tripHistoryProvider);
    final sortOption = ref.watch(tripSortOptionProvider);
    final trips = ref.watch(sortedTripHistoryProvider);
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          s.tripHistoryTitle,
          style: AppTextStyles.editorialHeadline(
            fontSize: 23,
            color: colors.inkPrimary,
          ),
        ),
        iconTheme: IconThemeData(color: colors.inkPrimary),
        actions: [
          if (rawTrips.isNotEmpty)
            IconButton(
              icon: Icon(
                Icons.delete_sweep_outlined,
                color: colors.statusDanger,
              ),
              tooltip: s.deleteAllConfirm,
              onPressed: () => _showClearDialog(context, ref),
            ),
        ],
      ),
      body: trips.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.hairlineBorder),
                      ),
                      child: Icon(
                        Icons.route_outlined,
                        size: 34,
                        color: colors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      s.noTripsYet,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.editorialHeadline(
                        fontSize: 22,
                        color: colors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.startRidingPrompt,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        fontSize: 13.5,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: trips.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      final totalDistM = trips.fold<double>(
                        0.0,
                        (acc, t) => acc + t.distanceMeters,
                      );
                      final totalSecs = trips.fold<int>(
                        0,
                        (acc, t) => acc + t.durationSeconds,
                      );
                      final distKm = totalDistM / 1000;
                      final totalHours = (totalSecs / 3600).toStringAsFixed(1);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: EditorialCard(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.lifetimeTotals.toUpperCase(),
                                style: AppTextStyles.hudLabel(
                                  fontSize: 10,
                                  letterSpacing: 1.5,
                                  color: colors.inkSecondary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _LifetimeMetric(
                                      value: distKm < 10
                                          ? '${distKm.toStringAsFixed(2)} km'
                                          : '${distKm.toStringAsFixed(1)} km',
                                      label: s.distanceShort,
                                      accentColor: colors.statusOnline,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 30,
                                    color: colors.hairlineBorder,
                                  ),
                                  Expanded(
                                    child: _LifetimeMetric(
                                      value: '${totalHours}h',
                                      label: s.durationShort,
                                      accentColor: colors.inkPrimary,
                                    ),
                                  ),
                                  Container(
                                    width: 1,
                                    height: 30,
                                    color: colors.hairlineBorder,
                                  ),
                                  Expanded(
                                    child: _LifetimeMetric(
                                      value: '${rawTrips.length}',
                                      label: s.sessionsShort,
                                      accentColor: colors.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Divider(color: colors.hairlineBorder),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    Text(
                                      s.sortBy.toUpperCase(),
                                      style: AppTextStyles.hudLabel(
                                        fontSize: 9.5,
                                        letterSpacing: 1.1,
                                        color: colors.inkSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    _SortPill(
                                      label: s.sortNewest,
                                      selected:
                                          sortOption == TripSortOption.newest,
                                      onTap: () => ref
                                          .read(tripSortOptionProvider.notifier)
                                          .state = TripSortOption.newest,
                                    ),
                                    const SizedBox(width: 6),
                                    _SortPill(
                                      label: s.sortDistance,
                                      selected: sortOption ==
                                          TripSortOption.longestDistance,
                                      onTap: () => ref
                                              .read(
                                                  tripSortOptionProvider.notifier)
                                              .state =
                                          TripSortOption.longestDistance,
                                    ),
                                    const SizedBox(width: 6),
                                    _SortPill(
                                      label: s.sortDuration,
                                      selected: sortOption ==
                                          TripSortOption.longestDuration,
                                      onTap: () => ref
                                              .read(
                                                  tripSortOptionProvider.notifier)
                                              .state =
                                          TripSortOption.longestDuration,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final trip = trips[index - 1];
                    return Dismissible(
                      key: Key(trip.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 22),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: colors.statusDanger.withValues(alpha: 0.14),
                          borderRadius: AppTheme.borderRadiusCard,
                          border: Border.all(
                            color: colors.statusDanger.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: colors.statusDanger,
                          size: 26,
                        ),
                      ),
                      confirmDismiss: (_) => _confirmDelete(context),
                      onDismissed: (_) {
                        ref
                            .read(tripHistoryProvider.notifier)
                            .deleteTrip(trip.id);
                        CustomSnackbar.show(
                          context,
                          message: 'Trip deleted',
                          type: SnackbarType.info,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: EditorialCard(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TripDetailScreen(trip: trip),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      trip.displayTitle,
                                      style: AppTextStyles.editorialHeadline(
                                        fontSize: 18,
                                        color: colors.inkPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceElevated,
                                      borderRadius: AppTheme.borderRadiusPill,
                                      border: Border.all(
                                        color: colors.hairlineBorder,
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      trip.formattedTimeRange.split(' ')[0],
                                      style: AppTextStyles.monoMetric(
                                        fontSize: 11,
                                        color: colors.inkSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 14,
                                runSpacing: 6,
                                children: [
                                  _StatChip(
                                    icon: Icons.route_outlined,
                                    value: trip.formattedDistance,
                                    color: colors.statusOnline,
                                  ),
                                  _StatChip(
                                    icon: Icons.timer_outlined,
                                    value: trip.formattedDuration,
                                    color: colors.inkPrimary,
                                  ),
                                  _StatChip(
                                    icon: Icons.speed_rounded,
                                    value: trip.formattedAvgSpeed,
                                    color: colors.inkSecondary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Divider(color: colors.hairlineBorder),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Pace ${trip.formattedPace}',
                                    style: AppTextStyles.monoMetric(
                                      fontSize: 11.5,
                                      color: colors.inkPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${trip.routePoints.length} pts',
                                    style: AppTextStyles.monoMetric(
                                      fontSize: 11,
                                      color: colors.inkSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final colors = AppTheme.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: colors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: AppTheme.borderRadiusCard,
              side: BorderSide(color: colors.hairlineBorder),
            ),
            title: Text(
              'Delete this trip?',
              style: AppTextStyles.editorialHeadline(
                fontSize: 20,
                color: colors.inkPrimary,
              ),
            ),
            content: Text(
              'This action will permanently delete this route record.',
              style: AppTextStyles.body(
                fontSize: 14,
                color: colors.inkSecondary,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  'Cancel',
                  style: AppTextStyles.title(
                    fontSize: 13.5,
                    color: colors.inkSecondary,
                  ),
                ),
              ),
              EditorialPillButton(
                label: 'Delete',
                variant: EditorialButtonVariant.danger,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showClearDialog(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.of(context);
    final s = ref.read(appStringsProvider);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.borderRadiusCard,
          side: BorderSide(color: colors.hairlineBorder),
        ),
        title: Text(
          s.clearAllHistoryTitle,
          style: AppTextStyles.editorialHeadline(
            fontSize: 20,
            color: colors.inkPrimary,
          ),
        ),
        content: Text(
          s.clearAllHistoryDesc,
          style: AppTextStyles.body(fontSize: 14, color: colors.inkSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              s.cancel,
              style: AppTextStyles.title(
                fontSize: 13.5,
                color: colors.inkSecondary,
              ),
            ),
          ),
          EditorialPillButton(
            label: s.deleteAllConfirm,
            variant: EditorialButtonVariant.danger,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            onPressed: () {
              ref.read(tripHistoryProvider.notifier).clearAll();
              Navigator.pop(ctx);
              CustomSnackbar.show(
                context,
                message: s.allHistoryCleared,
                type: SnackbarType.info,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LifetimeMetric extends StatelessWidget {
  final String value;
  final String label;
  final Color accentColor;

  const _LifetimeMetric({
    required this.value,
    required this.label,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.monoMetric(
            fontSize: 18,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label.toUpperCase(),
          style: AppTextStyles.hudLabel(
            fontSize: 9.5,
            color: colors.inkSecondary,
          ),
        ),
      ],
    );
  }
}

class _SortPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SortPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return Material(
      color: selected ? colors.pillPrimaryBg : colors.surfaceElevated,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? colors.pillPrimaryBg : colors.hairlineBorder,
          width: 0.8,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: AppTextStyles.caption(
              fontSize: 11,
              color: selected ? colors.pillPrimaryFg : colors.inkSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;
  const _StatChip({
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
        const SizedBox(width: 5),
        Text(
          value,
          style: AppTextStyles.monoMetric(
            fontSize: 13,
            color: colors.inkPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
