import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../restaurant/domain/menu_item_model.dart';
import '../../restaurant/domain/restaurant_model.dart';
import 'search_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: context.read<SearchProvider>().search,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: AppStrings.searchHint,
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: _controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _controller.clear();
                      context.read<SearchProvider>().clearSearch();
                    },
                  )
                : null,
          ),
        ),
      ),
      body: Consumer<SearchProvider>(
        builder: (context, provider, _) {
          if (provider.status == SearchStatus.idle) {
            return const EmptyStateWidget(
              icon: Icons.search_rounded,
              title: 'Search for food',
              subtitle: 'Find restaurants and dishes.',
            );
          }
          if (provider.status == SearchStatus.loading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (!provider.hasResults) {
            return const EmptyStateWidget(
              icon: Icons.search_off_rounded,
              title: AppStrings.noResults,
              subtitle: AppStrings.noResultsSubtitle,
            );
          }
          return ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              if (provider.restaurantResults.isNotEmpty) ...[
                _buildSectionHeader(AppStrings.restaurantsSection,
                    provider.restaurantResults.length),
                ...provider.restaurantResults
                    .map((r) => _RestaurantResultTile(restaurant: r)),
              ],
              if (provider.menuItemResults.isNotEmpty) ...[
                _buildSectionHeader(AppStrings.dishesSection,
                    provider.menuItemResults.length),
                ...provider.menuItemResults
                    .map((i) => _MenuItemResultTile(item: i)),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Text(title, style: AppTextStyles.headlineSmall),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$count',
                style:
                    AppTextStyles.badgeStyle.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }
}

class _RestaurantResultTile extends StatelessWidget {
  final RestaurantModel restaurant;

  const _RestaurantResultTile({required this.restaurant});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CachedImageWidget(
          imageUrl: restaurant.logoUrl.isNotEmpty
              ? restaurant.logoUrl
              : restaurant.bannerUrl,
          width: 56,
          height: 56,
        ),
      ),
      title: Text(restaurant.name, style: AppTextStyles.titleMedium),
      subtitle: Text(
        '${restaurant.cuisineType} • ${restaurant.deliveryTimeMin} min',
        style: AppTextStyles.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: AppColors.warning, size: 14),
          const SizedBox(width: 4),
          Text(AppFormatters.rating(restaurant.rating),
              style: AppTextStyles.bodySmall),
        ],
      ),
      onTap: () => context.push(AppRoutes.restaurant, extra: restaurant),
    );
  }
}

class _MenuItemResultTile extends StatelessWidget {
  final MenuItemModel item;

  const _MenuItemResultTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CachedImageWidget(
          imageUrl: item.imageUrl,
          width: 56,
          height: 56,
        ),
      ),
      title: Text(item.name, style: AppTextStyles.titleMedium),
      subtitle: Text(
        item.description,
        style: AppTextStyles.bodySmall,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        AppFormatters.currency(item.price),
        style: AppTextStyles.priceStyle,
      ),
      onTap: () {
        if (item.restaurantId != null) {
          context.push(AppRoutes.restaurant, extra: item.restaurantId);
        }
      },
    );
  }
}

