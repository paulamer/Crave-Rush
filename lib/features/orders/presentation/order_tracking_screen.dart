import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/state_widgets.dart';
import '../../checkout/domain/order_model.dart';
import 'orders_provider.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  static const List<OrderStatus> _steps = [
    OrderStatus.placed,
    OrderStatus.confirmed,
    OrderStatus.preparing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  static const List<String> _stepLabels = [
    AppStrings.orderPlaced,
    AppStrings.orderConfirmed,
    AppStrings.orderPreparing,
    AppStrings.orderOutForDelivery,
    AppStrings.orderDelivered,
  ];

  static const List<IconData> _stepIcons = [
    Icons.receipt_long_rounded,
    Icons.check_circle_outline_rounded,
    Icons.soup_kitchen_rounded,
    Icons.delivery_dining_rounded,
    Icons.home_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final ordersProvider = context.read<OrdersProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.orderTracking),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: StreamBuilder<OrderModel>(
        stream: ordersProvider.watchOrder(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return ErrorStateWidget(
              message: AppStrings.errorGeneric,
              onRetry: () {},
            );
          }
          final order = snapshot.data!;
          return _buildContent(context, order);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, OrderModel order) {
    final currentIndex = _steps.indexOf(order.status);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderHeader(order),
          const SizedBox(height: 28),
          Text('Order Status', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 20),
          _buildStepper(currentIndex),
          const SizedBox(height: 28),
          _buildOrderItems(order),
          const SizedBox(height: 28),
          _buildDeliveryInfo(order),
        ],
      ),
    );
  }

  Widget _buildOrderHeader(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(order.restaurantName,
                    style: AppTextStyles.headlineSmall),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  AppFormatters.ordinalStatus(order.status.value),
                  style: AppTextStyles.badgeStyle
                      .copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            AppFormatters.shortId(order.id),
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            AppFormatters.dateTime(order.createdAt),
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.total, style: AppTextStyles.bodyMedium),
              Text(AppFormatters.currency(order.totalPrice),
                  style: AppTextStyles.priceLarge),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStepper(int currentIndex) {
    return Column(
      children: List.generate(_steps.length, (index) {
        final isDone = index <= currentIndex;
        final isActive = index == currentIndex;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppColors.primary
                        : AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                    border: isActive
                        ? Border.all(color: AppColors.primary, width: 2)
                        : null,
                  ),
                  child: Icon(
                    _stepIcons[index],
                    size: 20,
                    color: isDone
                        ? AppColors.textOnPrimary
                        : AppColors.textDisabled,
                  ),
                ),
                if (index < _steps.length - 1)
                  Container(
                    width: 2,
                    height: 36,
                    color: isDone && index < currentIndex
                        ? AppColors.primary
                        : AppColors.divider,
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stepLabels[index],
                    style: isDone
                        ? AppTextStyles.titleMedium
                        : AppTextStyles.bodyMedium,
                  ),
                  if (isActive)
                    Text(
                      'In progress...',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.primary),
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildOrderItems(OrderModel order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Items (${order.itemCount})', style: AppTextStyles.headlineMedium),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: order.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Text('${item.quantity}x',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.primary)),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(item.name,
                            style: AppTextStyles.bodyMedium)),
                    Text(AppFormatters.currency(item.totalPrice),
                        style: AppTextStyles.bodyMedium),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryInfo(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.deliveryAddress,
              style: AppTextStyles.headlineSmall),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.location_on_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(order.deliveryAddress.displayAddress,
                    style: AppTextStyles.bodyMedium),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

