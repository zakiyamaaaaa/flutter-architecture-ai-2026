import 'package:flutter/material.dart';

import 'core/di/app_dependencies.dart';
import 'core/routing/app_routes.dart';
import 'features/cart/presentation/views/cart_screen.dart';
import 'features/favorites/presentation/views/favorites_screen.dart';
import 'features/products/presentation/views/product_detail_screen.dart';
import 'features/products/presentation/views/product_list_screen.dart';

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return AppDependenciesScope(
      dependencies: dependencies,
      child: MaterialApp(
        title: 'Simple Shop',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        initialRoute: AppRoutes.productList,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<void>? _onGenerateRoute(RouteSettings settings) {
    final Widget? page = switch (settings.name) {
      AppRoutes.productList => const ProductListScreen(),
      AppRoutes.productDetail => switch (settings.arguments) {
        final String productId => ProductDetailScreen(productId: productId),
        _ => null,
      },
      AppRoutes.cart => const CartScreen(),
      AppRoutes.favorites => const FavoritesScreen(),
      _ => null,
    };
    if (page == null) return null;
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }
}
