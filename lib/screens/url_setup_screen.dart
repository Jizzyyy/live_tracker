import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tracker_providers.dart';
import '../src/core/services/websocket_service.dart';
import '../utils/app_theme.dart';
import '../utils/custom_snackbar.dart';
import '../utils/ui_helpers.dart';
import 'live_tracker_screen.dart';

class UrlSetupScreen extends ConsumerStatefulWidget {
  const UrlSetupScreen({super.key});

  @override
  ConsumerState<UrlSetupScreen> createState() => _UrlSetupScreenState();
}

class _UrlSetupScreenState extends ConsumerState<UrlSetupScreen> {
  late final TextEditingController _urlCtrl;
  bool _isTesting = false;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(
      text: ref.read(appSettingsProvider).serverUrl,
    );
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleInitialize() async {
    String url = _urlCtrl.text.trim();
    if (url.isEmpty) {
      CustomSnackbar.show(
        context,
        message: 'URL tidak boleh kosong',
        type: SnackbarType.error,
      );
      return;
    }

    url = WebSocketService.toWsUrl(url);

    setState(() => _isTesting = true);
    CustomSnackbar.show(
      context,
      message: 'Menguji koneksi ke server...',
      type: SnackbarType.info,
    );

    final isAlive = await WebSocketService.testConnection(url);
    if (!mounted) return;
    setState(() => _isTesting = false);

    final settings = ref.read(appSettingsProvider);
    ref.read(appSettingsProvider.notifier).updateSettings(
          settings.copyWith(serverUrl: url),
        );

    if (isAlive) {
      ref.read(roomProvider.notifier).reconnect();
      if (!mounted) return;
      CustomSnackbar.show(
        context,
        message: 'Server terhubung! Masuk dalam Mode Grup.',
        type: SnackbarType.success,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LiveTrackerScreen()),
      );
      return;
    }

    if (!mounted) return;
    _showOfflineDialog(url);
  }

  void _showOfflineDialog(String url) {
    final colors = AppTheme.of(context);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.borderRadiusCard,
          side: BorderSide(color: colors.hairlineBorder),
        ),
        title: Text(
          'Server Tidak Terjangkau',
          style: AppTextStyles.editorialHeadline(
            fontSize: 20,
            color: colors.inkPrimary,
          ),
        ),
        content: Text(
          'Gagal terhubung ke $url. Tetap masuk dalam Mode Solo (Offline)? Fitur grup tidak akan tersedia.',
          style: AppTextStyles.body(
            fontSize: 14,
            color: colors.inkSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Coba Lagi',
              style: AppTextStyles.title(
                fontSize: 13.5,
                color: colors.inkSecondary,
              ),
            ),
          ),
          EditorialPillButton(
            label: 'Masuk Mode Solo',
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LiveTrackerScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: EditorialCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 32,
                ),
                borderRadius: AppTheme.borderRadiusHub,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: colors.surfaceElevated,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.hairlineBorder,
                          width: 1.0,
                        ),
                      ),
                      child: Icon(
                        Icons.satellite_alt_rounded,
                        size: 32,
                        color: colors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Server Uplink',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.editorialDisplay(
                        fontSize: 28,
                        color: colors.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Masukkan URL server WebSocket untuk menyinkronkan posisi konvoi dan telemetri secara real-time.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        fontSize: 14,
                        color: colors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _urlCtrl,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) =>
                          _isTesting ? null : _handleInitialize(),
                      style: AppTextStyles.monoMetric(
                        fontSize: 14,
                        color: colors.inkPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: 'WebSocket URL',
                        hintText: 'wss://your-server.example.com',
                        prefixIcon: Icon(
                          Icons.link_rounded,
                          color: colors.inkSecondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    EditorialPillButton(
                      label: 'Hubungkan Server',
                      icon: Icons.arrow_forward_rounded,
                      isLoading: _isTesting,
                      expand: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 15,
                      ),
                      onPressed: _isTesting ? null : _handleInitialize,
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
