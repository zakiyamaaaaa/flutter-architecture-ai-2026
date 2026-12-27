import 'package:flutter/material.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/models/product.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/price_formatter.dart';
import '../view_models/favorites_view_model.dart';
import 'favorite_toggle_button.dart';

/// お気に入り一覧画面。
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final FavoritesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final deps = AppDependenciesScope.of(context);
    _viewModel = FavoritesViewModel(
      productRepository: deps.productRepository,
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
    return Scaffold(
      appBar: AppBar(title: const Text('お気に入り')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) => _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final products = _viewModel.favoriteProducts;
    if (products.isEmpty) {
      if (_viewModel.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      final error = _viewModel.errorMessage;
      if (error != null) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _viewModel.load,
                child: const Text('再試行'),
              ),
            ],
          ),
        );
      }
      return const Center(child: Text('お気に入りに登録した商品はありません'));
    }
    return ListView.separated(
      itemCount: products.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final product = products[index];
        return _FavoriteTile(
          product: product,
          onTap:
              () => Navigator.pushNamed(
                context,
                AppRoutes.productDetail,
                arguments: product.id,
              ),
          onToggleFavorite: () => _viewModel.toggleFavorite(product.id),
        );
      },
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({
    required this.product,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Product product;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        child: Text(product.category.label.characters.first),
      ),
      title: Text(product.name),
      subtitle: Text(
        '${formatPrice(product.price)}・'
        '${product.isInStock ? '在庫 ${product.stock}' : '在庫切れ'}',
      ),
      trailing: FavoriteToggleButton(
        isFavorite: true,
        onPressed: onToggleFavorite,
      ),
    );
  }
}
