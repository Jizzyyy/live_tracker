import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/ui_helpers.dart';

class MemberInspectionSheet extends ConsumerWidget {
  final MemberLocation member;

  const MemberInspectionSheet({super.key, required this.member});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.of(context);
    final myPos = ref.watch(locationStreamProvider).valueOrNull;
    double? distMeters;
    if (myPos != null) {
      distMeters = const Distance().as(
        LengthUnit.Meter,
        LatLng(myPos.latitude, myPos.longitude),
        LatLng(member.latitude, member.longitude),
      );
    }

    final secondsAgo = DateTime.now().difference(member.lastUpdated).inSeconds;
    final isStale = member.isStale;
    final displayName = (member.name != null && member.name!.trim().isNotEmpty)
        ? member.name!.trim()
        : 'User ${member.id}';

    return EditorialSheetContainer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: colors.pillSecondaryBg,
                child: Text(
                  displayName.substring(0, 1).toUpperCase(),
                  style: AppTextStyles.editorialHeadline(
                    fontSize: 20,
                    color: colors.pillSecondaryFg,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayName,
                            style: AppTextStyles.editorialHeadline(
                              fontSize: 20,
                              color: colors.inkPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        EditorialBadge(
                          label: isStale ? 'STALE' : 'ONLINE',
                          color: isStale
                              ? colors.inkSecondary
                              : colors.statusOnline,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${member.id} • Update ${secondsAgo}s lalu',
                      style: AppTextStyles.caption(
                        fontSize: 11.5,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: EditorialStatTile(
                  label: 'Jarak',
                  value: distMeters != null
                      ? (distMeters < 1000
                          ? '${distMeters.toStringAsFixed(0)} m'
                          : '${(distMeters / 1000).toStringAsFixed(2)} km')
                      : '--',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EditorialStatTile(
                  label: 'Kecepatan',
                  value: (member.speedKmh ?? 0).toStringAsFixed(1),
                  unit: 'km/h',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: EditorialStatTile(
                  label: 'Baterai',
                  value: member.batteryPercent != null
                      ? '${member.batteryPercent}%'
                      : '--',
                  accentColor: (member.batteryPercent != null &&
                          member.batteryPercent! < 20)
                      ? colors.statusDanger
                      : colors.statusOnline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          EditorialPillButton(
            label: 'Fokuskan Kamera ke Rekan',
            icon: Icons.my_location_rounded,
            expand: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.read(focusedMemberProvider.notifier).state = member;
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
