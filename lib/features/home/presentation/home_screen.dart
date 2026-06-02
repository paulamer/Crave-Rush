import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/cached_image_widget.dart';
import '../../../core/widgets/shimmer_widgets.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../../seed_data.dart';
import 'banner_carousel.dart';
import 'category_list.dart';
import 'restaurant_card.dart';
import 'restaurant_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _categories = [
    AppStrings.categoryAll,
    AppStrings.categoryPizza,
    AppStrings.categoryBurgers,
    AppStrings.categorySushi,
    AppStrings.categorySandwiches,
    AppStrings.categoryChicken,
    AppStrings.categoryDesserts,
    AppStrings.categoryDrinks,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RestaurantProvider>().loadRestaurants();
    });
  }

  Future<void> _onRefresh() async {
    await context.read<RestaurantProvider>().loadRestaurants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _onRefresh,
        child: Consumer<RestaurantProvider>(
          builder: (context, provider, _) {
            if (provider.status == RestaurantLoadStatus.loading &&
                provider.allRestaurants.isEmpty) {
              return _buildLoadingState();
            }
            if (provider.status == RestaurantLoadStatus.error &&
                provider.allRestaurants.isEmpty) {
              return ErrorStateWidget(
                message: provider.errorMessage ?? AppStrings.errorGeneric,
                onRetry: () => provider.loadRestaurants(),
              );
            }
            return _buildContent(provider);
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.deliverTo, style: AppTextStyles.bodySmall),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_on_rounded,
                  color: AppColors.primary, size: 16),
              const SizedBox(width: 4),
              Text(AppStrings.cityLabel, style: AppTextStyles.titleMedium),
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary, size: 16),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
          tooltip: 'Seed / Refresh Photos',
          onPressed: () async {
            final scaffoldMessenger = ScaffoldMessenger.of(context);
            final provider = context.read<RestaurantProvider>();
            scaffoldMessenger.showSnackBar(
              const SnackBar(content: Text('Populating Firestore database with beautiful Unsplash photos...')),
            );
            try {
              final seed = SeedData();
              await seed.seedAll();
              if (mounted) {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(content: Text('Firestore database successfully seeded with photos!')),
                );
                provider.loadRestaurants();
              }
            } catch (e) {
              if (mounted) {
                scaffoldMessenger.showSnackBar(
                  SnackBar(content: Text('Error seeding: $e')),
                );
              }
            }
          },
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildContent(RestaurantProvider provider) {
    final topRated = provider.topRated.take(5).toList();

    return ListView(
      children: [
        const SizedBox(height: 16),
        const BannerCarousel(
          bannerUrls: [
            'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=800',
            'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?q=80&w=800',
            'https://images.unsplash.com/photo-1551024601-bec78aea704b?q=80&w=800',
          ],
        ),
        const SizedBox(height: 16),
        CategoryList(
          categories: _categories,
          selected: provider.selectedCategory,
          onSelected: provider.filterByCategory,
        ),
        const SizedBox(height: 24),
        if (topRated.isNotEmpty && provider.selectedCategory == 'All') ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(AppStrings.topRated, style: AppTextStyles.headlineMedium),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 290,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: topRated.length,
              itemBuilder: (context, index) {
                final r = topRated[index];
                return SizedBox(
                  width: 240,
                  child: RestaurantCard(
                    restaurant: r,
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
        if (provider.categoryItems.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('${provider.selectedCategory} for You',
                style: AppTextStyles.headlineMedium),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: provider.categoryItems.length,
              itemBuilder: (context, index) {
                final item = provider.categoryItems[index];
                return GestureDetector(
                  onTap: () {
                    if (item.restaurantId != null) {
                      context.push(AppRoutes.restaurant,
                          extra: item.restaurantId);
                    }
                  },
                  child: Container(
                    width: 280,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedImageWidget(
                            imageUrl: item.imageUrl,
                            width: 80,
                            height: 80,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                item.name,
                                style: AppTextStyles.titleMedium,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.currency(item.price),
                                style: AppTextStyles.priceStyle,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(AppStrings.allRestaurants,
                  style: AppTextStyles.headlineMedium),
              const Spacer(),
              Text(
                '${provider.restaurants.length} places',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (provider.restaurants.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              children: [
                const EmptyStateWidget(
                  icon: Icons.restaurant_outlined,
                  title: 'No restaurants found',
                  subtitle: 'Your database is empty. Populate it to see delicious food!',
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () async {
                    final scaffoldMessenger = ScaffoldMessenger.of(context);
                    final provider = context.read<RestaurantProvider>();
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(content: Text('Seeding Firebase with sample food and restaurants...')),
                    );
                    try {
                      final seed = SeedData();
                      await seed.seedAll();
                      if (mounted) {
                        scaffoldMessenger.showSnackBar(
                          const SnackBar(content: Text('Database seeded successfully!')),
                        );
                        provider.loadRestaurants();
                      }
                    } catch (e) {
                      if (mounted) {
                        scaffoldMessenger.showSnackBar(
                          SnackBar(content: Text('Error seeding: $e')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(200, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Seed Sample Data',
                    style: TextStyle(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.restaurants.length,
            itemBuilder: (context, index) =>
                RestaurantCard(restaurant: provider.restaurants[index]),
          ),
        const SizedBox(height: 100),
      ],
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      children: const [
        SizedBox(height: 16),
        ShimmerBox(width: double.infinity, height: 180, borderRadius: 16),
        SizedBox(height: 20),
        ShimmerRestaurantCard(),
        ShimmerRestaurantCard(),
        ShimmerRestaurantCard(),
      ],
    );
  }
}

