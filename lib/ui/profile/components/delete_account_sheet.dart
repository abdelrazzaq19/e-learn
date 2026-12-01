import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/data/remote/firebase_auth_service.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:gap/gap.dart';

/// Konfirmasi hapus akun. Mengembalikan `true` kalau akun berhasil dihapus.
abstract final class DeleteAccountSheet {
  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _DeleteAccountContent(),
    );
  }
}

class _DeleteAccountContent extends StatefulWidget {
  const _DeleteAccountContent();

  @override
  State<_DeleteAccountContent> createState() => _DeleteAccountContentState();
}

class _DeleteAccountContentState extends State<_DeleteAccountContent> {
  final TextEditingController _password = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    FocusScope.of(context).unfocus();
    final service = FirebaseAuthService.instance;
    if (service.hasPasswordProvider && _password.text.isEmpty) {
      setState(() => _error = 'Enter your password to confirm.');
      return;
    }
    setState(() => _loading = true);
    final navigator = Navigator.of(context);
    try {
      await service.deleteAccount(password: _password.text);
      navigator.pop(true);
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPassword = FirebaseAuthService.instance.hasPasswordProvider;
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
                Text('Delete account',
                    style: AppTextStyles.h5Bold
                        .copyWith(color: AppColors.current.error)),
                const Gap(12),
                Text(
                  'This permanently deletes your account and your learning progress. This cannot be undone.',
                  style: AppTextStyles.bodyLargeRegular
                      .copyWith(color: AppColors.current.greyscale600),
                ),
                if (hasPassword) ...[
                  const Gap(16),
                  CommonTextField(
                    controller: _password,
                    obscureText: true,
                    hintText: 'Your password',
                    prefixIconPath: Assets.icons.lock.path,
                    errorText: _error,
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                ] else if (_error != null) ...[
                  const Gap(12),
                  Text(_error!,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.current.error)),
                ],
                const Gap(24),
                Row(
                  children: [
                    Expanded(
                      child: CommonButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        title: 'Cancel',
                        visibleShadow: false,
                        backgroundColor: AppColors.current.primary100,
                        titleColor: AppColors.current.primary500,
                        fullWidth: true,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: CommonButton(
                        onPressed: _delete,
                        title: 'Delete',
                        fullWidth: true,
                        backgroundColor: AppColors.current.error,
                        loading: _loading,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
