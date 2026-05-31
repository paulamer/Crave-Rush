import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../restaurant/domain/menu_item_model.dart';

class ItemDetailSheet extends StatefulWidget {
  final MenuItemModel item;
  final String restaurantId;
  final String restaurantName;

  const ItemDetailSheet({
    super.key,
    required this.item,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  State<ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends State<ItemDetailSheet> {
  int _quantity = 1;
  final Map<String, String> _selectedOptions = {};
  double _optionsExtraPrice = 0.0;

  double get _totalPrice =>
      (widget.item.price + _optionsExtraPrice) * _quantity;

  bool get _allRequiredSelected {
    return widget.item.options.every(
      (option) => _selectedOptions.containsKey(option.label),
    );
  }

  void _selectOption(MenuItemOption option, OptionChoice choice) {
    setState(() {
      final oldChoice = widget.item.options
          .expand((o) => o.choices)
          .firstWhere(
            (c) => c.name == _selectedOptions[option.label],
            orElse: () => const OptionChoice(name: '', extraPrice: 0),
          );
      _optionsExtraPrice -= oldChoice.extraPrice;
      _selectedOptions[option.label] = choice.name;
      _optionsExtraPrice += choice.extraPrice;
    });
  }

  void _addToCart() {
    final cart = context.read<CartProvider>();
    if (cart.isFromDifferentRestaurant(widget.restaurantId)) {
      Navigator.pop(context);
      return;
    }
    cart.addItem(
      item: widget.item,
      restaurantId: widget.restaurantId,
      restaurantName: widget.restaurantName,
      quantity: _quantity,
      selectedOptions: Map.from(_selectedOptions),
      optionsExtraPrice: _optionsExtraPrice,
    );
    Navigator.pop(context);
    context.showSnackBar('${widget.item.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            _buildDragHandle(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  _buildItemImage(),
                  const SizedBox(height: 16),
                  _buildItemHeader(),
                  const SizedBox(height: 20),
                  ...widget.item.options.map(_buildOptionGroup),
                  const SizedBox(height: 20),
                  _buildQuantityRow(),
                  const SizedBox(height: 24),
                  _buildAddButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      width: 40,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildItemImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: CachedImageWidget(
        imageUrl: widget.item.imageUrl,
        height: 200,
        width: double.infinity,
      ),
    );
  }

  Widget _buildItemHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.item.name, style: AppTextStyles.headlineMedium),
        const SizedBox(height: 8),
        Text(widget.item.description, style: AppTextStyles.bodyMedium),
        const SizedBox(height: 12),
        Text(AppFormatters.currency(widget.item.price),
            style: AppTextStyles.priceLarge),
      ],
    );
  }

  Widget _buildOptionGroup(MenuItemOption option) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(option.label, style: AppTextStyles.headlineSmall),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(AppStrings.required,
                  style: AppTextStyles.badgeStyle
                      .copyWith(color: AppColors.primary)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...option.choices.map((choice) => _buildChoiceTile(option, choice)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildChoiceTile(MenuItemOption option, OptionChoice choice) {
    final isSelected = _selectedOptions[option.label] == choice.name;
    return GestureDetector(
      onTap: () => _selectOption(option, choice),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 1.5)
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.textDisabled,
                  width: 2,
                ),
                color: isSelected ? AppColors.primary : Colors.transparent,
              ),
              child: isSelected
                  ? const Icon(Icons.circle, size: 10, color: AppColors.textOnPrimary)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(choice.name, style: AppTextStyles.titleMedium),
            ),
            if (choice.extraPrice > 0)
              Text(
                '+${AppFormatters.currency(choice.extraPrice)}',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.primary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuantityRow() {
    return Row(
      children: [
        Text(AppStrings.quantity, style: AppTextStyles.headlineSmall),
        const Spacer(),
        _controlButton(
          icon: Icons.remove,
          onTap: () => setState(() {
            if (_quantity > 1) _quantity--;
          }),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(_quantity.toString(), style: AppTextStyles.headlineMedium),
        ),
        _controlButton(
          icon: Icons.add,
          onTap: () => setState(() => _quantity++),
        ),
      ],
    );
  }

  Widget _controlButton({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildAddButton() {
    return CustomButton(
      label:
          '${AppStrings.addToCart} • ${AppFormatters.currency(_totalPrice)}',
      onPressed: _allRequiredSelected ? _addToCart : null,
    );
  }
}

