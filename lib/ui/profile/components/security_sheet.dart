import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/helper/validators.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/data/remote/firebase_auth_service.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/ui/profile/components/delete_account_sheet.dart';
import 'package:gap/gap.dart';

/// Pengaturan keamanan: verifikasi email, ganti password, dan hapus akun.
abstract final class SecuritySheet {
  static Future<void> show(BuildContext context) async {
    final deleted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _SecuritySheetContent(),
    );
    if (deleted != true) return;
    if (!context.mounted) return;
    AutoRouter.of(context).replaceAll([const LetInRoute()]);
  }
}

class _SecuritySheetContent extends StatefulWidget {
  const _SecuritySheetContent();

  @override
  State<_SecuritySheetContent> createState() => _SecuritySheetContentState();
}

class _SecuritySheetContentState extends State<_SecuritySheetContent> {
  final _service = FirebaseAuthService.instance;
  final TextEditingController _current = TextEditingController();
  final TextEditingController _new = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  late bool _verified = _service.isEmailVerified;
  bool _sending = false;
  bool _checking = false;
  bool _saving = false;
  String? _currentError;
  String? _newError;
  String? _confirmError;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sendVerification() async {
    setState(() => _sending = true);
    try {
      await _service.sendVerificationEmail();
      _toast('Verification email sent. Check your inbox.');
    } on AuthFailure catch (e) {
      _toast(e.message);
    }
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _refreshStatus() async {
    setState(() => _checking = true);
    try {
      final verified = await _service.refreshEmailVerified();
      if (!mounted) return;
      setState(() => _verified = verified);
      _toast(verified
          ? 'Your email is verified.'
          : 'Your email is not verified yet.');
    } on AuthFailure catch (e) {
      _toast(e.message);
    }
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _changePassword() async {
    FocusScope.of(context).unfocus();
    final currentError =
        _current.text.isEmpty ? 'Enter your current password.' : null;
    final newError = Validators.password(_new.text);
    final confirmError =
        _confirm.text != _new.text ? 'Passwords do not match.' : null;
    setState(() {
      _currentError = currentError;
      _newError = newError;
      _confirmError = confirmError;
    });
    if (currentError != null || newError != null || confirmError != null)
      return;

    setState(() => _saving = true);
    try {
      await _service.changePassword(
          currentPassword: _current.text, newPassword: _new.text);
      _current.clear();
      _new.clear();
      _confirm.clear();
      _toast('Password updated.');
    } on AuthFailure catch (e) {
      setState(() => _currentError = e.message);
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _deleteAccount() async {
    final deleted = await DeleteAccountSheet.show(context);
    if (deleted == true && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = LocalAuthService.instance.currentUser?.email ?? '';
    final hasPassword = _service.hasPasswordProvider;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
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
                Text('Security', style: AppTextStyles.h5Bold),
                const Gap(16),

                // --- Verifikasi email ---
                Text('Email verification', style: AppTextStyles.bodyXLargeBold),
                const Gap(8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        email,
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.current.greyscale600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Gap(8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _verified
                            ? AppColors.current.primary100
                            : AppColors.current.transparentRed,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        _verified ? 'Verified' : 'Not verified',
                        style: AppTextStyles.bodySmallSemiBold.copyWith(
                          color: _verified
                              ? AppColors.current.primary500
                              : AppColors.current.error,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!_verified) ...[
                  const Gap(12),
                  Row(
                    children: [
                      Expanded(
                        child: CommonButton(
                          onPressed: _sendVerification,
                          title: 'Send email',
                          size: CommonButtonSize.small,
                          fullWidth: true,
                          loading: _sending,
                        ),
                      ),
                      const Gap(12),
                      Expanded(
                        child: CommonButton(
                          onPressed: _refreshStatus,
                          title: 'I have verified',
                          size: CommonButtonSize.small,
                          fullWidth: true,
                          visibleShadow: false,
                          backgroundColor: AppColors.current.primary100,
                          titleColor: AppColors.current.primary500,
                          loading: _checking,
                        ),
                      ),
                    ],
                  ),
                ],
                const Gap(16),
                Divider(color: AppColors.current.greyscale200),
                const Gap(16),

                // --- Ganti password ---
                Text('Change password', style: AppTextStyles.bodyXLargeBold),
                const Gap(12),
                if (hasPassword) ...[
                  CommonTextField(
                    controller: _current,
                    obscureText: true,
                    hintText: 'Current password',
                    prefixIconPath: Assets.icons.lock.path,
                    errorText: _currentError,
                    onChanged: (_) {
                      if (_currentError != null)
                        setState(() => _currentError = null);
                    },
                  ),
                  const Gap(12),
                  CommonTextField(
                    controller: _new,
                    obscureText: true,
                    hintText: 'New password',
                    prefixIconPath: Assets.icons.lock.path,
                    errorText: _newError,
                    onChanged: (_) {
                      if (_newError != null) setState(() => _newError = null);
                    },
                  ),
                  const Gap(12),
                  CommonTextField(
                    controller: _confirm,
                    obscureText: true,
                    hintText: 'Confirm new password',
                    prefixIconPath: Assets.icons.lock.path,
                    errorText: _confirmError,
                    onChanged: (_) {
                      if (_confirmError != null)
                        setState(() => _confirmError = null);
                    },
                  ),
                  const Gap(16),
                  CommonButton(
                    onPressed: _changePassword,
                    title: 'Update password',
                    fullWidth: true,
                    loading: _saving,
                  ),
                ] else
                  Text(
                    'You signed in with Google, so your password is managed by your Google account.',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.current.greyscale600),
                  ),
                const Gap(16),
                Divider(color: AppColors.current.greyscale200),
                const Gap(8),

                // --- Hapus akun ---
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _deleteAccount,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            color: AppColors.current.error),
                        const Gap(12),
                        Text(
                          'Delete account',
                          style: AppTextStyles.bodyLargeBold
                              .copyWith(color: AppColors.current.error),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
