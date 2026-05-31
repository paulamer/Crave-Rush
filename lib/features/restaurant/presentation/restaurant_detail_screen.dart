import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../../core/widgets/shimmer_widgets.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../home/presentation/restaurant_provider.dart';
import '../../restaurant/domain/restaurant_model.dart';
import 'menu_item_card.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final String restaurantId;

  const RestaurantDetailScreen({super.key, required this.restaurantId});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<RestaurantProvider>()
          .loadRestaurantDetail(widget.restaurantId);
    });
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, _) {
        if (provider.status == RestaurantLoadStatus.loading &&
            provider.selectedRestaurant == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const ShimmerList(
              itemCount: 4,
              itemBuilder: ShimmerMenuItemCard.new,
            ),
          );
        }

        if (provider.status == RestaurantLoadStatus.error) {
          return Scaffold(
            appBar: AppBar(),
            body: ErrorStateWidget(
              message: provider.errorMessage ?? AppStrings.errorGeneric,
              onRetry: () =>
                  provider.loadRestaurantDetail(widget.restaurantId),
            ),
          );
        }

        final restaurant = provider.selectedRestaurant;
        if (restaurant == null) return const SizedBox();

        final categories = provider.menuCategories;
        if (_tabController == null ||
            _tabController!.length != categories.length) {
          _tabController?.dispose();
          _tabController = TabController(
            length: categories.length,
            vsync: this,
          );
        }

        final itemsByCategory = provider.itemsByCategory;

        return Scaffold(
          body: NestedScrollView(
            controller: _scrollController,
            headerSliverBuilder: (context, _) => [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                backgroundColor: AppColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  background: Hero(
                    tag: 'restaurant-logo-${restaurant.id}',
                    child: CachedImageWidget(
                      imageUrl: restaurant.bannerUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _buildRestaurantInfo(restaurant),
              ),
              if (categories.isNotEmpty)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _StickyTabBarDelegate(
                    TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      labelColor: AppColors.primary,
                      unselectedLabelColor: AppColors.textSecondary,
                      indicatorColor: AppColors.primary,
                      indicatorSize: TabBarIndicatorSize.label,
                      tabs: categories
                          .map((c) => Tab(text: c.name))
                          .toList(),
                    ),
                  ),
                ),
            ],
            body: categories.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'No menu available',
                    subtitle: 'This restaurant hasn\'t added their menu yet.',
                  )
                : TabBarView(
                    controller: _tabController,
                    children: categories.map((category) {
                      final items = itemsByCategory[category.id] ?? [];
                      if (items.isEmpty) {
                        return const EmptyStateWidget(
                          icon: Icons.no_food_rounded,
                          title: 'No items',
                          subtitle: 'No items in this category.',
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        itemCount: items.length,
                        itemBuilder: (context, index) => MenuItemCard(
                          item: items[index],
                          restaurantId: restaurant.id,
                          restaurantName: restaurant.name,
                        ),
                      );
                    }).toList(),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildRestaurantInfo(RestaurantModel restaurant) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(restaurant.name, style: AppTextStyles.headlineLarge),
          const SizedBox(height: 4),
          Text(restaurant.cuisineType, style: AppTextStyles.bodyMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              _infoTile(
                  Icons.star_rounded, AppColors.warning,
                  AppFormatters.rating(restaurant.rating),
                  '${AppFormatters.reviewCount(restaurant.reviewCount)} reviews'),
              _infoTile(
                  Icons.access_time_rounded, AppColors.primary,
                  '${restaurant.deliveryTimeMin} min', AppStrings.deliveryTimeLabel),
              _infoTile(
                  Icons.delivery_dining_rounded, AppColors.textSecondary,
                  restaurant.deliveryFee == 0
                      ? AppStrings.freeDelivery
                      : AppFormatters.currency(restaurant.deliveryFee),
                  AppStrings.deliveryFeeLabel),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: restaurant.isOpen
                      ? AppColors.openBadge.withValues(alpha: 0.15)
                      : AppColors.closedBadge.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: restaurant.isOpen
                          ? AppColors.openBadge
                          : AppColors.closedBadge,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      restaurant.isOpen
                          ? AppStrings.openNow
                          : AppStrings.closedNow,
                      style: AppTextStyles.badgeStyle.copyWith(
                        color: restaurant.isOpen
                            ? AppColors.openBadge
                            : AppColors.closedBadge,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Min. order: ${AppFormatters.currency(restaurant.minimumOrder)}',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTile(IconData icon, Color color, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(value,
              style: AppTextStyles.titleMedium, textAlign: TextAlign.center),
          Text(label,
              style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _StickyTabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
          BuildContext context, double shrinkOffset, bool overlapsContent) =>
      Container(
        color: AppColors.background,
        child: tabBar,
      );

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}

