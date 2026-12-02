import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_colors.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:gap/gap.dart';

/// Kebijakan privasi yang menjelaskan data apa saja yang dipakai aplikasi ini.
///
/// Teks ini ditulis sesuai cara kerja aplikasi saat ini. Tinjau dan sesuaikan
/// sebelum aplikasi dipublikasikan, terutama bagian kontak dan hukum.
abstract final class PrivacyPolicySheet {
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PrivacyPolicyContent(),
    );
  }
}

class _Section {
  const _Section(this.title, this.body);

  final String title;
  final String body;
}

const _sections = <_Section>[
  _Section(
    'Information we collect',
    'When you create an account we collect your name and email address. If you sign in with Google, we also receive '
        'your Google profile name and photo. If you add them, your phone number and location are saved to your profile.',
  ),
  _Section(
    'Learning activity',
    'The courses you enroll in, the lessons you finish, and your learning streak are saved on your device so you can '
        'continue where you left off.',
  ),
  _Section(
    'Messages and payment methods',
    'Messages in your Inbox are stored on your device. For cards we only keep the brand and the last 4 digits. '
        'We never store your full card number or security code.',
  ),
  _Section(
    'How we use your information',
    'We use your information to sign you in, show your profile, track your progress, and answer your support requests. '
        'We do not sell your personal information.',
  ),
  _Section(
    'Services we rely on',
    'Sign-in is handled by Firebase Authentication from Google. Your name, email address, and sign-in method are '
        'processed by Google under its own privacy policy.',
  ),
  _Section(
    'Your choices',
    'You can edit your profile at any time from Profile > Edit Profile. You can change your password or delete your account '
        'from Profile > Security. Deleting your account removes your sign-in and the learning data saved on this device.',
  ),
  _Section(
    'Contact us',
    'Questions about your privacy? Reach us through Profile > Help Center > Contact us.',
  ),
];

class _PrivacyPolicyContent extends StatelessWidget {
  const _PrivacyPolicyContent();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: BoxDecoration(
        color: AppColors.current.otherWhite,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 8, 0),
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
                      Expanded(
                          child: Text('Privacy Policy',
                              style: AppTextStyles.h5Bold)),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded,
                            color: AppColors.current.greyscale900),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.current.greyscale200),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final s in _sections) ...[
                      Text(s.title, style: AppTextStyles.bodyXLargeBold),
                      const Gap(6),
                      Text(
                        s.body,
                        style: AppTextStyles.bodyLargeRegular.copyWith(
                            color: AppColors.current.greyscale700, height: 1.5),
                      ),
                      const Gap(20),
                    ],
                    Text(
                      'Last updated: 1 December 2026',
                      style: AppTextStyles.bodySmallSemiBold
                          .copyWith(color: AppColors.current.greyscale500),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
