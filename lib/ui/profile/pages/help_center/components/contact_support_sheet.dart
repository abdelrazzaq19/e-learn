import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/data/local/inbox_service.dart';
import 'package:flutter_bloc_template/ui/widgets/custom_chip_widget.dart';
import 'package:gap/gap.dart';

/// Form singkat untuk melaporkan masalah, memberi masukan, atau bertanya.
/// Pesannya dikirim ke percakapan "LMS Support" di Inbox.
abstract final class ContactSupportSheet {
  static Future<bool?> show(BuildContext context,
      {String initialType = 'Problem'}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContactSupportContent(initialType: initialType),
    );
  }
}

class _ContactSupportContent extends StatefulWidget {
  const _ContactSupportContent({required this.initialType});

  final String initialType;

  @override
  State<_ContactSupportContent> createState() => _ContactSupportContentState();
}

class _ContactSupportContentState extends State<_ContactSupportContent> {
  static const _types = ['Problem', 'Feedback', 'Question'];

  late String _type = widget.initialType;
  final TextEditingController _message = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    final text = _message.text.trim();
    if (text.length < 10) {
      setState(() => _error = 'Please write at least 10 characters.');
      return;
    }
    await InboxService.instance.load();
    InboxService.instance.send(InboxService.supportThreadId, '[$_type] $text');
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.current.greyscale300,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const Gap(20),
                Text('Contact support', style: AppTextStyles.h5Bold),
                const Gap(6),
                Text(
                  'Your message goes to the LMS Support chat in your Inbox.',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.current.greyscale600),
                ),
                const Gap(16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _types
                      .map((t) => CustomChipWidget(
                            label: t,
                            selected: _type == t,
                            onSelected: (_) => setState(() => _type = t),
                          ))
                      .toList(),
                ),
                const Gap(16),
                TextField(
                  controller: _message,
                  minLines: 4,
                  maxLines: 6,
                  maxLength: 500,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  style: AppTextStyles.bodyLargeRegular
                      .copyWith(color: AppColors.current.greyscale900),
                  decoration: InputDecoration(
                    hintText:
                        'Describe what happened or what you would like to ask',
                    hintStyle: AppTextStyles.bodyLargeRegular
                        .copyWith(color: AppColors.current.greyscale500),
                    errorText: _error,
                    filled: true,
                    fillColor: AppColors.current.greyscale200,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const Gap(16),
                CommonButton(onPressed: _send, title: 'Send', fullWidth: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
