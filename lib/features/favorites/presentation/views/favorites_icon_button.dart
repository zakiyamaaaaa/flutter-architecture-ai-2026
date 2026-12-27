import 'package:flutter/material.dart';

/// お気に入り件数バッジ付きの、お気に入り一覧への遷移ボタン。
class FavoritesIconButton extends StatelessWidget {
  const FavoritesIconButton({
    super.key,
    required this.count,
    required this.onPressed,
  });

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'お気に入り一覧',
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        child: const Icon(Icons.favorite_border),
      ),
    );
  }
}
