import 'dart:convert';
import 'dart:typed_data';

import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc_template/base/helper/validators.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_template/base/constants/ui/app_text_styles.dart';
import 'package:flutter_bloc_template/base/constants/ui/dimens.dart';
import 'package:flutter_bloc_template/base/extension/context_extension.dart';
import 'package:flutter_bloc_template/base/shared_view/common_app_bar.dart';
import 'package:flutter_bloc_template/base/shared_view/common_bottom_navigator_bar_background.dart';
import 'package:flutter_bloc_template/base/shared_view/common_button.dart';
import 'package:flutter_bloc_template/base/shared_view/common_scaffold.dart';
import 'package:flutter_bloc_template/base/shared_view/common_text_field.dart';
import 'package:flutter_bloc_template/base/shared_view/foundation_state.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:flutter_bloc_template/domain/entity/user/user_entity.dart';
import 'package:flutter_bloc_template/ui/profile/pages/edit_profile/bloc/edit_profile_state.dart';
import 'package:flutter_bloc_template/ui/profile/pages/edit_profile/components/edit_profile_gender_widget.dart';
import 'package:flutter_bloc_template/ui/profile/pages/edit_profile/components/photo_editor_page.dart';
import 'package:flutter_bloc_template/ui/widgets/user_avatar_widget.dart';
import 'package:gap/gap.dart';

import '../../../../base/constants/ui/app_colors.dart';
import '../../../../resource/generated/assets.gen.dart';
import '../../../../resource/generated/l10n.dart';
import 'bloc/edit_profile_bloc.dart';
import 'bloc/edit_profile_event.dart';

enum _PhotoAction { gallery, camera, edit, remove }

