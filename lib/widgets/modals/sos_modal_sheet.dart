import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/sound_manager.dart';
import '../../utils/ui_helpers.dart';

class SosModalSheet extends ConsumerStatefulWidget {
  const SosModalSheet({super.key});

  @override
  ConsumerState<SosModalSheet> createState() => _SosModalSheetState();
}

class _SosModalSheetState extends ConsumerState<SosModalSheet> {
  final _noteController = TextEditingController();
  String _selectedPreset = '🚨 Butuh Bantuan Segera';

  static const _presets = [
    '🚨 Butuh Bantuan Segera',
    '⚠️ Kecelakaan / Jatuh',
    '🔧 Kerusakan Mesin / Ban Bocor',
    '⛽ Kehabisan Bahan Bakar',
    '🌧️ Terjebak Cuaca Buruk / Tersesat',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final s = ref.watch(appStringsProvider);
    final activeSos = ref.watch(roomProvider.select((r) => r.activeSos));
    final inRoom = ref.watch(roomProvider.select((r) => r.roomCode != null));

    return EditorialSheetContainer(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.82,
        ),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialSheetHeader(
                title: s.emergencySosTitle,
                subtitle: inRoom
                    ? s.emergencySosSubtitleRoom
                    : s.emergencySosSubtitleSolo,
                icon: Icons.sos_rounded,
                iconColor: colors.statusDanger,
              ),
              const SizedBox(height: 18),

              if (activeSos != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.statusDanger.withValues(alpha: 0.12),
                    borderRadius: AppTheme.borderRadiusInner,
                    border: Border.all(
                      color: colors.statusDanger.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: colors.statusDanger,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'SOS AKTIF: ${activeSos.userId}',
                              style: AppTextStyles.title(
                                fontSize: 13.5,
                                color: colors.statusDanger,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        activeSos.note,
                        style: AppTextStyles.body(
                          fontSize: 13.5,
                          color: colors.inkPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                EditorialPillButton(
                  label: s.dismissSosButton,
                  icon: Icons.check_circle_outline_rounded,
                  variant: EditorialButtonVariant.secondary,
                  expand: true,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    ref.read(roomProvider.notifier).dismissSos();
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 16),
              ],

              Text(
                s.selectEmergencyCategory.toUpperCase(),
                style: AppTextStyles.hudLabel(
                  fontSize: 10,
                  color: colors.inkSecondary,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _presets.map((preset) {
                  final isSelected = _selectedPreset == preset;
                  return ChoiceChip(
                    label: Text(preset),
                    selected: isSelected,
                    selectedColor: colors.statusDanger.withValues(alpha: 0.18),
                    backgroundColor: colors.surfaceElevated,
                    side: BorderSide(
                      color: isSelected
                          ? colors.statusDanger
                          : colors.hairlineBorder,
                    ),
                    labelStyle: AppTextStyles.caption(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color:
                          isSelected ? colors.statusDanger : colors.inkPrimary,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedPreset = preset);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                style: AppTextStyles.body(
                  fontSize: 13.5,
                  color: colors.inkPrimary,
                ),
                decoration: InputDecoration(
                  hintText: s.additionalNotesOptional,
                ),
              ),
              const SizedBox(height: 20),
              EditorialPillButton(
                label: s.sendSosButton,
                icon: Icons.warning_rounded,
                variant: EditorialButtonVariant.danger,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 15),
                onPressed: () {
                  SoundManager.playEmergencyAlarm();
                  final pos = ref.read(locationStreamProvider).valueOrNull;
                  final note = _noteController.text.trim().isNotEmpty
                      ? '$_selectedPreset - ${_noteController.text.trim()}'
                      : _selectedPreset;

                  ref.read(roomProvider.notifier).sendSosAlert(
                        note,
                        lat: pos?.latitude,
                        lng: pos?.longitude,
                      );

                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
