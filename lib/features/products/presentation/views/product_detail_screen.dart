import 'package:flutter/material.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/models/product.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../cart/presentation/views/cart_icon_button.dart';
import '../../../favorites/presentation/views/favorite_toggle_button.dart';
import '../view_models/product_detail_view_model.dart';

/// 商品詳細画面。
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final ProductDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final deps = AppDependenciesScope.of(context);
    _viewModel = ProductDetailViewModel(
      productId: widget.productId,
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

  void _onAddToCart() {
    if (!_viewModel.addToCart()) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('カートに追加しました'),
          action: SnackBarAction(
            label: 'カートを見る',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final product = _viewModel.product;
        return Scaffold(
          appBar: AppBar(
            title: const Text('商品詳細'),
            actions: [
              if (product != null)
                FavoriteToggleButton(
                  isFavorite: _viewModel.isFavorite,
                  onPressed: _viewModel.toggleFavorite,
                ),
              CartIconButton(
                itemCount: _viewModel.cartItemCount,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.cart),
              ),
            ],
          ),
          body: switch (product) {
            final product? => _ProductDetailBody(
              product: product,
              quantityInCart: _viewModel.quantityInCart,
            ),
            null when _viewModel.isLoading => const Center(
              child: CircularProgressIndicator(),
            ),
            null => Center(child: Text(_viewModel.errorMessage ?? '')),
          },
          bottomNavigationBar:
              product == null
                  ? null
                  : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: _AddToCartButton(
                        availability: _viewModel.addToCartAvailability,
                        onPressed: _onAddToCart,
                      ),
                    ),
                  ),
        );
      },
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({
    required this.product,
    required this.quantityInCart,
  });

  final Product product;
  final int quantityInCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Chip(label: Text(product.category.label)),
        ),
        const SizedBox(height: 8),
        Text(product.name, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          formatPrice(product.price),
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        if (product.description.isNotEmpty) ...[
          Text(product.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
        ],
        const Divider(),
        _InfoRow(label: '商品ID', value: product.id),
        _InfoRow(label: 'カテゴリ', value: product.category.label),
        _InfoRow(
          label: '在庫数',
          value: product.isInStock ? '${product.stock}' : '在庫切れ',
        ),
        _InfoRow(label: 'カート内の数量', value: '$quantityInCart'),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label)),
          Expanded(child: Text(value, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  const _AddToCartButton({required this.availability, required this.onPressed});

  final AddToCartAvailability availability;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final label = switch (availability) {
      AddToCartAvailability.available => 'カートに追加',
      AddToCartAvailability.outOfStock => '在庫切れ',
      AddToCartAvailability.limitReached => '在庫数の上限までカートに入っています',
    };
    return FilledButton.icon(
      onPressed:
          availability == AddToCartAvailability.available ? onPressed : null,
      icon: const Icon(Icons.add_shopping_cart),
      label: Text(label),
    );
  }
}
