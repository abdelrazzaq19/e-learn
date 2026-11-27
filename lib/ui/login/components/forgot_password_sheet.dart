import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/helper/validators.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:gap/gap.dart';

/// Bottom sheet to reset the password of an account stored on this device.
class ForgotPasswordSheet extends StatefulWidget {
  const ForgotPasswordSheet({super.key, this.initialEmail = ''});

  final String initialEmail;

  static Future<void> show(BuildContext context, {String initialEmail = ''}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ForgotPasswordSheet(initialEmail: initialEmail),
    );
  }

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet> {
  late final TextEditingController _email = TextEditingController(text: widget.initialEmail);
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final emailError = Validators.email(_email.text);
    final passwordError = Validators.password(_password.text);
    final confirmError = _confirm.text != _password.text ? 'Passwords do not match.' : null;
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
      _confirmError = confirmError;
    });
    if (emailError != null || passwordError != null || confirmError != null) return;

    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await LocalAuthService.instance.resetPassword(email: _email.text, newPassword: _password.text);
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Password updated. You can sign in now.')));
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _emailError = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                Text('Reset password', style: AppTextStyles.h5Bold),
                const Gap(4),
                Text(
                  'Accounts are stored on this device, so you can choose a new password right here.',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.current.greyscale600),
                ),
                const Gap(20),
                CommonTextField(
                  controller: _email,
                  hintText: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  prefixIconPath: Assets.icons.message.path,
                  errorText: _emailError,
                  onChanged: (_) {
                    if (_emailError != null) setState(() => _emailError = null);
                  },
                ),
                const Gap(14),
                CommonTextField(
                  controller: _password,
                  hintText: 'New password',
                  obscureText: true,
                  prefixIconPath: Assets.icons.lock.path,
                  errorText: _passwordError,
                  onChanged: (_) {
                    if (_passwordError != null) setState(() => _passwordError = null);
                  },
                ),
                const Gap(14),
                CommonTextField(
                  controller: _confirm,
                  hintText: 'Confirm new password',
                  obscureText: true,
                  prefixIconPath: Assets.icons.lock.path,
                  errorText: _confirmError,
                  onChanged: (_) {
                    if (_confirmError != null) setState(() => _confirmError = null);
                  },
                ),
                const Gap(24),
                CommonButton(
                  onPressed: _submit,
                  title: 'Reset password',
                  fullWidth: true,
                  loading: _loading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
