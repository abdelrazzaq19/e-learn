import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/helper/validators.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_check_box.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/data/remote/firebase_auth_service.dart';
import 'package:flutter_bloc_template/navigation/router.gr.dart';
import 'package:flutter_bloc_template/resource/generated/assets.gen.dart';
import 'package:flutter_bloc_template/resource/generated/l10n.dart';
import 'package:flutter_bloc_template/ui/widgets/auth_prompt_widget.dart';
import 'package:flutter_bloc_template/ui/widgets/social_auth_provider/social_auth_provider_page.dart';
import 'package:flutter_bloc_template/ui/widgets/via_widget.dart';
import 'package:gap/gap.dart';

@RoutePage()
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  // The text fields own (and dispose) these controllers.
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  bool _agreed = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final nameError = Validators.name(_name.text);
    final emailError = Validators.email(_email.text);
    final passwordError = Validators.password(_password.text);
    setState(() {
      _nameError = nameError;
      _emailError = emailError;
      _passwordError = passwordError;
    });
    if (nameError != null || emailError != null || passwordError != null)
      return;

    setState(() => _loading = true);
    try {
      await FirebaseAuthService.instance.signUpWithEmail(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (!mounted) return;
      AutoRouter.of(context).replaceAll([const MainRoute()]);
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
    return CommonScaffold(
      appBar: CommonAppBar(),
      bottomNavigationBar: AuthPromptWidget(
        message: S.current.already_have_an_account,
        actionText: S.current.sign_in,
        onActionTap: () {
          AutoRouter.of(context).replace(const LoginRoute());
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
            Text(S.current.create_ur_account, style: AppTextStyles.h2Bold),
            const Gap(36),
            CommonTextField(
              controller: _name,
              hintText: 'Full name',
              keyboardType: TextInputType.name,
              prefixIconPath: Assets.icons.profileCurved.path,
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const Gap(16),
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
            CommonCheckbox(
              label: 'I agree to the Terms & Privacy Policy',
              value: _agreed,
              onChanged: (val) => setState(() => _agreed = val ?? false),
            ),
            const Gap(28),
            CommonButton(
              enable: _agreed,
              onPressed: _submit,
              title: S.current.sign_up,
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
