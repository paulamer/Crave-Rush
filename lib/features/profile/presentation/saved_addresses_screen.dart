import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../checkout/presentation/address_form_sheet.dart';
import 'profile_provider.dart';

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myAddresses),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_rounded),
            onPressed: () => _showAddressForm(context, null),
          ),
        ],
      ),
      body: Consumer2<AuthProvider, ProfileProvider>(
        builder: (context, auth, profile, _) {
          final addresses = profile.userProfile?.savedAddresses ?? [];
          if (addresses.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.location_off_rounded,
              title: 'No saved addresses',
              subtitle: 'Add a delivery address to get started.',
              actionLabel: AppStrings.addNewAddress,
              onAction: () => _showAddressForm(context, null),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: addresses.length,
            itemBuilder: (context, index) => _AddressTile(
              address: addresses[index],
              onEdit: () => _showAddressForm(context, addresses[index]),
              onDelete: () => _deleteAddress(
                  context, auth.user!.uid, addresses[index].id, profile),
            ),
          );
        },
      ),
    );
  }

  void _showAddressForm(BuildContext context, AddressModel? existing) {
    final auth = context.read<AuthProvider>();
    final profile = context.read<ProfileProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddressFormSheet(
        existing: existing,
        onSaved: (address) async {
          final uid = auth.user?.uid;
          if (uid == null) return;
          bool success;
          if (existing == null) {
            success = await profile.addAddress(uid, address);
          } else {
            success = await profile.updateAddress(uid, address);
          }
          if (context.mounted) {
            if (success) {
              context.showSnackBar(existing == null
                  ? 'Address added successfully!'
                  : 'Address updated!');
            } else {
              context.showErrorSnackBar(AppStrings.errorGeneric);
            }
          }
        },
      ),
    );
  }

  void _deleteAddress(BuildContext context, String uid, String addressId,
      ProfileProvider profile) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await profile.deleteAddress(uid, addressId);
              if (context.mounted) {
                context.showSnackBar('Address deleted.');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(80, 40),
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
}

class _AddressTile extends StatelessWidget {
  final AddressModel address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AddressTile({
    required this.address,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              address.label.toLowerCase() == 'home'
                  ? Icons.home_outlined
                  : address.label.toLowerCase() == 'work'
                      ? Icons.work_outline_rounded
                      : Icons.location_on_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(address.label, style: AppTextStyles.titleMedium),
                const SizedBox(height: 2),
                Text(
                  address.displayAddress,
                  style: AppTextStyles.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded,
                color: AppColors.textSecondary),
            color: AppColors.surface,
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 10),
                    Text(AppStrings.edit),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded,
                        size: 18, color: AppColors.error),
                    SizedBox(width: 10),
                    Text(AppStrings.delete,
                        style: TextStyle(color: AppColors.error)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

