import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:share_plus/share_plus.dart';

import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/custom_snackbar.dart';
import '../../utils/ui_helpers.dart';

class MemberListSheet extends ConsumerWidget {
  const MemberListSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members =
        ref.watch(roomProvider.select((r) => r.members.values.toList()));
    final roomCode = ref.watch(roomProvider.select((r) => r.roomCode));
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    return EditorialSheetContainer(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialSheetHeader(
              title: s.activeGroupTitle,
              icon: Icons.group_outlined,
              trailing: EditorialBadge(
                label: s.activeOnline(members.length + 1),
                color: colors.statusOnline,
              ),
            ),
            const SizedBox(height: 16),

            if (roomCode != null) ...[
              EditorialCard(
                elevated: true,
                borderRadius: AppTheme.borderRadiusInner,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.meeting_room_outlined,
                      size: 18,
                      color: colors.inkSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ROOM ',
                      style: AppTextStyles.hudLabel(
                        fontSize: 10.5,
                        color: colors.inkSecondary,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        roomCode,
                        style: AppTextStyles.monoMetric(
                          fontSize: 14.5,
                          color: colors.inkPrimary,
                        ).copyWith(letterSpacing: 1.4),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.copy_rounded,
                        size: 17,
                        color: colors.inkPrimary,
                      ),
                      tooltip: 'Salin Kode',
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Clipboard.setData(ClipboardData(text: roomCode));
                        CustomSnackbar.show(
                          context,
                          message: s.roomCodeCopiedDetail(roomCode),
                          type: SnackbarType.success,
                        );
                      },
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.share_rounded,
                        size: 17,
                        color: colors.inkPrimary,
                      ),
                      tooltip: 'Bagikan Kode',
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        SharePlus.instance.share(
                          ShareParams(
                            text: s.shareRoomInvite(roomCode),
                            subject: s.shareRoomSubject,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            if (members.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(
                    s.youAreOnlyMember,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.body(
                      fontSize: 13.5,
                      color: colors.inkSecondary,
                    ),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: members.length,
                  separatorBuilder: (_, _) => Divider(color: colors.hairlineBorder),
                  itemBuilder: (context, index) {
                    final m = members[index];
                    final secondsAgo =
                        DateTime.now().difference(m.lastUpdated).inSeconds;
                    final isFresh = secondsAgo < 10;
                    final batteryIcon = m.batteryPercent != null
                        ? (m.batteryPercent! > 75
                            ? Icons.battery_full_rounded
                            : m.batteryPercent! > 30
                                ? Icons.battery_5_bar_rounded
                                : Icons.battery_alert_rounded)
                        : null;

                    final myPos =
                        ref.watch(locationStreamProvider).valueOrNull;
                    String? distStr;
                    if (!m.hasValidCoordinates) {
                      distStr = 'Menunggu GPS...';
                    } else if (myPos != null) {
                      final d = const Distance().as(
                        LengthUnit.Meter,
                        LatLng(myPos.latitude, myPos.longitude),
                        LatLng(m.latitude, m.longitude),
                      );
                      distStr = d < 1000
                          ? '${d.toStringAsFixed(0)} m'
                          : '${(d / 1000).toStringAsFixed(1)} km';
                    }

                    final displayName =
                        (m.name != null && m.name!.trim().isNotEmpty)
                            ? m.name!.trim()
                            : 'User ${m.id}';
                    final initialLetter = displayName.isNotEmpty
                        ? displayName.substring(0, 1).toUpperCase()
                        : '?';

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: colors.pillSecondaryBg,
                        child: Text(
                          initialLetter,
                          style: AppTextStyles.title(
                            fontSize: 14,
                            color: colors.pillSecondaryFg,
                          ),
                        ),
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              style: AppTextStyles.title(
                                fontSize: 14.5,
                                color: colors.inkPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isFresh
                                  ? colors.statusOnline
                                  : colors.inkSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFresh ? 'LIVE' : '${secondsAgo}s',
                            style: AppTextStyles.hudLabel(
                              fontSize: 9.5,
                              color: isFresh
                                  ? colors.statusOnline
                                  : colors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.speed_rounded,
                                  size: 12,
                                  color: colors.inkSecondary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  '${(m.speedKmh ?? 0).toStringAsFixed(1)} km/h',
                                  style: AppTextStyles.monoMetric(
                                    fontSize: 11.5,
                                    color: colors.inkSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            if (distStr != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.near_me_outlined,
                                    size: 12,
                                    color: colors.inkSecondary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    distStr,
                                    style: AppTextStyles.monoMetric(
                                      fontSize: 11.5,
                                      color: colors.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            if (batteryIcon != null &&
                                m.batteryPercent != null)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    batteryIcon,
                                    size: 13,
                                    color: m.batteryPercent! < 20
                                        ? colors.statusDanger
                                        : colors.statusOnline,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${m.batteryPercent}%',
                                    style: AppTextStyles.monoMetric(
                                      fontSize: 11.5,
                                      color: m.batteryPercent! < 20
                                          ? colors.statusDanger
                                          : colors.inkSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      trailing: IconButton(
                        style: IconButton.styleFrom(
                          backgroundColor: colors.pillSecondaryBg,
                          foregroundColor: colors.pillSecondaryFg,
                        ),
                        icon: const Icon(Icons.my_location_rounded, size: 18),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          ref.read(focusedMemberProvider.notifier).state = m;
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
