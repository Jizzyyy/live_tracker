import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/tracker_providers.dart';
import '../utils/app_theme.dart';
import 'live_tracker_screen.dart';
import 'url_setup_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final AnimationController _pulseController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _pulseAnimation;

  String _statusText = 'Menginisialisasi subsistem GPS...';
  double _loadProgress = 0.25;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.96, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _runStartupSequence();
  }

  Future<void> _runStartupSequence() async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _statusText = 'Memeriksa protokol koneksi konvoi...';
      _loadProgress = 0.65;
    });

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _statusText = 'Telemetri siap • Memuat peta...';
      _loadProgress = 1.0;
    });

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final serverUrl = ref.read(appSettingsProvider).serverUrl;
    final Widget nextScreen = (serverUrl.isNotEmpty &&
            (serverUrl.startsWith('ws://') || serverUrl.startsWith('wss://')))
        ? const LiveTrackerScreen()
        : const UrlSetupScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => nextScreen,
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 650),
      ),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          width: 112,
                          height: 112,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.hairlineBorder,
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.28 : 0.05,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/app_logo.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(
                          Icons.explore_outlined,
                          size: 56,
                          color: colors.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Live Tracker',
                    style: AppTextStyles.editorialDisplay(
                      fontSize: 34,
                      color: colors.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'EDITORIAL CONVOY TELEMETRY',
                    style: AppTextStyles.hudLabel(
                      fontSize: 10.5,
                      letterSpacing: 3.2,
                      color: colors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 36),
                  Container(
                    width: 180,
                    height: 2.5,
                    decoration: BoxDecoration(
                      color: colors.hairlineBorder,
                      borderRadius: AppTheme.borderRadiusPill,
                    ),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.0, end: _loadProgress),
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      builder: (context, val, _) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: val,
                            child: Container(
                              decoration: BoxDecoration(
                                color: colors.inkPrimary,
                                borderRadius: AppTheme.borderRadiusPill,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _statusText,
                      key: ValueKey(_statusText),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body(
                        fontSize: 12.5,
                        color: colors.inkSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 52),
                  Text(
                    'CREATED BY KADHAFIINL',
                    style: AppTextStyles.hudLabel(
                      fontSize: 9.5,
                      letterSpacing: 2.6,
                      color: colors.inkSecondary.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
