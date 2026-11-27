import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/helper/validators.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_check_box.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/base/shared_view/foundation_state.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/resource/generated/l10n.dart';
import 'package:flutter_bloc_template/ui/login/components/forgot_password_sheet.dart';
import 'package:flutter_bloc_template/ui/widgets/auth_prompt_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/social_auth_provider/social_auth_provider_page.dart';
import 'package:flutter_bloc_template/ui/widgets/via_widget.dart';
import 'package:gap/gap.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'bloc/login_bloc.dart';

@RoutePage()
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends FoundationState<LoginPage, LoginBloc> {
  // The text fields own (and dispose) these controllers.
  late final TextEditingController _email =
      TextEditingController(text: LocalAuthService.instance.rememberedEmail);
  final TextEditingController _password = TextEditingController();

  late bool _remember = LocalAuthService.instance.rememberedEmail.isNotEmpty;
  String? _emailError;
  String? _passwordError;
  bool _loading = false;

  String _authMessage(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Email atau password salah.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Login gagal. Coba lagi.';
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final emailError = Validators.email(_email.text);
    final passwordError =
        _password.text.isEmpty ? 'Enter your password.' : null;
    setState(() {
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (emailError != null || passwordError != null) return;

    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) return;
      AutoRouter.of(context).replaceAll([const MainRoute()]);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _passwordError = _authMessage(e.code);
        _loading = false;
      });
    }
  }

  @override
  Widget buildPage(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(),
      bottomNavigationBar: AuthPromptWidget(
        message: S.current.dont_have_an_account,
        actionText: S.current.sign_up,
        onActionTap: () {
          AutoRouter.of(context).replace(const SignUpRoute());
        },
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(
            horizontal: Dimens.paddingHorizontalLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(24),
            Text(S.current.login_to_ur_account, style: AppTextStyles.h2Bold),
            const Gap(36),
            CommonTextField(
              controller: _email,
              hintText: S.current.email,
              keyboardType: TextInputType.emailAddress,
              prefixIconPath: Assets.icons.message.path,
              errorText: _emailError,
              onChanged: (_) {
                if (_emailError != null) setState(() => _emailError = null);
              },
            ),
            const Gap(16),
            CommonTextField(
              controller: _password,
              obscureText: true,
              hintText: S.current.password,
              prefixIconPath: Assets.icons.lock.path,
              errorText: _passwordError,
              onChanged: (_) {
                if (_passwordError != null)
                  setState(() => _passwordError = null);
              },
            ),
            const Gap(16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CommonCheckbox(
                  label: S.current.remember_me,
                  value: _remember,
                  onChanged: (val) => setState(() => _remember = val ?? false),
                ),
                const Gap(12),
                Flexible(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => ForgotPasswordSheet.show(context,
                        initialEmail: _email.text),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        S.current.forgot_the_password,
                        style: AppTextStyles.bodyMediumBold
                            .copyWith(color: AppColors.current.primary500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Gap(28),
            CommonButton(
              onPressed: _submit,
              title: S.current.sign_in,
              fullWidth: true,
              loading: _loading,
            ),
            const Gap(32),
            ViaWidget(title: S.current.or_continue_with.toLowerCase()),
            const Gap(Dimens.paddingVerticalLarge),
            const SocialAuthProviderPage(hideLabel: true),
            const Gap(Dimens.paddingVerticalLarge),
          ],
        ),
      ),
    );
  }
}
