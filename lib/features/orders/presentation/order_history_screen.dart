import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/shimmer_widgets.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../auth/presentation/auth_provider.dart';
import '../../cart/presentation/cart_provider.dart';
import '../../checkout/domain/order_model.dart';
import '../../restaurant/domain/menu_item_model.dart';
import 'orders_provider.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().user?.uid;
      if (uid != null) {
        context.read<OrdersProvider>().loadUserOrders(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.orderHistory)),
      body: Consumer<OrdersProvider>(
        builder: (context, provider, _) {
          if (provider.status == OrdersStatus.loading) {
            return const ShimmerList(
              itemCount: 4,
              itemBuilder: _ShimmerOrderCard.new,
            );
          }
          if (provider.status == OrdersStatus.error) {
            return ErrorStateWidget(
              message: provider.errorMessage ?? AppStrings.errorGeneric,
              onRetry: () {
                final uid = context.read<AuthProvider>().user?.uid;
                if (uid != null) provider.loadUserOrders(uid);
              },
            );
          }
          if (provider.orders.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.receipt_long_outlined,
              title: AppStrings.noOrders,
              subtitle: AppStrings.noOrdersSubtitle,
              actionLabel: 'Order Now',
              onAction: () => context.go(AppRoutes.home),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: provider.orders.length,
            itemBuilder: (context, index) =>
                _OrderCard(order: provider.orders[index]),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;

  const _OrderCard({required this.order});

  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return AppColors.success;
      case OrderStatus.outForDelivery:
        return AppColors.info;
      case OrderStatus.preparing:
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(order.status);

    return GestureDetector(
      onTap: () => context.push(
        AppRoutes.orderTracking,
        extra: {'orderId': order.id},
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.restaurantName,
                    style: AppTextStyles.headlineSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppFormatters.ordinalStatus(order.status.value),
                    style:
                        AppTextStyles.badgeStyle.copyWith(color: statusColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${order.itemCount} ${AppStrings.items} • ${AppFormatters.currency(order.totalPrice)}',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              AppFormatters.dateTime(order.createdAt),
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push(
                      AppRoutes.orderTracking,
                      extra: {'orderId': order.id},
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text(AppStrings.trackOrder),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _reorder(context),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    child: const Text(AppStrings.reorder),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _reorder(BuildContext context) {
    final cart = context.read<CartProvider>();
    if (cart.isFromDifferentRestaurant(order.restaurantId)) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(AppStrings.cartClearTitle),
          content: const Text(AppStrings.cartClearMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                cart.clearCart();
                _addReorderItems(context, cart);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(80, 40)),
              child: const Text(AppStrings.cartClearConfirm),
            ),
          ],
        ),
      );
    } else {
      _addReorderItems(context, cart);
    }
  }

  void _addReorderItems(BuildContext context, CartProvider cart) {
    for (final orderItem in order.items) {
      final fakeMenuItem = MenuItemModel(
        id: orderItem.menuItemId,
        name: orderItem.name,
        description: '',
        price: orderItem.unitPrice,
        imageUrl: orderItem.imageUrl,
        categoryId: '',
        isAvailable: true,
      );
      cart.addItem(
        item: fakeMenuItem,
        restaurantId: order.restaurantId,
        restaurantName: order.restaurantName,
        quantity: orderItem.quantity,
      );
    }
    context.push(AppRoutes.cart);
  }
}

class _ShimmerOrderCard extends StatelessWidget {
  const _ShimmerOrderCard();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(width: 200, height: 16, borderRadius: 4),
          SizedBox(height: 8),
          ShimmerBox(width: 140, height: 12, borderRadius: 4),
          SizedBox(height: 8),
          ShimmerBox(width: double.infinity, height: 40, borderRadius: 8),
        ],
      ),
    );
  }
}

