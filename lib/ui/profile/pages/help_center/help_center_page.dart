import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/data/local/inbox_service.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/ui/inbox/components/chat_thread_sheet.dart';
import 'package:flutter_bloc_template/ui/profile/pages/help_center/components/contact_support_sheet.dart';
import 'package:flutter_bloc_template/ui/profile/pages/help_center/components/help_center_item_widget.dart';
import 'package:flutter_bloc_template/ui/profile/pages/help_center/help_center_data.dart';
import 'package:flutter_bloc_template/ui/widgets/custom_chip_widget.dart';
import 'package:gap/gap.dart';

@RoutePage()
class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final TextEditingController _search = TextEditingController();
  String? _category; // null = semua kategori

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<FaqItem> get _filtered {
    final q = _search.text.trim().toLowerCase();
    return faqItems.where((f) {
      if (_category != null && f.category != _category) return false;
      if (q.isEmpty) return true;
      return f.question.toLowerCase().contains(q) ||
          f.answer.toLowerCase().contains(q);
    }).toList();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openChat() async {
    await InboxService.instance.load();
    if (!mounted) return;
    await ChatThreadSheet.show(context, InboxService.supportThreadId);
  }

  Future<void> _openForm(String type) async {
    final sent = await ContactSupportSheet.show(context, initialType: type);
    if (sent == true && mounted)
      _snack('Message sent. Check your Inbox for the reply.');
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: HelpCenterTab.values.length,
      child: CommonScaffold(
        appBar: CommonAppBar(
          text: 'Help Center',
          centerTitle: false,
          onLeadingPressed: () => AutoRouter.of(context).back(),
        ),
        body: Padding(
          padding: const EdgeInsets.all(Dimens.paddingVerticalLarge),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TabBar(
                  tabs: HelpCenterTab.values
                      .map<Widget>((e) => Tab(text: e.fromTitle()))
                      .toList()),
              const Gap(Dimens.paddingVerticalLarge),
              Expanded(
                child: TabBarView(
                  children: [
                    _faqTab(),
                    _contactTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FAQ
  // ---------------------------------------------------------------------------

  Widget _faqTab() {
    final items = _filtered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            separatorBuilder: (_, __) => const Gap(12),
            itemCount: faqCategories.length + 1,
            itemBuilder: (_, int index) {
              final label = index == 0 ? 'All' : faqCategories[index - 1];
              final value = index == 0 ? null : faqCategories[index - 1];
              return CustomChipWidget(
                label: label,
                selected: _category == value,
                onSelected: (_) => setState(() => _category = value),
              );
            },
          ),
        ),
        const Gap(Dimens.paddingVerticalLarge),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          style: AppTextStyles.bodyLargeRegular
              .copyWith(color: AppColors.current.greyscale900),
          decoration: InputDecoration(
            hintText: 'Search questions',
            hintStyle: AppTextStyles.bodyLargeRegular
                .copyWith(color: AppColors.current.greyscale500),
            prefixIcon: Icon(Icons.search_rounded,
                color: AppColors.current.greyscale500),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: AppColors.current.greyscale500),
                    onPressed: () => setState(_search.clear),
                  ),
            filled: true,
            fillColor: AppColors.current.greyscale200,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const Gap(Dimens.paddingVerticalLarge),
        Expanded(
          child: items.isEmpty
              ? _noResult()
              : ListView.separated(
                  separatorBuilder: (_, __) =>
                      const Gap(Dimens.paddingVerticalLarge),
                  itemCount: items.length,
                  itemBuilder: (_, int index) {
                    final f = items[index];
                    return HelpCenterItemWidget(
                      key: ValueKey(f.question),
                      question: f.question,
                      answer: f.answer,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _noResult() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded,
                size: 48, color: AppColors.current.greyscale500),
            const Gap(12),
            Text('No questions found',
                style: AppTextStyles.h5Bold, textAlign: TextAlign.center),
            const Gap(6),
            Text(
              'Try a different keyword, or contact support from the Contact us tab.',
              style: AppTextStyles.bodyLargeRegular
                  .copyWith(color: AppColors.current.greyscale600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Contact us
  // ---------------------------------------------------------------------------

  Widget _contactTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _contactCard(
            icon: Icons.chat_bubble_outline_rounded,
            title: 'Chat with support',
            subtitle: 'Open your conversation with the LMS Support team.',
            onTap: _openChat,
          ),
          const Gap(14),
          _contactCard(
            icon: Icons.bug_report_outlined,
            title: 'Report a problem',
            subtitle: 'Tell us what is not working so we can fix it.',
            onTap: () => _openForm('Problem'),
          ),
          const Gap(14),
          _contactCard(
            icon: Icons.thumb_up_alt_outlined,
            title: 'Send feedback',
            subtitle: 'Share ideas or tell us what you like.',
            onTap: () => _openForm('Feedback'),
          ),
          const Gap(14),
          _contactCard(
            icon: Icons.help_outline_rounded,
            title: 'Ask a question',
            subtitle: 'Cannot find your answer in the FAQ? Ask us.',
            onTap: () => _openForm('Question'),
          ),
        ],
      ),
    );
  }

  Widget _contactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.current.greyscale200),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.current.primary100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.current.primary500, size: 26),
            ),
            const Gap(14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyXLargeBold),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.current.greyscale600),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.current.greyscale500),
          ],
        ),
      ),
    );
  }
}
