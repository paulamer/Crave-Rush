import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
// ignore: depend_on_referenced_packages
import '../../features/auth/presentation/auth_provider.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/restaurant/presentation/restaurant_detail_screen.dart';
import '../../features/restaurant/domain/restaurant_model.dart';
import '../../features/cart/presentation/cart_screen.dart';
import '../../features/checkout/presentation/checkout_screen.dart';
import '../../features/checkout/presentation/order_confirmation_screen.dart';
import '../../features/orders/presentation/order_tracking_screen.dart';
import '../../features/orders/presentation/order_history_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/saved_addresses_screen.dart';
import 'app_routes.dart';
import '../widgets/app_shell.dart';

class AppRouter {
  static GoRouter createRouter(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isAuthRoute = state.uri.path == AppRoutes.login ||
            state.uri.path == AppRoutes.register ||
            state.uri.path == AppRoutes.splash;

        if (!isAuthenticated && !isAuthRoute) {
          return AppRoutes.login;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (_, __) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (_, __) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (_, __) => const RegisterScreen(),
        ),
        ShellRoute(
          builder: (context, state, child) => AppShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const HomeScreen(),
            ),
            GoRoute(
              path: AppRoutes.search,
              builder: (_, __) => const SearchScreen(),
            ),
            GoRoute(
              path: AppRoutes.orderHistory,
              builder: (_, __) => const OrderHistoryScreen(),
            ),
            GoRoute(
              path: AppRoutes.profile,
              builder: (_, __) => const ProfileScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.restaurant,
          builder: (context, state) {
            final extra = state.extra;
            final restaurantId = extra is RestaurantModel
                ? extra.id
                : (extra as String? ?? '');
            return RestaurantDetailScreen(restaurantId: restaurantId);
          },
        ),
        GoRoute(
          path: AppRoutes.cart,
          builder: (_, __) => const CartScreen(),
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return CheckoutScreen(
              deliveryFee: (extra['deliveryFee'] as num?)?.toDouble() ?? 5.0,
            );
          },
        ),
        GoRoute(
          path: AppRoutes.orderConfirmation,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return OrderConfirmationScreen(
              orderId: extra['orderId'] as String? ?? '',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.orderTracking,
          builder: (context, state) {
            final extra = state.extra as Map<String, dynamic>? ?? {};
            return OrderTrackingScreen(
              orderId: extra['orderId'] as String? ?? '',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.editProfile,
          builder: (_, __) => const EditProfileScreen(),
        ),
        GoRoute(
          path: AppRoutes.savedAddresses,
          builder: (_, __) => const SavedAddressesScreen(),
        ),
      ],
    );
  }
}

