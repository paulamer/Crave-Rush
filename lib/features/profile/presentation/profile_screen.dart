import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../auth/presentation/auth_provider.dart';
import 'profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid;
      if (uid != null) context.read<ProfileProvider>().loadProfile(uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myProfile),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.editProfile),
          ),
        ],
      ),
      body: Consumer2<AuthProvider, ProfileProvider>(
        builder: (context, auth, profile, _) {
          final user = profile.userProfile ?? auth.user;
          if (user == null) {
            return const EmptyStateWidget(
              icon: Icons.person_outline_rounded,
              title: 'No profile found',
              subtitle: 'Please sign in again.',
            );
          }
          return ListView(
            children: [
              _buildHeader(user.photoUrl, user.name, user.email, user.phone),
              const SizedBox(height: 8),
              _buildMenuSection(context, auth),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(
      String? photoUrl, String name, String email, String phone) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.surfaceVariant,
                child: photoUrl != null && photoUrl.isNotEmpty
                    ? ClipOval(
                        child: CachedImageWidget(
                          imageUrl: photoUrl,
                          width: 96,
                          height: 96,
                        ),
                      )
                    : Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: AppTextStyles.displayMedium
                            .copyWith(color: AppColors.primary),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(name, style: AppTextStyles.headlineMedium),
          const SizedBox(height: 4),
          Text(email, style: AppTextStyles.bodyMedium),
          if (phone.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(phone, style: AppTextStyles.bodySmall),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context, AuthProvider auth) {
    return Column(
      children: [
        _buildMenuItem(
          icon: Icons.receipt_long_outlined,
          label: AppStrings.myOrders,
          onTap: () => context.push(AppRoutes.orderHistory),
        ),
        _buildMenuItem(
          icon: Icons.location_on_outlined,
          label: AppStrings.myAddresses,
          onTap: () => context.push(AppRoutes.savedAddresses),
        ),
        _buildMenuItem(
          icon: Icons.person_outline_rounded,
          label: AppStrings.editProfile,
          onTap: () => context.push(AppRoutes.editProfile),
        ),
        const Divider(indent: 20, endIndent: 20),
        _buildMenuItem(
          icon: Icons.logout_rounded,
          label: AppStrings.signOut,
          color: AppColors.error,
          onTap: () => _confirmSignOut(context, auth),
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final effectiveColor = color ?? AppColors.textPrimary;
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: effectiveColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: effectiveColor, size: 20),
      ),
      title: Text(label,
          style: AppTextStyles.titleMedium.copyWith(color: effectiveColor)),
      trailing: color == null
          ? const Icon(Icons.chevron_right_rounded,
              color: AppColors.textDisabled, size: 20)
          : null,
      onTap: onTap,
    );
  }

  void _confirmSignOut(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.signOutConfirmTitle),
        content: const Text(AppStrings.signOutConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await auth.signOut();
              if (!context.mounted) return;
              context.go(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40),
            ),
            child: const Text(AppStrings.signOut),
          ),
        ],
      ),
    );
  }
}

