import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../restaurant/domain/menu_item_model.dart';
import 'item_detail_sheet.dart';

class MenuItemCard extends StatelessWidget {
  final MenuItemModel item;
  final String restaurantId;
  final String restaurantName;

  const MenuItemCard({
    super.key,
    required this.item,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _buildImage(),
          Expanded(child: _buildDetails(context)),
        ],
      ),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
      child: CachedImageWidget(
        imageUrl: item.imageUrl,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final qty = cart.getQuantityForItem(item.id);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            style: AppTextStyles.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            item.description,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                AppFormatters.currency(item.price),
                style: AppTextStyles.priceStyle,
              ),
              const Spacer(),
              qty > 0 && !item.hasOptions
                  ? _buildQuantityControls(context, cart, qty)
                  : _buildAddButton(context, cart),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context, CartProvider cart) {
    return GestureDetector(
      onTap: () => _onAddTapped(context, cart),
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.add, color: AppColors.textOnPrimary, size: 20),
      ),
    );
  }

  Widget _buildQuantityControls(
      BuildContext context, CartProvider cart, int qty) {
    final cartItem =
        cart.items.firstWhere((i) => i.menuItemId == item.id);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _controlButton(
          icon: Icons.remove,
          onTap: () => cart.updateQuantity(cartItem.id, qty - 1),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(qty.toString(), style: AppTextStyles.titleMedium),
        ),
        _controlButton(
          icon: Icons.add,
          onTap: () => cart.updateQuantity(cartItem.id, qty + 1),
        ),
      ],
    );
  }

  Widget _controlButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.textOnPrimary, size: 16),
      ),
    );
  }

  void _onAddTapped(BuildContext context, CartProvider cart) {
    if (cart.isFromDifferentRestaurant(restaurantId)) {
      _showClearCartDialog(context, cart);
      return;
    }
    if (item.hasOptions) {
      _showItemDetail(context);
      return;
    }
    cart.addItem(
      item: item,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      quantity: 1,
    );
    context.showSnackBar('${item.name} added to cart');
  }

  void _showClearCartDialog(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.cartClearTitle),
        content: const Text(AppStrings.cartClearMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(AppStrings.cartClearCancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              cart.clearCart();
              _onAddTapped(context, cart);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
            child: const Text(AppStrings.cartClearConfirm),
          ),
        ],
      ),
    );
  }

  void _showItemDetail(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ItemDetailSheet(
        item: item,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
      ),
    );
  }
}

