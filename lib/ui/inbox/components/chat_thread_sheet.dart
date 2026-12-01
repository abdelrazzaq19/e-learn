import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/data/local/inbox_service.dart';
import 'package:gap/gap.dart';

/// Layar percakapan dengan satu mentor / support, tampil sebagai bottom sheet.
abstract final class ChatThreadSheet {
  static Future<void> show(BuildContext context, String threadId) {
    InboxService.instance.openThread(threadId);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ChatThreadContent(threadId: threadId),
    ).whenComplete(InboxService.instance.closeThread);
  }
}

class _ChatThreadContent extends StatefulWidget {
  const _ChatThreadContent({required this.threadId});

  final String threadId;

  @override
  State<_ChatThreadContent> createState() => _ChatThreadContentState();
}

class _ChatThreadContentState extends State<_ChatThreadContent> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  int _lastCount = 0;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    InboxService.instance.send(widget.threadId, text);
    _input.clear();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.92;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: AnimatedBuilder(
            animation: InboxService.instance,
            builder: (context, _) {
              final thread = InboxService.instance.thread(widget.threadId);
              if (thread == null) return const SizedBox.shrink();
              if (thread.messages.length != _lastCount) {
                _lastCount = thread.messages.length;
                _scrollToEnd();
              }
              return Column(
                children: [
                  _header(context, thread),
                  Divider(height: 1, color: AppColors.current.greyscale200),
                  Expanded(
                    child: ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      itemCount: thread.messages.length,
                      itemBuilder: (_, i) => _bubble(thread.messages[i]),
                    ),
                  ),
                  _composer(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, ChatThread thread) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 8, 12),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.current.greyscale300,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
          const Gap(12),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.current.primary100,
                child: Text(
                  thread.initials,
                  style: AppTextStyles.bodyLargeBold
                      .copyWith(color: AppColors.current.primary500),
                ),
              ),
              const Gap(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(thread.name,
                        style: AppTextStyles.bodyXLargeBold,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(
                      thread.role,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.current.greyscale600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: Icon(Icons.close_rounded,
                    color: AppColors.current.greyscale900),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bubble(ChatMessage m) {
    final me = m.fromMe;
    final onPrimary = AppColors.current.onPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment:
            me ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.78),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: me
                    ? AppColors.current.primary500
                    : AppColors.current.greyscale200,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(me ? 18 : 4),
                  bottomRight: Radius.circular(me ? 4 : 18),
                ),
              ),
              child: Text(
                m.text,
                style: AppTextStyles.bodyLargeRegular.copyWith(
                  color: me ? onPrimary : AppColors.current.greyscale900,
                ),
              ),
            ),
          ),
          const Gap(4),
          Text(
            m.auto
                ? '${DateFormat('HH:mm').format(m.at)} · Automatic reply'
                : DateFormat('HH:mm').format(m.at),
            style: AppTextStyles.bodySmallSemiBold
                .copyWith(color: AppColors.current.greyscale500),
          ),
        ],
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              style: AppTextStyles.bodyLargeRegular
                  .copyWith(color: AppColors.current.greyscale900),
              decoration: InputDecoration(
                hintText: 'Type a message',
                hintStyle: AppTextStyles.bodyLargeRegular
                    .copyWith(color: AppColors.current.greyscale500),
                filled: true,
                fillColor: AppColors.current.greyscale200,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(100),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const Gap(10),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: AppColors.current.primary500, shape: BoxShape.circle),
              child: Icon(Icons.send_rounded,
                  color: AppColors.current.onPrimary, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
