import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/state_widgets.dart';
import '../domain/cart_item_model.dart';
import 'cart_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const double _deliveryFee = 5.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.cart),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.shopping_cart_outlined,
              title: AppStrings.cartEmpty,
              subtitle: AppStrings.cartEmptySubtitle,
              actionLabel: 'Explore Restaurants',
              onAction: () => context.go(AppRoutes.home),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) =>
                      CartItemTile(item: cart.items[index]),
                ),
              ),
              _buildSummary(context, cart),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummary(BuildContext context, CartProvider cart) {
    final subtotal = cart.subtotal;
    final total = subtotal + _deliveryFee;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        children: [
          if (cart.restaurantName != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(Icons.store_rounded,
                      color: AppColors.primary, size: 16),
                  const SizedBox(width: 8),
                  Text(cart.restaurantName!,
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ),
          _summaryRow(AppStrings.subtotal, AppFormatters.currency(subtotal)),
          const SizedBox(height: 8),
          _summaryRow(AppStrings.deliveryFee, AppFormatters.currency(_deliveryFee)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          _summaryRow(
            AppStrings.total,
            AppFormatters.currency(total),
            isBold: true,
          ),
          const SizedBox(height: 16),
          CustomButton(
            label: AppStrings.proceedToCheckout,
            onPressed: () => context.push(
              AppRoutes.checkout,
              extra: {'deliveryFee': _deliveryFee},
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    final style = isBold ? AppTextStyles.headlineSmall : AppTextStyles.bodyMedium;
    final valueStyle =
        isBold ? AppTextStyles.priceLarge : AppTextStyles.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: valueStyle),
      ],
    );
  }
}

class CartItemTile extends StatelessWidget {
  final CartItemModel item;

  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartProvider>();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CachedImageWidget(
            imageUrl: item.imageUrl,
            width: 64,
            height: 64,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name,
                    style: AppTextStyles.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                if (item.selectedOptions.isNotEmpty)
                  Text(
                    item.selectedOptions.values.join(', '),
                    style: AppTextStyles.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 6),
                Text(
                  AppFormatters.currency(item.totalPrice),
                  style: AppTextStyles.priceStyle,
                ),
              ],
            ),
          ),
          _buildQuantityControls(context, cart),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(BuildContext context, CartProvider cart) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _controlButton(
          icon: item.quantity == 1 ? Icons.delete_outline_rounded : Icons.remove,
          color: item.quantity == 1 ? AppColors.error : AppColors.textSecondary,
          onTap: () => cart.updateQuantity(item.id, item.quantity - 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(item.quantity.toString(),
              style: AppTextStyles.headlineSmall),
        ),
        _controlButton(
          icon: Icons.add,
          color: AppColors.primary,
          onTap: () => cart.updateQuantity(item.id, item.quantity + 1),
        ),
      ],
    );
  }

  Widget _controlButton(
      {required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

