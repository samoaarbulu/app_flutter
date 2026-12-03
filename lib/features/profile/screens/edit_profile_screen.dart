import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/country_codes.dart';
import '../../../core/services/creds_api_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_surface_field.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../auth/services/auth_service.dart';
import '../../onboarding/widgets/country_picker_bottom_sheet.dart';

/// Pantalla Editar perfil (`07 Mi perfil/09 Editar Perfil/01.png`)
/// + modal Foto de perfil (`02.png`), conectada a `/v1/users/profile/setup`,
/// `/v1/users/check-username` y `/v1/media/presign`.
class EditProfileScreen extends StatefulWidget {
  final String initialName;
  final String initialUsername;
  final String initials;
  final String? photoUrl;

  const EditProfileScreen({
    super.key,
    required this.initialName,
    required this.initialUsername,
    required this.initials,
    this.photoUrl,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _instagramController;
  late final TextEditingController _tiktokController;
  late final TextEditingController _phoneController;

  bool _isSaving = false;
  bool _clearedAvatar = false;
  bool _pickedNewPhoto = false;

  CountryCode _selectedCountry = const CountryCode(
    name: 'United States',
    flag: '🇺🇸',
    dialCode: '+1',
    code: 'US',
  );

  @override
  void initState() {
    super.initState();
    final apiUser = CredsApiService.instance.currentUser;
    final cleanHandle = (apiUser?.username?.isNotEmpty == true
            ? apiUser!.username!
            : widget.initialUsername)
        .replaceFirst(RegExp(r'^@+'), '');
    final initialPhone = apiUser?.phoneNumber ?? '305 555 0192';

    _nameController = TextEditingController(text: widget.initialName);
    _usernameController = TextEditingController(text: '@$cleanHandle');
    _instagramController = TextEditingController(
      text: apiUser?.instagramHandle?.isNotEmpty == true
          ? apiUser!.instagramHandle!
          : 'instagram.com/$cleanHandle',
    );
    _tiktokController = TextEditingController(
      text: apiUser?.tiktokHandle?.isNotEmpty == true
          ? apiUser!.tiktokHandle!
          : 'tiktok.com/@$cleanHandle',
    );
    _phoneController = TextEditingController(
      text: initialPhone.replaceFirst(RegExp(r'^\+\d+\s*'), ''),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _instagramController.dispose();
    _tiktokController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _openProfilePhotoSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 2.5.rem,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 0.5.rem),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
              ),
              Text(
                'Profile photo',
                style: GoogleFonts.poppins(
                  fontSize: 1.25.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 0.25.rem),
              Text(
                'Choose how you appear on Creds.',
                style: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 1.25.rem),
              AppButton(
                text: 'Take a photo',
                variant: AppButtonVariant.outline,
                onPressed: () async {
                  Navigator.of(sheetCtx).pop();
                  final picked =
                      await MediaService.instance.pickImageFromCamera();
                  if (picked != null && mounted) {
                    AuthService.instance.setCustomPhoto(picked);
                    setState(() {
                      _pickedNewPhoto = true;
                      _clearedAvatar = false;
                    });
                  }
                },
              ),
              SizedBox(height: 0.625.rem),
              AppButton(
                text: 'Choose from gallery',
                variant: AppButtonVariant.outline,
                onPressed: () async {
                  Navigator.of(sheetCtx).pop();
                  final picked =
                      await MediaService.instance.pickImageFromGallery();
                  if (picked != null && mounted) {
                    AuthService.instance.setCustomPhoto(picked);
                    setState(() {
                      _pickedNewPhoto = true;
                      _clearedAvatar = false;
                    });
                  }
                },
              ),
              SizedBox(height: 0.625.rem),
              AppButton(
                text: 'Remove current photo',
                variant: AppButtonVariant.outline,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  AuthService.instance.setCustomPhoto(null);
                  setState(() {
                    _pickedNewPhoto = false;
                    _clearedAvatar = true;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSaveChanges() async {
    if (_isSaving) return;
    final fullName = _nameController.text.trim();
    final rawUsername =
        _usernameController.text.trim().replaceFirst(RegExp(r'^@+'), '');
    final phoneDigits = _phoneController.text.trim();

    if (CredsApiService.instance.hasSession) {
      setState(() => _isSaving = true);
      try {
        final currentHandle =
            (CredsApiService.instance.currentUser?.username ?? '')
                .replaceFirst(RegExp(r'^@+'), '');

        if (rawUsername.isNotEmpty &&
            rawUsername.toLowerCase() != currentHandle.toLowerCase()) {
          final check = await CredsApiService.instance
              .checkUsernameAvailability(rawUsername);
          if (!check.available) {
            if (!mounted) return;
            setState(() => _isSaving = false);
            AppFeedback.showError(
              context,
              '@$rawUsername is already taken.',
            );
            return;
          }
        }

        String? uploadedAvatarUrl;
        final customPhoto = AuthService.instance.customPhoto;
        if (_pickedNewPhoto && customPhoto != null) {
          uploadedAvatarUrl =
              await CredsApiService.instance.uploadAvatarImage(customPhoto);
        }

        final nameParts = fullName.split(RegExp(r'\s+'));
        final firstName = nameParts.isNotEmpty ? nameParts.first : fullName;
        final lastName =
            nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
        final fullPhone = phoneDigits.isNotEmpty
            ? '${_selectedCountry.dialCode} $phoneDigits'
            : null;

        await CredsApiService.instance.setupProfile(
          username: rawUsername.isNotEmpty ? rawUsername : null,
          firstName: firstName,
          lastName: lastName,
          phoneNumber: fullPhone,
          avatarUrl: uploadedAvatarUrl,
          clearAvatar: _clearedAvatar,
          instagramHandle: _instagramController.text.trim(),
          tiktokHandle: _tiktokController.text.trim(),
        );
      } on CredsApiException catch (e) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        if (!e.isNetworkOrOfflineError) {
          AppFeedback.showError(context, e.message);
          return;
        }
      }
      if (!mounted) return;
      setState(() => _isSaving = false);
    }

    AppFeedback.showSuccess(context, 'Profile updated');
    Navigator.of(context).pop(fullName);
  }

  @override
  Widget build(BuildContext context) {
    final customPhoto = AuthService.instance.customPhoto;
    final effectivePhotoUrl = _clearedAvatar ? null : widget.photoUrl;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Edit profile',
        useChevron: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding:
                    EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _openProfilePhotoSheet,
                      child: Stack(
                        children: [
                          UserAvatar(
                            size: 5.5.rem, // 88 px
                            initials: widget.initials,
                            customPhoto: customPhoto,
                            photoUrl: effectivePhotoUrl,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 1.875.rem,
                              height: 1.875.rem,
                              decoration: BoxDecoration(
                                color: AppColors.primaryAction,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.background,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                size: 14,
                                color: AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 1.5.rem),
                  AppSurfaceField(label: 'Name', controller: _nameController),
                  SizedBox(height: 1.0.rem),
                  AppSurfaceField(
                    label: 'Username',
                    controller: _usernameController,
                  ),
                  SizedBox(height: 1.0.rem),
                  AppSurfaceField(
                    label: 'Instagram',
                    controller: _instagramController,
                  ),
                  SizedBox(height: 1.0.rem),
                  AppSurfaceField(
                    label: 'TikTok',
                    controller: _tiktokController,
                  ),
                  SizedBox(height: 1.0.rem),
                  Text(
                    'Mobile number',
                    style: GoogleFonts.poppins(
                      fontSize: 0.8125.rem,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.375.rem),
                  Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          final picked = await CountryPickerBottomSheet.show(
                            context,
                            selectedCountry: _selectedCountry,
                          );
                          if (picked != null && mounted) {
                            setState(() => _selectedCountry = picked);
                          }
                        },
                        borderRadius: BorderRadius.circular(14.0),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 0.875.rem,
                            vertical: 0.875.rem,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.inputSurface,
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                          child: Row(
                            children: [
                              Text(
                                _selectedCountry.flag,
                                style: const TextStyle(fontSize: 16),
                              ),
                              SizedBox(width: 0.375.rem),
                              Text(
                                _selectedCountry.dialCode,
                                style: GoogleFonts.poppins(
                                  fontSize: 0.875.rem,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(width: 0.25.rem),
                              const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 0.625.rem),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                          ],
                          style: GoogleFonts.poppins(
                            fontSize: 0.875.rem,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.inputSurface,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 1.0.rem,
                              vertical: 0.875.rem,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.0),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.375.rem),
                  Text(
                    'Your number will not appear on your profile.',
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
              child: AppButton(
                text: 'Save changes',
                isLoading: _isSaving,
                onPressed: _handleSaveChanges,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
