import 'package:flutter/widgets.dart';

import '../../features/cart/data/repositories/cart_repository.dart';
import '../../features/cart/data/repositories/coupon_repository.dart';
import '../../features/products/data/data_sources/product_data_source.dart';
import '../../features/products/data/repositories/product_repository.dart';

/// アプリ全体で共有する依存オブジェクト（Repository等）のコンテナ。
///
/// Repository はアプリ内で単一インスタンスとし、SSOTを保証する。
class AppDependencies {
  AppDependencies({
    required this.productRepository,
    required this.cartRepository,
    required this.couponRepository,
  });

  /// モックAPIを用いた構成。
  factory AppDependencies.mock({
    Duration apiDelay = const Duration(seconds: 1),
  }) {
    return AppDependencies(
      productRepository: ProductRepositoryImpl(
        MockProductDataSource(delay: apiDelay),
      ),
      cartRepository: InMemoryCartRepository(),
      couponRepository: InMemoryCouponRepository(),
    );
  }

  final ProductRepository productRepository;
  final CartRepository cartRepository;
  final CouponRepository couponRepository;
}

/// Widgetツリーへ [AppDependencies] を提供する。
class AppDependenciesScope extends InheritedWidget {
  const AppDependenciesScope({
    super.key,
    required this.dependencies,
    required super.child,
  });

  final AppDependencies dependencies;

  static AppDependencies of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppDependenciesScope>();
    assert(scope != null, 'AppDependenciesScope が見つかりません');
    return scope!.dependencies;
  }

  @override
  bool updateShouldNotify(AppDependenciesScope oldWidget) =>
      dependencies != oldWidget.dependencies;
}
