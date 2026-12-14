import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/custom_snackbar.dart';
import '../../utils/ui_helpers.dart';

class JoinCreateRoomSheet extends ConsumerStatefulWidget {
  const JoinCreateRoomSheet({super.key});

  @override
  ConsumerState<JoinCreateRoomSheet> createState() =>
      _JoinCreateRoomSheetState();
}

class _JoinCreateRoomSheetState extends ConsumerState<JoinCreateRoomSheet> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      roomProvider.select((r) => r.status == TrackingConnectionStatus.reconnecting),
    );
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    ref.listen(
      roomProvider.select((r) => (status: r.status, roomCode: r.roomCode)),
      (prev, next) {
        if (next.status == TrackingConnectionStatus.connected &&
            next.roomCode != null &&
            prev?.roomCode == null) {
          CustomSnackbar.show(
            context,
            message: s.enteredRoomSuccess(next.roomCode!),
            type: SnackbarType.success,
          );
          Navigator.pop(context);
        }
      },
    );

    ref.listen(roomProvider.select((r) => r.lastError), (prev, next) {
      if (next != null) {
        CustomSnackbar.show(context, message: next, type: SnackbarType.error);
        ref.read(roomProvider.notifier).clearError();
      }
    });

    return EditorialSheetContainer(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
      child: Skeletonizer(
        enabled: isLoading,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialSheetHeader(
                title: s.joinCreateRoomTitle,
                icon: Icons.meeting_room_outlined,
              ),
              const SizedBox(height: 22),
              EditorialPillButton(
                label: s.createNewRoomButton,
                icon: Icons.add_circle_outline_rounded,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 15),
                onPressed: isLoading
                    ? null
                    : () => ref.read(roomProvider.notifier).createRoom(),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  children: [
                    Expanded(child: Divider(color: colors.hairlineBorder)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(
                        s.orEnterCode,
                        style: AppTextStyles.caption(
                          fontSize: 12,
                          color: colors.inkSecondary,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: colors.hairlineBorder)),
                  ],
                ),
              ),
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                maxLength: 6,
                enabled: !isLoading,
                decoration: InputDecoration(
                  counterText: '',
                  labelText: s.roomCodeFieldLabel,
                  hintText: s.roomCodeFieldHint,
                  prefixIcon: Icon(
                    Icons.tag_rounded,
                    color: colors.inkSecondary,
                  ),
                ),
                style: AppTextStyles.monoMetric(
                  fontSize: 18,
                  color: colors.inkPrimary,
                ).copyWith(letterSpacing: 2.2),
              ),
              const SizedBox(height: 16),
              EditorialPillButton(
                label: s.joinRoomButton,
                icon: Icons.login_rounded,
                variant: EditorialButtonVariant.secondary,
                expand: true,
                padding: const EdgeInsets.symmetric(vertical: 15),
                onPressed: isLoading
                    ? null
                    : () {
                        final code = _codeController.text.trim();
                        if (code.length >= 6) {
                          ref.read(roomProvider.notifier).joinRoom(code);
                        } else {
                          CustomSnackbar.show(
                            context,
                            message: s.roomCodeLengthError,
                            type: SnackbarType.error,
                          );
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
