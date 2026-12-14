import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/ui_helpers.dart';

class TacticalChatSheet extends ConsumerStatefulWidget {
  const TacticalChatSheet({super.key});

  @override
  ConsumerState<TacticalChatSheet> createState() => _TacticalChatSheetState();
}

class _TacticalChatSheetState extends ConsumerState<TacticalChatSheet> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  static const _quickPhrases = [
    '👍 Siap!',
    '🚀 Gas lanjut!',
    '⛽ Butuh SPBU / bensin',
    '⚠️ Hati-hati jalan licin / rusak',
    '🛑 Tunggu di depan',
    '☕ Istirahat sejenak',
    '👋 Tertinggal, tunggu ya',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(roomProvider.notifier).markChatAsRead();
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? presetText]) {
    final text = presetText ?? _textController.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();
    ref.read(roomProvider.notifier).sendChatMessage(text);
    if (presetText == null) {
      _textController.clear();
    }

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final s = ref.watch(appStringsProvider);
    final roomCode = ref.watch(roomProvider.select((r) => r.roomCode));
    final messages = ref.watch(roomProvider.select((r) => r.chatMessages));
    final myName =
        ref.watch(appSettingsProvider.select((st) => st.userName.trim()));
    final effectiveMyName = myName.isNotEmpty ? myName : 'ME';

    return EditorialSheetContainer(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.74,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialSheetHeader(
              title: s.tacticalChatTitle,
              subtitle: roomCode != null
                  ? s.roomChatSubtitle(roomCode, messages.length)
                  : s.soloModeChatSubtitle,
              icon: Icons.forum_outlined,
              trailing: IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: colors.inkSecondary,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: 14),

            // Quick Phrases
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _quickPhrases.map((phrase) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        phrase,
                        style: AppTextStyles.caption(
                          fontSize: 11.5,
                          color: colors.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      backgroundColor: colors.surfaceElevated,
                      shape: const StadiumBorder(),
                      side: BorderSide(color: colors.hairlineBorder),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      onPressed: () => _sendMessage(phrase),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Divider(color: colors.hairlineBorder),
            const SizedBox(height: 10),

            // Message Feed
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 34,
                            color: colors.inkSecondary.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.noChatYet,
                            style: AppTextStyles.title(
                              fontSize: 14,
                              color: colors.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.tapPhrasePrompt,
                            style: AppTextStyles.caption(
                              fontSize: 11.5,
                              color: colors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe = msg.userId == effectiveMyName ||
                            (msg.senderName != null &&
                                msg.senderName == effectiveMyName);

                        return _ChatBubble(message: msg, isMe: isMe);
                      },
                    ),
            ),
            const SizedBox(height: 12),

            // Input Bar
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                    style: AppTextStyles.body(
                      fontSize: 13.5,
                      color: colors.inkPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: s.typeTacticalMessage,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: colors.pillPrimaryBg,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _sendMessage(),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.send_rounded,
                        color: colors.pillPrimaryFg,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const _ChatBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 13,
              backgroundColor: colors.pillSecondaryBg,
              child: Text(
                message.callerDisplayName.substring(0, 1).toUpperCase(),
                style: AppTextStyles.caption(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: colors.pillSecondaryFg,
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
              decoration: BoxDecoration(
                color: isMe ? colors.pillPrimaryBg : colors.surfaceElevated,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                border: Border.all(
                  color: isMe ? colors.pillPrimaryBg : colors.hairlineBorder,
                  width: 0.8,
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe) ...[
                    Text(
                      message.callerDisplayName,
                      style: AppTextStyles.caption(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: colors.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    message.text,
                    style: AppTextStyles.body(
                      fontSize: 13.5,
                      color: isMe ? colors.pillPrimaryFg : colors.inkPrimary,
                      fontWeight: isMe ? FontWeight.w500 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    message.formattedTime,
                    style: AppTextStyles.monoMetric(
                      fontSize: 9.5,
                      color: isMe
                          ? colors.pillPrimaryFg.withValues(alpha: 0.65)
                          : colors.inkSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
