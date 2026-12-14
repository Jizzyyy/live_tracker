import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../src/core/services/websocket_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/custom_snackbar.dart';
import '../../utils/ui_helpers.dart';
import 'sos_modal_sheet.dart';
import 'tactical_guide_sheet.dart';

class SettingsSheet extends ConsumerStatefulWidget {
  const SettingsSheet({super.key});

  @override
  ConsumerState<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<SettingsSheet> {
  late final TextEditingController _userNameController;
  late final TextEditingController _urlController;
  late final TextEditingController _googleMapsApiKeyController;
  late final TextEditingController _cartoApiKeyController;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(appSettingsProvider);
    _userNameController = TextEditingController(text: settings.userName);
    _urlController = TextEditingController(text: settings.serverUrl);
    _googleMapsApiKeyController =
        TextEditingController(text: settings.googleMapsApiKey);
    _cartoApiKeyController = TextEditingController(text: settings.cartoApiKey);
  }

  @override
  void dispose() {
    _userNameController.dispose();
    _urlController.dispose();
    _googleMapsApiKeyController.dispose();
    _cartoApiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    return EditorialSheetContainer(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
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
                title: s.preferencesTitle,
                icon: Icons.tune_rounded,
                trailing: IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: colors.inkSecondary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(height: 20),

              // Identity & Language
              TextField(
                controller: _userNameController,
                style: AppTextStyles.body(
                  fontSize: 14,
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  labelText: s.callsignLabel,
                  hintText: s.callsignHint,
                  prefixIcon: Icon(
                    Icons.badge_outlined,
                    color: colors.inkSecondary,
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.check_circle_outline_rounded,
                      color: colors.inkPrimary,
                    ),
                    tooltip: s.saveCallsignTooltip,
                    onPressed: () {
                      final name = _userNameController.text.trim();
                      ref.read(appSettingsProvider.notifier).updateSettings(
                            settings.copyWith(userName: name),
                          );
                      FocusScope.of(context).unfocus();
                      CustomSnackbar.show(
                        context,
                        message: name.isNotEmpty
                            ? s.callsignSaved(name)
                            : s.callsignDisabled,
                        type: SnackbarType.success,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                s.appLanguageLabel.toUpperCase(),
                style: AppTextStyles.hudLabel(
                  fontSize: 10,
                  color: colors.inkSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppLanguage.values.map((lang) {
                  final isSelected = settings.language == lang;
                  return ChoiceChip(
                    avatar: Text(lang.flag),
                    label: Text(lang.label),
                    selected: isSelected,
                    selectedColor: colors.pillPrimaryBg,
                    backgroundColor: colors.surfaceElevated,
                    side: BorderSide(
                      color: isSelected
                          ? colors.pillPrimaryBg
                          : colors.hairlineBorder,
                    ),
                    labelStyle: AppTextStyles.caption(
                      fontSize: 12,
                      color: isSelected
                          ? colors.pillPrimaryFg
                          : colors.inkPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    onSelected: (val) {
                      if (val) {
                        HapticFeedback.selectionClick();
                        ref.read(appSettingsProvider.notifier).updateSettings(
                              settings.copyWith(language: lang),
                            );
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),

              // Server & Map API Keys
              TextField(
                controller: _urlController,
                style: AppTextStyles.monoMetric(
                  fontSize: 13.5,
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  labelText: 'WebSocket Server URL',
                  hintText: 'ws://192.168.x.x:8080',
                  suffixIcon: _isTesting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          icon: Icon(
                            Icons.sync_rounded,
                            color: colors.inkPrimary,
                          ),
                          tooltip: s.testAndConnectTooltip,
                          onPressed: () async {
                            final url = _urlController.text.trim();
                            if (url.isEmpty) return;
                            setState(() => _isTesting = true);
                            CustomSnackbar.show(
                              context,
                              message: s.testingServer,
                              type: SnackbarType.info,
                            );

                            final isAlive =
                                await WebSocketService.testConnection(url);
                            if (!mounted) return;
                            setState(() => _isTesting = false);

                            ref
                                .read(appSettingsProvider.notifier)
                                .updateSettings(
                                  settings.copyWith(serverUrl: url),
                                );
                            ref.read(roomProvider.notifier).reconnect();

                            if (!context.mounted) return;
                            FocusScope.of(context).unfocus();
                            CustomSnackbar.show(
                              context,
                              message:
                                  isAlive ? s.serverOnline : s.serverOffline,
                              type: isAlive
                                  ? SnackbarType.success
                                  : SnackbarType.warning,
                            );
                          },
                        ),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _googleMapsApiKeyController,
                style: AppTextStyles.monoMetric(
                  fontSize: 13.5,
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  labelText: 'Google Maps API Key',
                  hintText: 'AIzaSy...',
                  helperText: 'Roadmap / Satellite / Terrain',
                  helperMaxLines: 1,
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.check_circle_outline_rounded,
                      color: colors.inkPrimary,
                    ),
                    tooltip: s.saveApiKeyTooltip,
                    onPressed: () {
                      final key = _googleMapsApiKeyController.text.trim();
                      ref.read(appSettingsProvider.notifier).updateSettings(
                            settings.copyWith(googleMapsApiKey: key),
                          );
                      FocusScope.of(context).unfocus();
                      CustomSnackbar.show(
                        context,
                        message: key.isNotEmpty
                            ? s.googleMapsKeySaved
                            : s.googleMapsKeyDisabled,
                        type: SnackbarType.success,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _cartoApiKeyController,
                style: AppTextStyles.monoMetric(
                  fontSize: 13.5,
                  color: colors.inkPrimary,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  labelText: 'CartoDB API Key',
                  hintText: 'carto_api_key_xxx...',
                  helperText: 'Default: Esri Dark Canvas (Watermark-free)',
                  helperMaxLines: 1,
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.check_circle_outline_rounded,
                      color: colors.inkPrimary,
                    ),
                    tooltip: s.saveApiKeyTooltip,
                    onPressed: () {
                      final key = _cartoApiKeyController.text.trim();
                      ref.read(appSettingsProvider.notifier).updateSettings(
                            settings.copyWith(cartoApiKey: key),
                          );
                      FocusScope.of(context).unfocus();
                      CustomSnackbar.show(
                        context,
                        message: key.isNotEmpty
                            ? s.cartoKeySaved
                            : s.cartoKeyDisabled,
                        type: SnackbarType.success,
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Toggles
              _SettingsTile(
                title: s.darkMapThemeTitle,
                subtitle: s.darkMapThemeSubtitle,
                icon: Icons.dark_mode_outlined,
                value: settings.isDarkMode,
                onChanged: (val) {
                  ref.read(appSettingsProvider.notifier).updateSettings(
                        settings.copyWith(isDarkMode: val),
                      );
                  ref.read(mapStyleProvider.notifier).state =
                      val ? availableMapStyles[0] : availableMapStyles[1];
                },
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: 'Efek Frosted Glass HUD',
                subtitle: 'Aktifkan blur real-time di header & dock peta',
                icon: Icons.blur_on_rounded,
                value: settings.enableGlassBlur,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(settings.copyWith(enableGlassBlur: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.highAccuracyTitle,
                subtitle: s.highAccuracySubtitle,
                icon: Icons.gps_fixed_rounded,
                value: settings.highAccuracyGps,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(settings.copyWith(highAccuracyGps: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.backgroundServiceTitle,
                subtitle: s.backgroundServiceSubtitle,
                icon: Icons.autorenew_rounded,
                value: settings.backgroundService,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(settings.copyWith(backgroundService: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.soundAlertsTitle,
                subtitle: s.soundAlertsSubtitle,
                icon: Icons.volume_up_outlined,
                value: settings.soundAlertsEnabled,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(settings.copyWith(soundAlertsEnabled: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.hapticAlertsTitle,
                subtitle: s.hapticAlertsSubtitle,
                icon: Icons.vibration_rounded,
                value: settings.hapticAlertsEnabled,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(
                        settings.copyWith(hapticAlertsEnabled: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.smartAutoPauseTitle,
                subtitle: s.smartAutoPauseSubtitle,
                icon: Icons.pause_circle_outline_rounded,
                value: settings.smartAutoPause,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(settings.copyWith(smartAutoPause: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.lowBandwidthTitle,
                subtitle: s.lowBandwidthSubtitle,
                icon: Icons.cell_tower_rounded,
                value: settings.lowBandwidthMode,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(settings.copyWith(lowBandwidthMode: val)),
              ),
              const SizedBox(height: 10),
              _SettingsTile(
                title: s.hazardWatchdogTitle,
                subtitle: s.hazardWatchdogSubtitle,
                icon: Icons.warning_amber_rounded,
                value: settings.hazardProximityAlert,
                onChanged: (val) => ref
                    .read(appSettingsProvider.notifier)
                    .updateSettings(
                        settings.copyWith(hazardProximityAlert: val)),
              ),
              const SizedBox(height: 20),

              EditorialPillButton(
                label: s.broadcastSosButton,
                icon: Icons.sos_rounded,
                variant: EditorialButtonVariant.danger,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: () {
                  HapticFeedback.heavyImpact();
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => const SosModalSheet(),
                  );
                },
              ),
              const SizedBox(height: 10),
              EditorialPillButton(
                label: s.openTacticalGuide,
                icon: Icons.menu_book_rounded,
                variant: EditorialButtonVariant.secondary,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (_) => const TacticalGuideSheet(),
                  );
                },
              ),
              const SizedBox(height: 14),
              EditorialPillButton(
                label: s.done,
                variant: EditorialButtonVariant.primary,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 15),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    return EditorialCard(
      elevated: true,
      borderRadius: AppTheme.borderRadiusInner,
      padding: EdgeInsets.zero,
      child: SwitchListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        secondary: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: colors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: colors.hairlineBorder, width: 0.8),
          ),
          child: Icon(icon, size: 18, color: colors.inkPrimary),
        ),
        title: Text(
          title,
          style: AppTextStyles.title(fontSize: 14, color: colors.inkPrimary),
        ),
        subtitle: Text(
          subtitle,
          style: AppTextStyles.caption(
            fontSize: 11.5,
            color: colors.inkSecondary,
          ),
        ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
