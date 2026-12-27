import 'package:flutter/material.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/models/product.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../cart/presentation/views/cart_icon_button.dart';
import '../../../favorites/presentation/views/favorite_toggle_button.dart';
import '../../../favorites/presentation/views/favorites_icon_button.dart';
import '../view_models/product_list_view_model.dart';

/// 商品一覧画面。
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final ProductListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final deps = AppDependenciesScope.of(context);
    _viewModel = ProductListViewModel(
      productRepository: deps.productRepository,
      cartRepository: deps.cartRepository,
      favoritesRepository: deps.favoritesRepository,
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('商品一覧'),
            actions: [
              FavoritesIconButton(
                count: _viewModel.favoriteCount,
                onPressed:
                    () => Navigator.pushNamed(context, AppRoutes.favorites),
              ),
              CartIconButton(
                itemCount: _viewModel.cartItemCount,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
              ),
            ],
          ),
          body: _buildBody(context),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_viewModel.isLoading && _viewModel.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _viewModel.errorMessage;
    if (error != null && _viewModel.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(error),
            const SizedBox(height: 12),
            FilledButton(onPressed: _viewModel.load, child: const Text('再試行')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _viewModel.load(forceRefresh: true),
      child: ListView.separated(
        itemCount: _viewModel.products.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final product = _viewModel.products[index];
          return _ProductTile(
            product: product,
            isFavorite: _viewModel.isFavorite(product.id),
            onTap:
                () => Navigator.pushNamed(
                  context,
                  AppRoutes.productDetail,
                  arguments: product.id,
                ),
            onToggleFavorite: () => _viewModel.toggleFavorite(product.id),
          );
        },
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        child: Text(product.category.label.characters.first),
      ),
      title: Text(product.name),
      subtitle: Text(
        '${product.category.label}・ID: ${product.id}・'
        '${product.isInStock ? '在庫 ${product.stock}' : '在庫切れ'}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatPrice(product.price), style: theme.textTheme.titleMedium),
          FavoriteToggleButton(
            isFavorite: isFavorite,
            onPressed: onToggleFavorite,
          ),
        ],
      ),
    );
  }
}
