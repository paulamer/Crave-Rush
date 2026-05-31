import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_button.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../profile/presentation/profile_provider.dart';
import 'checkout_provider.dart';
import 'address_form_sheet.dart';

class CheckoutScreen extends StatefulWidget {
  final double deliveryFee;

  const CheckoutScreen({super.key, required this.deliveryFee});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid;
      if (uid != null) {
        context.read<ProfileProvider>().loadProfile(uid);
      }
    });
  }

  Future<void> _placeOrder() async {
    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final checkout = context.read<CheckoutProvider>();

    if (auth.user == null) return;

    final success = await checkout.placeOrder(
      userId: auth.user!.uid,
      cartProvider: cart,
      deliveryFee: widget.deliveryFee,
    );

    if (!mounted) return;
    if (success && checkout.placedOrderId != null) {
      context.go(
        AppRoutes.orderConfirmation,
        extra: {'orderId': checkout.placedOrderId!},
      );
    } else {
      context.showErrorSnackBar(checkout.errorMessage ?? AppStrings.errorGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final checkout = context.watch<CheckoutProvider>();
    final profile = context.watch<ProfileProvider>();
    final total = cart.subtotal + widget.deliveryFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.checkout),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(Icons.location_on_outlined, AppStrings.deliveryAddress),
          const SizedBox(height: 12),
          _buildAddressSection(context, profile, checkout),
          const SizedBox(height: 24),
          _buildSectionHeader(Icons.payment_outlined, AppStrings.paymentMethod),
          const SizedBox(height: 12),
          _buildPaymentSection(context, checkout),
          const SizedBox(height: 24),
          _buildSectionHeader(Icons.receipt_long_outlined, AppStrings.orderSummary),
          const SizedBox(height: 12),
          _buildOrderSummary(cart, total),
          const SizedBox(height: 32),
          CustomButton(
            label: AppStrings.placeOrder,
            onPressed: _placeOrder,
            isLoading: checkout.status == CheckoutStatus.loading,
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(title, style: AppTextStyles.headlineSmall),
      ],
    );
  }

  Widget _buildAddressSection(
      BuildContext context, ProfileProvider profile, CheckoutProvider checkout) {
    final addresses = profile.userProfile?.savedAddresses ?? [];

    return Column(
      children: [
        ...addresses.map((address) {
          final isSelected = checkout.selectedAddress?.id == address.id;
          return _buildAddressTile(context, address, isSelected, checkout);
        }),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _showAddressForm(context),
          icon: const Icon(Icons.add_location_alt_outlined, size: 18),
          label: const Text(AppStrings.addNewAddress),
          style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
        ),
      ],
    );
  }

  Widget _buildAddressTile(BuildContext context, AddressModel address,
      bool isSelected, CheckoutProvider checkout) {
    return GestureDetector(
      onTap: () => checkout.selectAddress(address),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 1.5)
              : Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(
              address.label.toLowerCase() == 'home'
                  ? Icons.home_outlined
                  : address.label.toLowerCase() == 'work'
                      ? Icons.work_outline_rounded
                      : Icons.location_on_outlined,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(address.label, style: AppTextStyles.titleMedium),
                  Text(address.displayAddress,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSection(BuildContext context, CheckoutProvider checkout) {
    return Column(
      children: [
        _buildPaymentTile(
          context,
          label: AppStrings.cashOnDelivery,
          icon: Icons.money_rounded,
          value: 'cash',
          checkout: checkout,
        ),
        const SizedBox(height: 8),
        _buildPaymentTile(
          context,
          label: AppStrings.creditCard,
          icon: Icons.credit_card_rounded,
          value: 'card',
          checkout: checkout,
        ),
      ],
    );
  }

  Widget _buildPaymentTile(BuildContext context,
      {required String label,
      required IconData icon,
      required String value,
      required CheckoutProvider checkout}) {
    final isSelected = checkout.paymentMethod == value;
    return GestureDetector(
      onTap: () => checkout.selectPaymentMethod(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 1.5)
              : Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: isSelected ? AppColors.primary : AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
                child: Text(label, style: AppTextStyles.titleMedium)),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cart, double total) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          ...cart.items.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Text('${item.quantity}x',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.primary)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(item.name,
                            style: AppTextStyles.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis)),
                    Text(AppFormatters.currency(item.totalPrice),
                        style: AppTextStyles.bodyMedium),
                  ],
                ),
              )),
          const Divider(),
          const SizedBox(height: 8),
          _priceRow(AppStrings.subtotal, cart.subtotal),
          const SizedBox(height: 6),
          _priceRow(AppStrings.deliveryFee, widget.deliveryFee),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.total, style: AppTextStyles.headlineSmall),
              Text(AppFormatters.currency(total), style: AppTextStyles.priceLarge),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String label, double value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodyMedium),
        Text(AppFormatters.currency(value), style: AppTextStyles.bodyMedium),
      ],
    );
  }

  void _showAddressForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddressFormSheet(
        onSaved: (address) {
          final uid = context.read<AuthProvider>().user?.uid;
          if (uid != null) {
            context.read<ProfileProvider>().addAddress(uid, address);
            context.read<CheckoutProvider>().selectAddress(address);
          }
        },
      ),
    );
  }
}

