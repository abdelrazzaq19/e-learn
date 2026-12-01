import 'package:auto_route/auto_route.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/data/local/inbox_service.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/ui/inbox/components/chat_thread_sheet.dart';
import 'package:gap/gap.dart';

import '../../base/constants/ui/app_colors.dart';
import '../../base/shared_view/common_app_bar.dart';
import '../../base/shared_view/common_scaffold.dart';
import '../../resource/generated/assets.gen.dart';

@RoutePage()
class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  final TextEditingController _search = TextEditingController();
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    InboxService.instance.load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _query => _search.text.trim().toLowerCase();

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _search.clear();
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: InboxTab.values.length,
      child: CommonScaffold(
        appBar: CommonAppBar(
          text: 'Inbox',
          automaticallyImplyLeading: false,
          leadingWidth: 0,
          leadingIcon: LeadingIcon.none,
          centerTitle: false,
          actions: [
            IconButton(
              onPressed: _toggleSearch,
              icon: _searching
                  ? Icon(Icons.close_rounded,
                      size: 28, color: AppColors.current.greyscale900)
                  : Assets.icons.searchLight.svg(
                      width: 28,
                      height: 28,
                      colorFilter: ColorFilter.mode(
                          AppColors.current.greyscale900, BlendMode.srcIn),
                    ),
            ),
            PopupMenuButton<String>(
              icon: Assets.icons.moreCircleLight.svg(
                width: 28,
                height: 28,
                colorFilter: ColorFilter.mode(
                    AppColors.current.greyscale900, BlendMode.srcIn),
              ),
              onSelected: (value) {
                if (value == 'read') {
                  InboxService.instance.markAllRead();
                  _snack('All chats marked as read.');
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem<String>(
                    value: 'read', child: Text('Mark all as read')),
              ],
            ),
          ],
        ),
        body: AnimatedBuilder(
          animation: InboxService.instance,
          builder: (context, _) {
            final unread = InboxService.instance.totalUnread;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  color: AppColors.current.otherWhite,
                  padding: const EdgeInsets.all(24).copyWith(bottom: 0),
                  child: TabBar(
                    tabs: InboxTab.values
                        .map<Widget>((e) => _tab(e, unread))
                        .toList(),
                  ),
                ),
                if (_searching) _searchField(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _chatsTab(context),
                      _callsTab(context),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tab(InboxTab tab, int unread) {
    if (tab != InboxTab.chat || unread == 0) return Tab(text: tab.fromTitle());
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tab.fromTitle()),
          const Gap(6),
          _badge(unread),
        ],
      ),
    );
  }

  Widget _badge(int count) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: AppColors.current.primary500,
          borderRadius: BorderRadius.circular(100)),
      child: Text(
        '$count',
        style: AppTextStyles.bodySmallSemiBold
            .copyWith(color: AppColors.current.onPrimary),
      ),
    );
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: TextField(
        controller: _search,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        style: AppTextStyles.bodyLargeRegular
            .copyWith(color: AppColors.current.greyscale900),
        decoration: InputDecoration(
          hintText: 'Search name or message',
          hintStyle: AppTextStyles.bodyLargeRegular
              .copyWith(color: AppColors.current.greyscale500),
          prefixIcon:
              Icon(Icons.search_rounded, color: AppColors.current.greyscale500),
          filled: true,
          fillColor: AppColors.current.greyscale200,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Chats
  // ---------------------------------------------------------------------------

  Widget _chatsTab(BuildContext context) {
    final q = _query;
    final threads = InboxService.instance.threads.where((t) {
      if (q.isEmpty) return true;
      return t.name.toLowerCase().contains(q) ||
          (t.last?.text.toLowerCase().contains(q) ?? false);
    }).toList();

    if (threads.isEmpty) {
      return _empty(
        icon: Icons.chat_bubble_outline_rounded,
        title: q.isEmpty ? 'No messages yet' : 'No results found',
        message: q.isEmpty
            ? 'Your conversations with mentors will show up here.'
            : 'Try a different name or keyword.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: threads.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: AppColors.current.greyscale200),
      itemBuilder: (_, i) => _chatRow(context, threads[i]),
    );
  }

  Widget _chatRow(BuildContext context, ChatThread t) {
    final last = t.last;
    final hasUnread = t.unread > 0;
    final preview =
        last == null ? '' : (last.fromMe ? 'You: ${last.text}' : last.text);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => ChatThreadSheet.show(context, t.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.current.primary100,
              child: Text(
                t.initials,
                style: AppTextStyles.bodyXLargeBold
                    .copyWith(color: AppColors.current.primary500),
              ),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.name,
                      style: AppTextStyles.bodyXLargeBold,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const Gap(4),
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (hasUnread
                            ? AppTextStyles.bodyMediumBold
                            : AppTextStyles.bodyMedium)
                        .copyWith(
                      color: hasUnread
                          ? AppColors.current.greyscale900
                          : AppColors.current.greyscale600,
                    ),
                  ),
                ],
              ),
            ),
            const Gap(12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  last == null ? '' : chatTimeLabel(last.at),
                  style: AppTextStyles.bodySmallSemiBold.copyWith(
                    color: hasUnread
                        ? AppColors.current.primary500
                        : AppColors.current.greyscale500,
                  ),
                ),
                const Gap(6),
                if (hasUnread) _badge(t.unread) else const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Calls
  // ---------------------------------------------------------------------------

  Widget _callsTab(BuildContext context) {
    final q = _query;
    final calls = InboxService.instance.calls
        .where((c) => q.isEmpty || c.name.toLowerCase().contains(q))
        .toList();

    if (calls.isEmpty) {
      return _empty(
        icon: Icons.call_outlined,
        title: q.isEmpty ? 'No calls yet' : 'No results found',
        message: q.isEmpty
            ? 'Your call history with mentors will show up here.'
            : 'Try a different name.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      itemCount: calls.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: AppColors.current.greyscale200),
      itemBuilder: (_, i) => _callRow(calls[i]),
    );
  }

  Widget _callRow(CallRecord c) {
    final missed = c.kind == CallKind.missed;
    final icon = switch (c.kind) {
      CallKind.missed => Icons.call_missed_rounded,
      CallKind.incoming => Icons.call_received_rounded,
      CallKind.outgoing => Icons.call_made_rounded,
    };
    final label = switch (c.kind) {
      CallKind.missed => 'Missed',
      CallKind.incoming => 'Incoming',
      CallKind.outgoing => 'Outgoing',
    };
    final color =
        missed ? AppColors.current.error : AppColors.current.greyscale600;
    final duration = c.minutes > 0 ? ' · ${c.minutes} min' : '';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.current.primary100,
            child: Text(
              c.initials,
              style: AppTextStyles.bodyXLargeBold
                  .copyWith(color: AppColors.current.primary500),
            ),
          ),
          const Gap(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.name,
                  style: AppTextStyles.bodyXLargeBold
                      .copyWith(color: missed ? AppColors.current.error : null),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(4),
                Row(
                  children: [
                    Icon(icon, size: 16, color: color),
                    const Gap(4),
                    Expanded(
                      child: Text(
                        '$label$duration · ${DateFormat('d MMM, HH:mm').format(c.at)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.current.greyscale600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _snack(
                'Voice calls are not available yet. Send a message instead.'),
            icon: Icon(Icons.call_rounded, color: AppColors.current.primary500),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Kosong
  // ---------------------------------------------------------------------------

  Widget _empty(
      {required IconData icon,
      required String title,
      required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: AppColors.current.primary100),
              child: Icon(icon, size: 40, color: AppColors.current.primary500),
            ),
            const Gap(20),
            Text(title,
                style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
            const Gap(8),
            Text(
              message,
              style: AppTextStyles.bodyLargeRegular
                  .copyWith(color: AppColors.current.greyscale600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