@RoutePage()
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState
    extends FoundationState<EditProfilePage, EditProfileBloc> {
  /// Foto lebih besar dari ini ditolak supaya aplikasi tidak berat.
  static const _maxPhotoBytes = 15 * 1024 * 1024;

  String? _name;
  String? _phone;
  String? _location;
  DateTime? _birthday;
  Gender? _gender;

  /// Foto baru yang belum disimpan. Null = tidak diubah, kosong = hapus foto,
  /// selain itu berupa data:image/png;base64,...
  String? _avatar;

  final TextEditingController _birthdayCtrl = TextEditingController();
  final TextEditingController _genderCtrl = TextEditingController();

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------------------------------------------------------------------------
  // Foto profil
  // ---------------------------------------------------------------------------

  Future<void> _changePhoto(String currentAvatar) async {
    context.hideKeyboard();
    final shown = _avatar ?? currentAvatar;
    final action = await showModalBottomSheet<_PhotoAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                const Gap(16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('Profile photo', style: AppTextStyles.h5Bold),
                ),
                const Gap(8),
                _photoOption(sheetContext, Icons.photo_library_outlined,
                    'Choose from gallery', _PhotoAction.gallery),
                if (!kIsWeb)
                  _photoOption(sheetContext, Icons.photo_camera_outlined,
                      'Take a photo', _PhotoAction.camera),
                // Foto unggahan sendiri bisa diedit lagi tanpa memilih ulang.
                if (shown.startsWith('data:image'))
                  _photoOption(sheetContext, Icons.tune_rounded,
                      'Edit current photo', _PhotoAction.edit),
                if (shown.isNotEmpty)
                  _photoOption(sheetContext, Icons.delete_outline_rounded,
                      'Remove photo', _PhotoAction.remove,
                      color: AppColors.current.error),
              ],
            ),
          ),
        ),
      ),
    );
    if (action == null || !mounted) return;

    switch (action) {
      case _PhotoAction.gallery:
        await _pickPhoto(ImageSource.gallery);
      case _PhotoAction.camera:
        await _pickPhoto(ImageSource.camera);
      case _PhotoAction.edit:
        await _editPhoto(base64Decode(shown.substring(shown.indexOf(',') + 1)));
      case _PhotoAction.remove:
        setState(() => _avatar = '');
    }
  }

  Widget _photoOption(BuildContext sheetContext, IconData icon, String label,
      _PhotoAction action,
      {Color? color}) {
    return ListTile(
      onTap: () => Navigator.of(sheetContext).pop(action),
      leading: Icon(icon, color: color ?? AppColors.current.primary500),
      title: Text(label,
          style: AppTextStyles.bodyLargeBold.copyWith(color: color)),
    );
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxPhotoBytes) {
        if (mounted)
          _showMessage(
              'That photo is too large. Please choose one under 15 MB.');
        return;
      }
      await _editPhoto(bytes);
    } catch (_) {
      if (mounted) {
        _showMessage(
            'Could not open the photo. Check that the app is allowed to use your photos or camera.');
      }
    }
  }

  Future<void> _editPhoto(List<int> bytes) async {
    if (!mounted) return;
    final data = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
    final edited = await PhotoEditorPage.open(context, data);
    if (edited == null || !mounted) return;
    setState(() => _avatar = 'data:image/png;base64,${base64Encode(edited)}');
  }

  // ---------------------------------------------------------------------------
  // Tanggal lahir, gender, simpan
  // ---------------------------------------------------------------------------

  Future<void> _pickBirthday() async {
    context.hideKeyboard();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday ?? DateTime(now.year - 20, now.month, now.day),
      firstDate: DateTime(1940),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthday = picked;
      _birthdayCtrl.text = DateFormat('d MMM yyyy').format(picked);
    });
  }

  Future<void> _pickGender() async {
    context.hideKeyboard();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        decoration: BoxDecoration(
          color: AppColors.current.otherWhite,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                const Gap(16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('Gender', style: AppTextStyles.h5Bold),
                ),
                const Gap(8),
                EditProfileGenderWidget(
                  selected: _gender,
                  onSelected: (g) {
                    setState(() {
                      _gender = g;
                      _genderCtrl.text = g.fromTitle();
                    });
                    Navigator.of(sheetContext).pop();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final user = bloc.state.user;
    final name = _name ?? user.fullName;
    final problem = Validators.name(name);
    if (problem != null) {
      _showMessage(problem);
      return;
    }
    try {
      await LocalAuthService.instance.updateProfile(
        name: name,
        // Email dipakai untuk login dan tidak bisa diubah dari sini.
        email: LocalAuthService.instance.currentUser?.email ?? user.email,
        phone: _phone ?? user.phoneNumber,
        location: _location ?? user.location,
        birthday: _birthday,
        gender: _gender?.name,
        avatar: _avatar,
      );
      try {
        await FirebaseAuth.instance.currentUser?.updateDisplayName(name.trim());
      } catch (_) {
        // Nama di perangkat sudah tersimpan; sinkron ke Firebase bisa dicoba lagi nanti.
      }
      if (!mounted) return;
      _showMessage('Profile updated.');
      AutoRouter.of(context).maybePop();
    } on AuthFailure catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
    }
  }

  @override
  void initState() {
    super.initState();
    final saved = LocalAuthService.instance.savedBirthday;
    if (saved != null) {
      _birthday = saved;
      _birthdayCtrl.text = DateFormat('d MMM yyyy').format(saved);
    }
    final savedGender = LocalAuthService.instance.savedGender;
    for (final g in Gender.values) {
      if (g.name == savedGender) {
        _gender = g;
        _genderCtrl.text = g.fromTitle();
      }
    }
    bloc.add(EditProfileDataRequestEvent());
  }

  @override
  void dispose() {
    _birthdayCtrl.dispose();
    _genderCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Tampilan
  // ---------------------------------------------------------------------------

  Widget _photoHeader(UserEntity user) {
    final avatar = _avatar ?? user.avatar;
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: () => _changePhoto(user.avatar),
            child: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.current.gradientBlue,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.current.otherWhite,
                    ),
                    child: UserAvatarWidget(
                      avatarUrl: avatar,
                      name: _name ?? user.fullName,
                      size: 104,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.current.primary500,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppColors.current.otherWhite, width: 3),
                    ),
                    child: Icon(Icons.photo_camera_rounded,
                        size: 18, color: AppColors.current.onPrimary),
                  ),
                ),
              ],
            ),
          ),
          const Gap(10),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _changePhoto(user.avatar),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: Text(
                avatar.isEmpty ? 'Add photo' : 'Change photo',
                style: AppTextStyles.bodyLargeBold
                    .copyWith(color: AppColors.current.primary500),
              ),
            ),
          ),
          if (_avatar != null)
            Text(
              _avatar!.isEmpty
                  ? 'The photo will be removed when you tap Update.'
                  : 'New photo, tap Update to save it.',
              style: AppTextStyles.bodySmallSemiBold
                  .copyWith(color: AppColors.current.greyscale500),
            ),
        ],
      ),
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(text: S.current.edit_profile, centerTitle: false),
      bottomNavigationBar: _buildBottomNavigationBar(),
      body: BlocSelector<EditProfileBloc, EditProfileState, UserEntity>(
        selector: (state) => state.user,
        builder: (_, user) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(Dimens.paddingHorizontalLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _photoHeader(user),
                const Gap(Dimens.paddingVerticalLarge),
                BlocBuilder<EditProfileBloc, EditProfileState>(
                  buildWhen: (prev, curr) => (prev.nameInput != curr.nameInput),
                  builder: (_, state) {
                    return CommonTextField(
                      key: ValueKey('nameInput-${user.fullName}'),
                      initialValue: user.fullName,
                      hintText: 'Name',
                      errorText: state.nameInput.displayError?.fromTitle(),
                      onChanged: (val) {
                        _name = val;
                        bloc.add(ProfileNameChangedEvent(val));
                      },
                    );
                  },
                ),
                const Gap(Dimens.paddingVerticalLarge),
                CommonTextField(
                  controller: _birthdayCtrl,
                  onTap: _pickBirthday,
                  ignoring: true,
                  hintText: 'Birthday',
                  suffixIcon: Assets.icons.calendarCurved.svg(
                      colorFilter: ColorFilter.mode(
                        AppColors.current.greyscale900,
                        BlendMode.srcIn,
                      ),
                      fit: BoxFit.scaleDown),
                ),
                const Gap(Dimens.paddingVerticalLarge),
                CommonTextField(
                  key: ValueKey('emailInput-${user.email}'),
                  initialValue: user.email,
                  hintText: 'Email',
                  ignoring: true,
                  readOnly: true,
                  keyboardType: TextInputType.emailAddress,
                  suffixIcon: Icon(Icons.lock_outline_rounded,
                      size: 20, color: AppColors.current.greyscale500),
                ),
                const Gap(6),
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    'Your email is used to sign in, so it cannot be changed here.',
                    style: AppTextStyles.bodySmallSemiBold
                        .copyWith(color: AppColors.current.greyscale500),
                  ),
                ),
                const Gap(Dimens.paddingVerticalLarge),
                CommonTextField(
                  key: ValueKey('location-${user.location}'),
                  initialValue: user.location,
                  hintText: 'Location',
                  onChanged: (val) => _location = val,
                  suffixIcon: Icon(Icons.location_on_outlined,
                      size: 20, color: AppColors.current.greyscale900),
                ),
                const Gap(Dimens.paddingVerticalLarge),
                CommonTextField(
                  key: ValueKey('phone-${user.phoneNumber}'),
                  initialValue: user.phoneNumber,
                  hintText: 'Phone',
                  keyboardType: TextInputType.phone,
                  onChanged: (val) {
                    _phone = val;
                    bloc.add(ProfilePhoneNumberChangedEvent(val));
                  },
                ),
                const Gap(Dimens.paddingVerticalLarge),
                CommonTextField(
                  controller: _genderCtrl,
                  onTap: _pickGender,
                  ignoring: true,
                  hintText: 'Gender',
                  suffixIcon: Assets.icons.arrowDownBold2.svg(
                      colorFilter: ColorFilter.mode(
                        AppColors.current.greyscale900,
                        BlendMode.srcIn,
                      ),
                      fit: BoxFit.scaleDown),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  _buildBottomNavigationBar() {
    return CommonBottomNavigatorBarBackground(
      visibleBorder: false,
      child: CommonButton(onPressed: _save, title: 'Update'),
    );
  }
}
