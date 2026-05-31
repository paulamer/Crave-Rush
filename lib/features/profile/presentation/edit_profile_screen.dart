import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/custom_button.dart';
import '../../auth/presentation/auth_provider.dart';
import 'profile_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    final user = context.read<ProfileProvider>().userProfile ??
        context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 80,
    );
    if (picked != null) {
      setState(() => _avatarPath = picked.path);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final profile = context.read<ProfileProvider>();
    final uid = auth.user?.uid;
    if (uid == null) return;

    String? photoUrl;
    if (_avatarPath != null) {
      await profile.uploadAvatar(uid, _avatarPath!);
      photoUrl = profile.userProfile?.photoUrl;
    }

    final success = await profile.updateProfile(
      uid: uid,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      photoUrl: photoUrl,
    );

    if (!mounted) return;
    if (success) {
      context.showSnackBar('Profile updated successfully!');
      context.pop();
    } else {
      context.showErrorSnackBar(profile.errorMessage ?? AppStrings.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.editProfile),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.surfaceVariant,
                      backgroundImage: _avatarPath != null
                          ? null
                          : (profile.userProfile?.photoUrl != null
                              ? NetworkImage(profile.userProfile!.photoUrl!)
                              : null),
                      child: _avatarPath == null &&
                              profile.userProfile?.photoUrl == null
                          ? const Icon(Icons.person_rounded,
                              size: 50, color: AppColors.textDisabled)
                          : null,
                    ),
                    Container(
                      width: 30,
                      height: 30,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt_rounded,
                          color: AppColors.textOnPrimary, size: 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(AppStrings.changePhoto,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.primary)),
              const SizedBox(height: 28),
              TextFormField(
                controller: _nameController,
                validator: Validators.name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: AppStrings.fullName,
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                validator: Validators.phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: AppStrings.phone,
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(
                label: AppStrings.saveChanges,
                onPressed: _saveChanges,
                isLoading: profile.status == ProfileStatus.loading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

