import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../models/tracker_models.dart';
import '../providers/tracker_providers.dart';
import '../screens/history/trip_history_screen.dart';
import '../utils/app_theme.dart';
import '../utils/custom_snackbar.dart';
import '../utils/ui_helpers.dart';
import 'modals/join_create_room_sheet.dart';
import 'modals/member_list_sheet.dart';
import 'modals/quick_ping_sheet.dart';
import 'modals/settings_sheet.dart';
import 'modals/tactical_chat_sheet.dart';
import 'modals/tactical_guide_sheet.dart';

class TopHeaderHub extends ConsumerStatefulWidget {
  const TopHeaderHub({super.key});

  @override
  ConsumerState<TopHeaderHub> createState() => _TopHeaderHubState();
}

class _TopHeaderHubState extends ConsumerState<TopHeaderHub> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(roomProvider.select((r) => r.status));
    final roomCode = ref.watch(roomProvider.select((r) => r.roomCode));
    final membersCount =
        ref.watch(roomProvider.select((r) => r.members.length));
    final unreadChat =
        ref.watch(roomProvider.select((r) => r.unreadChatCount));
    final enableBlur =
        ref.watch(appSettingsProvider.select((s) => s.enableGlassBlur));
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    return RepaintBoundary(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: FocusScope(
              child: Focus(
                onFocusChange: (hasFocus) {
                  if (!hasFocus && _isExpanded) {
                    setState(() => _isExpanded = false);
                  }
                },
                child: PremiumGlass(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  borderRadius: AppTheme.borderRadiusHub,
                  enableBlur: enableBlur,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, animation) =>
                          FadeTransition(opacity: animation, child: child),
                      child: _isExpanded
                          ? Row(
                              key: const ValueKey('expanded_hub'),
                              children: [
                                _PulseDot(status: status),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: const BouncingScrollPhysics(),
                                    child: Row(
                                      children: [
                                        _ActionButton(
                                          icon: Icons.map_outlined,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            _showMapStyleSheet(context, ref);
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.campaign_rounded,
                                          iconColor: colors.inkPrimary,
                                          backgroundColor:
                                              colors.surfaceElevated,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            _showQuickPingSheet(context);
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.forum_outlined,
                                          badgeCount:
                                              unreadChat > 0 ? unreadChat : null,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            _showChatSheet(context);
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.group_outlined,
                                          badgeCount: membersCount,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            if (roomCode == null) {
                                              showModalBottomSheet(
                                                context: context,
                                                backgroundColor:
                                                    Colors.transparent,
                                                isScrollControlled: true,
                                                builder: (_) =>
                                                    const JoinCreateRoomSheet(),
                                              );
                                            } else {
                                              _showMemberSheet(context);
                                            }
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.history_rounded,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            _showHistorySheet(context);
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.undo_rounded,
                                          iconColor: colors.statusWarning,
                                          backgroundColor:
                                              ref.watch(backtrackActiveProvider)
                                                  ? colors.statusWarning
                                                      .withValues(alpha: 0.16)
                                                  : null,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            final isAct = ref.read(
                                                backtrackActiveProvider);
                                            ref
                                                .read(backtrackActiveProvider
                                                    .notifier)
                                                .state = !isAct;
                                            CustomSnackbar.show(
                                              context,
                                              message: !isAct
                                                  ? s.backtrackActive
                                                  : s.backtrackDeactivated,
                                              type: SnackbarType.info,
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.settings_outlined,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            _showSettingsSheet(context);
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        _ActionButton(
                                          icon: Icons.menu_book_rounded,
                                          onTap: () {
                                            setState(() => _isExpanded = false);
                                            _showGuideSheet(context);
                                          },
                                        ),
                                        if (roomCode != null) ...[
                                          const SizedBox(width: 8),
                                          _ActionButton(
                                            icon: Icons.share_rounded,
                                            iconColor: colors.statusOnline,
                                            onTap: () {
                                              setState(
                                                  () => _isExpanded = false);
                                              HapticFeedback.lightImpact();
                                              Clipboard.setData(ClipboardData(
                                                  text: roomCode));
                                              SharePlus.instance.share(
                                                ShareParams(
                                                  text: s
                                                      .shareRoomInvite(roomCode),
                                                  subject: s.shareRoomSubject,
                                                ),
                                              );
                                              CustomSnackbar.show(
                                                context,
                                                message: s.roomCodeCopiedDetail(
                                                    roomCode),
                                                type: SnackbarType.success,
                                              );
                                            },
                                          ),
                                          const SizedBox(width: 8),
                                          _ActionButton(
                                            icon: Icons.logout_rounded,
                                            iconColor: colors.statusDanger,
                                            onTap: () {
                                              setState(
                                                  () => _isExpanded = false);
                                              HapticFeedback.lightImpact();
                                              _confirmLeaveRoom(context);
                                            },
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _ActionButton(
                                  icon: Icons.close_rounded,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    setState(() => _isExpanded = false);
                                  },
                                ),
                              ],
                            )
                          : Row(
                              key: const ValueKey('collapsed_hub'),
                              children: [
                                _PulseDot(status: status),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: roomCode != null
                                      ? InkWell(
                                          borderRadius:
                                              AppTheme.borderRadiusPill,
                                          onTap: () {
                                            HapticFeedback.lightImpact();
                                            Clipboard.setData(
                                                ClipboardData(text: roomCode));
                                            CustomSnackbar.show(
                                              context,
                                              message: s.roomCodeCopied,
                                              type: SnackbarType.success,
                                            );
                                          },
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 10,
                                                  vertical: 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: colors.surfaceElevated,
                                                  borderRadius:
                                                      AppTheme.borderRadiusPill,
                                                  border: Border.all(
                                                    color:
                                                        colors.hairlineBorder,
                                                    width: 0.8,
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .meeting_room_outlined,
                                                      size: 14,
                                                      color:
                                                          colors.inkSecondary,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Text(
                                                      roomCode,
                                                      style: AppTextStyles
                                                          .monoMetric(
                                                        fontSize: 13.5,
                                                        color:
                                                            colors.inkPrimary,
                                                      ).copyWith(
                                                        letterSpacing: 1.4,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(width: 6),
                                                    Icon(
                                                      Icons.copy_rounded,
                                                      size: 12,
                                                      color: colors.inkSecondary
                                                          .withValues(
                                                              alpha: 0.7),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            ClipOval(
                                              child: Image.asset(
                                                'assets/images/app_logo.png',
                                                height: 26,
                                                width: 26,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => Icon(
                                                  Icons.explore_outlined,
                                                  size: 22,
                                                  color: colors.inkPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                'Live Tracker',
                                                style: AppTextStyles
                                                    .editorialHeadline(
                                                  fontSize: 19,
                                                  color: colors.inkPrimary,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                                const SizedBox(width: 6),
                                if (roomCode != null) ...[
                                  _ActionButton(
                                    icon: Icons.campaign_rounded,
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      _showQuickPingSheet(context);
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                  _ActionButton(
                                    icon: Icons.forum_outlined,
                                    badgeCount:
                                        unreadChat > 0 ? unreadChat : null,
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      _showChatSheet(context);
                                    },
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                _ActionButton(
                                  icon: Icons.more_horiz_rounded,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    setState(() => _isExpanded = true);
                                  },
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showMapStyleSheet(BuildContext context, WidgetRef ref) {
    final mapStyles = ref.watch(mapStyleListProvider);
    final currentStyleId = ref.watch(mapStyleProvider.select((s) => s.id));
    final s = ref.read(appStringsProvider);
    final colors = AppTheme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => EditorialSheetContainer(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialSheetHeader(
                title: s.mapStyleAndEngine,
                icon: Icons.layers_outlined,
                trailing: IconButton(
                  icon: Icon(Icons.close_rounded,
                      size: 20, color: colors.inkSecondary),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: colors.hairlineBorder),
              const SizedBox(height: 8),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: mapStyles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final style = mapStyles[index];
                    final isSelected = currentStyleId == style.id;
                    return EditorialCard(
                      elevated: isSelected,
                      borderRadius: AppTheme.borderRadiusInner,
                      borderColor: isSelected
                          ? colors.inkPrimary.withValues(alpha: 0.45)
                          : colors.hairlineBorder,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        ref.read(mapStyleProvider.notifier).state = style;
                        Navigator.pop(ctx);
                      },
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  style.name,
                                  style: AppTextStyles.title(
                                    fontSize: 14.5,
                                    color: colors.inkPrimary,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  style.attribution,
                                  style: AppTextStyles.caption(
                                    fontSize: 11,
                                    color: colors.inkSecondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle_rounded,
                              color: colors.inkPrimary,
                              size: 20,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmLeaveRoom(BuildContext context) {
    final colors = AppTheme.of(context);
    final s = ref.read(appStringsProvider);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.borderRadiusCard,
          side: BorderSide(color: colors.hairlineBorder),
        ),
        title: Text(
          s.leaveRoomTitle,
          style: AppTextStyles.editorialHeadline(
            fontSize: 20,
            color: colors.inkPrimary,
          ),
        ),
        content: Text(
          s.leaveRoomDesc,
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
            label: s.leaveRoomConfirm,
            variant: EditorialButtonVariant.danger,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(roomProvider.notifier).leaveRoom();
              CustomSnackbar.show(
                context,
                message: s.leftRoomSuccess,
                type: SnackbarType.info,
              );
            },
          ),
        ],
      ),
    );
  }

  void _showQuickPingSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const QuickPingSelectorSheet(),
    );
  }

  void _showChatSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const TacticalChatSheet(),
    );
  }

  void _showMemberSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const MemberListSheet(),
    );
  }

  void _showHistorySheet(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TripHistoryScreen()),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const SettingsSheet(),
    );
  }

  void _showGuideSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const TacticalGuideSheet(),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final TrackingConnectionStatus status;
  const _PulseDot({required this.status});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _updateAnimation();
  }

  @override
  void didUpdateWidget(_PulseDot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    if (widget.status == TrackingConnectionStatus.disconnected) {
      _ctrl.stop();
      _ctrl.value = 0.0;
    } else {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final color = switch (widget.status) {
      TrackingConnectionStatus.connected => colors.statusOnline,
      TrackingConnectionStatus.reconnecting => colors.statusWarning,
      TrackingConnectionStatus.disconnected => colors.statusDanger,
    };

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.18 + 0.32 * _ctrl.value),
              blurRadius: 6,
              spreadRadius: 1.5,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int? badgeCount;
  final Color? iconColor;
  final Color? backgroundColor;

  static const double buttonSize = 40.0;
  static const double iconSize = 19.5;

  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.badgeCount,
    this.iconColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Material(
      color: backgroundColor ?? colors.surfaceElevated,
      shape: CircleBorder(
        side: BorderSide(color: colors.hairlineBorder, width: 0.8),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: iconSize, color: iconColor ?? colors.inkPrimary),
              if (badgeCount != null && badgeCount! > 0)
                Positioned(
                  top: 2,
                  right: 2,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: colors.pillPrimaryBg,
                      borderRadius: AppTheme.borderRadiusPill,
                    ),
                    child: Text(
                      badgeCount.toString(),
                      style: AppTextStyles.monoMetric(
                        fontSize: 9,
                        color: colors.pillPrimaryFg,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
