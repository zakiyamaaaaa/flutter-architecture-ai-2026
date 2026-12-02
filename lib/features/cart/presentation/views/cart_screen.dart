import 'package:flutter/material.dart';

import '../../../../core/di/app_dependencies.dart';
import '../../../../core/models/cart_item.dart';
import '../../../../core/utils/price_formatter.dart';
import '../view_models/cart_view_model.dart';

/// カート画面。
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final CartViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final deps = AppDependenciesScope.of(context);
    _viewModel = CartViewModel(
      productRepository: deps.productRepository,
      cartRepository: deps.cartRepository,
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
          appBar: AppBar(title: const Text('カート')),
          body: _buildBody(context),
          bottomNavigationBar:
              _viewModel.isEmpty
                  ? null
                  : _CartSummary(
                    totalQuantity: _viewModel.totalQuantity,
                    totalPrice: _viewModel.totalPrice,
                  ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_viewModel.isEmpty) {
      return const Center(child: Text('カートは空です'));
    }
    if (_viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _viewModel.errorMessage;
    if (error != null) {
      return Center(child: Text(error));
    }
    final items = _viewModel.items;
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final item = items[index];
        return _CartItemTile(
          item: item,
          subtotal: _viewModel.subtotalOf(item),
          onIncrement:
              _viewModel.canIncrement(item)
                  ? () => _viewModel.increment(item)
                  : null,
          onDecrement:
              _viewModel.canDecrement(item)
                  ? () => _viewModel.decrement(item)
                  : null,
          onRemove: () => _viewModel.remove(item),
        );
      },
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({
    required this.item,
    required this.subtotal,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  final CartItem item;
  final int subtotal;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = item.product;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  '${formatPrice(product.price)} × ${item.quantity}'
                  '（在庫 ${product.stock}）',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '小計 ${formatPrice(subtotal)}',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '数量を減らす',
            onPressed: onDecrement,
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text('${item.quantity}', style: theme.textTheme.titleMedium),
          IconButton(
            tooltip: '数量を増やす',
            onPressed: onIncrement,
            icon: const Icon(Icons.add_circle_outline),
          ),
          IconButton(
            tooltip: '削除',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.totalQuantity, required this.totalPrice});

  final int totalQuantity;
  final int totalPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      elevation: 8,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('合計（$totalQuantity点）', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                formatPrice(totalPrice),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
