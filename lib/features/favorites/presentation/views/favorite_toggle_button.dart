import 'package:flutter/material.dart';

/// お気に入り登録・解除を切り替えるハートアイコンボタン。
class FavoriteToggleButton extends StatelessWidget {
  const FavoriteToggleButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: isFavorite ? 'お気に入りから削除' : 'お気に入りに追加',
      onPressed: onPressed,
      isSelected: isFavorite,
      icon: const Icon(Icons.favorite_border),
      selectedIcon: Icon(
        Icons.favorite,
        color: Theme.of(context).colorScheme.error,
      ),
    );
  }
}
