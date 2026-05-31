import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'core/constants/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_remote_data_source.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/cart/presentation/cart_provider.dart';
import 'features/checkout/data/order_repository_impl.dart';
import 'features/checkout/presentation/checkout_provider.dart';
import 'features/home/presentation/restaurant_provider.dart';
import 'features/orders/presentation/orders_provider.dart';
import 'features/profile/data/profile_repository_impl.dart';
import 'features/profile/presentation/profile_provider.dart';
import 'features/restaurant/data/restaurant_repository_impl.dart';
import 'features/search/presentation/search_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CraveRushApp());
}

class CraveRushApp extends StatelessWidget {
  const CraveRushApp({super.key});

  @override
  Widget build(BuildContext context) {
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    final storage = FirebaseStorage.instance;
    final googleSignIn = GoogleSignIn();
    const uuid = Uuid();

    final authDataSource = AuthRemoteDataSource(
      auth: auth,
      firestore: firestore,
    );
    final authRepo = AuthRepositoryImpl(
      dataSource: authDataSource,
      googleSignIn: googleSignIn,
      auth: auth,
      firestore: firestore,
    );
    final restaurantRepo =
        RestaurantRepositoryImpl(firestore: firestore);
    final orderRepo = OrderRepositoryImpl(
      firestore: firestore,
      uuid: uuid,
    );
    final profileRepo = ProfileRepositoryImpl(
      firestore: firestore,
      storage: storage,
      uuid: uuid,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(repository: authRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(uuid: uuid),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              RestaurantProvider(repository: restaurantRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => CheckoutProvider(repository: orderRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(repository: orderRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider(repository: profileRepo),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              SearchProvider(repository: restaurantRepo),
        ),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.createRouter(context);
          return MaterialApp.router(
            title: 'CraveRush',
            theme: AppTheme.darkTheme,
            routerConfig: router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

