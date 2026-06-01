import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../restaurant/domain/restaurant_model.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final EdgeInsetsGeometry? margin;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.restaurant, extra: restaurant),
      child: Container(
        margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBanner(),
            _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Stack(
      children: [
        Hero(
          tag: 'restaurant-logo-${restaurant.id}',
          child: CachedImageWidget(
            imageUrl: restaurant.bannerUrl,
            height: 140,
            width: double.infinity,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
        ),
        Positioned(
          top: 10,
          right: 10,
          child: _buildOpenBadge(),
        ),
      ],
    );
  }

  Widget _buildOpenBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: restaurant.isOpen ? AppColors.openBadge : AppColors.closedBadge,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        restaurant.isOpen ? AppStrings.openNow : AppStrings.closedNow,
        style: AppTextStyles.badgeStyle,
      ),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            restaurant.name,
            style: AppTextStyles.headlineSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            restaurant.cuisineType,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildInfoChip(
                Icons.star_rounded,
                AppColors.warning,
                AppFormatters.rating(restaurant.rating),
              ),
              _buildInfoChip(
                Icons.access_time_rounded,
                AppColors.primary,
                '${restaurant.deliveryTimeMin} min',
              ),
              _buildInfoChip(
                Icons.delivery_dining_rounded,
                AppColors.textSecondary,
                restaurant.deliveryFee == 0
                    ? AppStrings.freeDelivery
                    : AppFormatters.currency(restaurant.deliveryFee),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

