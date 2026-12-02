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
      couponRepository: deps.couponRepository,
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
                    finalPrice: _viewModel.finalPrice,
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
    return ListView(
      children: [
        for (final item in items) ...[
          _CartItemTile(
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
          ),
          const Divider(height: 1),
        ],
        _CouponSection(
          appliedCode: _viewModel.appliedCouponCode,
          inputError: _viewModel.couponInputError,
          appliedWarning: _viewModel.appliedCouponWarning,
          onApply: _viewModel.applyCoupon,
          onRemove: _viewModel.removeCoupon,
        ),
        const Divider(height: 1),
        _PriceBreakdown(
          subtotalPrice: _viewModel.subtotalPrice,
          discountAmount: _viewModel.discountAmount,
          finalPrice: _viewModel.finalPrice,
        ),
      ],
    );
  }
}

/// クーポンコード入力欄と適用状態の表示。
class _CouponSection extends StatefulWidget {
  const _CouponSection({
    required this.appliedCode,
    required this.inputError,
    required this.appliedWarning,
    required this.onApply,
    required this.onRemove,
  });

  final String? appliedCode;
  final String? inputError;
  final String? appliedWarning;

  /// 適用に成功したら true を返す。
  final bool Function(String code) onApply;
  final VoidCallback onRemove;

  @override
  State<_CouponSection> createState() => _CouponSectionState();
}

class _CouponSectionState extends State<_CouponSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.onApply(_controller.text)) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appliedCode = widget.appliedCode;
    final warning = widget.appliedWarning;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('クーポン', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    hintText: 'クーポンコードを入力',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    errorText: widget.inputError,
                    errorMaxLines: 3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: _submit, child: const Text('適用')),
            ],
          ),
          if (appliedCode != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  warning == null
                      ? Icons.check_circle_outline
                      : Icons.warning_amber_outlined,
                  size: 20,
                  color:
                      warning == null
                          ? theme.colorScheme.primary
                          : theme.colorScheme.error,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    warning == null
                        ? '$appliedCode を適用中'
                        : '$appliedCode は現在適用されていません：$warning',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: warning == null ? null : theme.colorScheme.error,
                    ),
                  ),
                ),
                TextButton(onPressed: widget.onRemove, child: const Text('取消')),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 割引前金額・割引額・最終支払金額の内訳。
class _PriceBreakdown extends StatelessWidget {
  const _PriceBreakdown({
    required this.subtotalPrice,
    required this.discountAmount,
    required this.finalPrice,
  });

  final int subtotalPrice;
  final int discountAmount;
  final int finalPrice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _row(theme, '割引前金額', formatPrice(subtotalPrice)),
          const SizedBox(height: 4),
          _row(
            theme,
            '割引額',
            formatPrice(-discountAmount),
            valueColor: discountAmount > 0 ? theme.colorScheme.error : null,
          ),
          const Divider(height: 16),
          _row(
            theme,
            '最終支払金額',
            formatPrice(finalPrice),
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _row(
    ThemeData theme,
    String label,
    String value, {
    Color? valueColor,
    TextStyle? style,
  }) {
    final base = style ?? theme.textTheme.bodyMedium;
    return Row(
      children: [
        Text(label, style: base),
        const Spacer(),
        Text(value, style: base?.copyWith(color: valueColor)),
      ],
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
  const _CartSummary({required this.totalQuantity, required this.finalPrice});

  final int totalQuantity;
  final int finalPrice;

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
              Text('お支払い（$totalQuantity点）', style: theme.textTheme.titleMedium),
              const Spacer(),
              Text(
                formatPrice(finalPrice),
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
