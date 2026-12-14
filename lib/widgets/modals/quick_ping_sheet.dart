import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/custom_snackbar.dart';
import '../../utils/sound_manager.dart';
import '../../utils/ui_helpers.dart';

class QuickPingSelectorSheet extends ConsumerWidget {
  const QuickPingSelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppTheme.of(context);
    final s = ref.watch(appStringsProvider);
    final inRoom = ref.watch(roomProvider.select((r) => r.roomCode != null));

    final cueConfigs = [
      (
        cue: TacticalCueType.regroup,
        title: 'Regroup / Kumpul',
        subtitle: 'Minta rekan memperlambat & berkumpul',
        icon: Icons.groups_rounded,
        color: colors.inkPrimary,
      ),
      (
        cue: TacticalCueType.hazard,
        title: 'Bahaya di Depan',
        subtitle: 'Peringatan lubang, jalan licin, atau rintangan',
        icon: Icons.warning_amber_rounded,
        color: colors.statusDanger,
      ),
      (
        cue: TacticalCueType.fuel,
        title: 'Isi Bensin / SPBU',
        subtitle: 'Butuh isi bahan bakar di SPBU terdekat',
        icon: Icons.local_gas_station_rounded,
        color: colors.statusWarning,
      ),
      (
        cue: TacticalCueType.turnLeft,
        title: 'Siap Belok Kiri',
        subtitle: 'Instruksi navigasi belok kiri di persimpangan',
        icon: Icons.turn_left_rounded,
        color: colors.statusOnline,
      ),
      (
        cue: TacticalCueType.turnRight,
        title: 'Siap Belok Kanan',
        subtitle: 'Instruksi navigasi belok kanan di persimpangan',
        icon: Icons.turn_right_rounded,
        color: colors.statusOnline,
      ),
      (
        cue: TacticalCueType.rest,
        title: 'Istirahat / Coffee Stop',
        subtitle: 'Usulan menepi sejenak untuk istirahat',
        icon: Icons.coffee_rounded,
        color: colors.inkSecondary,
      ),
    ];

    return EditorialSheetContainer(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.78,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialSheetHeader(
                title: s.tacticalPingsTitle,
                subtitle: inRoom
                    ? s.tacticalPingsSubtitleRoom
                    : s.tacticalPingsSubtitleSolo,
                icon: Icons.campaign_rounded,
              ),
              const SizedBox(height: 18),
              ...cueConfigs.map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: EditorialCard(
                    elevated: true,
                    borderRadius: AppTheme.borderRadiusInner,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    onTap: () {
                      HapticFeedback.heavyImpact();
                      final myPos =
                          ref.read(locationStreamProvider).valueOrNull;
                      final settings = ref.read(appSettingsProvider);

                      ref.read(roomProvider.notifier).sendTacticalPing(
                            item.cue,
                            lat: myPos?.latitude,
                            lng: myPos?.longitude,
                          );

                      SoundManager.playTacticalCue(
                        item.cue,
                        soundEnabled: settings.soundAlertsEnabled,
                        hapticEnabled: settings.hapticAlertsEnabled,
                      );

                      Navigator.pop(context);

                      CustomSnackbar.show(
                        context,
                        message: inRoom
                            ? s.tacticalPingBroadcasted(item.title)
                            : s.tacticalPingActivatedSolo(item.title),
                        type: SnackbarType.success,
                      );
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: item.color.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(item.icon, color: item.color, size: 20),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: AppTextStyles.title(
                                  fontSize: 14.5,
                                  color: colors.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                style: AppTextStyles.caption(
                                  fontSize: 11.5,
                                  color: colors.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.send_rounded,
                          color: colors.inkSecondary,
                          size: 17,
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
