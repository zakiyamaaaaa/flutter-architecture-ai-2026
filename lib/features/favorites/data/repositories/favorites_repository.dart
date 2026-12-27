import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data_sources/favorites_data_source.dart';

/// お気に入り状態のSSOT（Single Source of Truth）。
///
/// 商品IDの集合のみを保持し、商品情報そのものは ProductRepository を正とする。
/// 変更時はリスナーへ通知し、データソースへ永続化する。
abstract interface class FavoritesRepository implements Listenable {
  /// 登録順を保持した、お気に入り商品IDの読み取り専用リスト。
  List<String> get productIds;

  bool isFavorite(String productId);

  /// 永続化済みのお気に入りを読み込む。
  Future<void> load();

  /// お気に入り状態を反転する。
  void toggle(String productId);

  /// お気に入り状態を設定する。
  void setFavorite(String productId, {required bool favorite});
}

class FavoritesRepositoryImpl extends ChangeNotifier
    implements FavoritesRepository {
  FavoritesRepositoryImpl(this._dataSource);

  final FavoritesDataSource _dataSource;

  /// 挿入順を保持する（LinkedHashSet）。
  final Set<String> _ids = <String>{};

  /// 保存処理を直列化し、古いスナップショットで上書きされないようにする。
  Future<void> _pendingSave = Future.value();

  @override
  List<String> get productIds => List.unmodifiable(_ids);

  @override
  bool isFavorite(String productId) => _ids.contains(productId);

  @override
  Future<void> load() async {
    final List<String> stored;
    try {
      stored = await _dataSource.load();
    } on Object catch (error) {
      debugPrint('お気に入りの読み込みに失敗しました: $error');
      return;
    }
    // 読み込み中に行われた変更を優先しつつ、保存済みの内容を復元する。
    final merged = {...stored, ..._ids};
    if (setEquals(merged, _ids)) return;
    _ids
      ..clear()
      ..addAll(merged);
    notifyListeners();
  }

  @override
  void toggle(String productId) =>
      setFavorite(productId, favorite: !isFavorite(productId));

  @override
  void setFavorite(String productId, {required bool favorite}) {
    final changed = favorite ? _ids.add(productId) : _ids.remove(productId);
    if (!changed) return;
    notifyListeners();
    _persist();
  }

  void _persist() {
    final snapshot = List<String>.of(_ids);
    _pendingSave = _pendingSave.then((_) async {
      try {
        await _dataSource.save(snapshot);
      } on Object catch (error) {
        debugPrint('お気に入りの保存に失敗しました: $error');
      }
    });
  }

  /// 保留中の保存処理の完了を待つ（主にテスト用）。
  @visibleForTesting
  Future<void> flush() => _pendingSave;
}
