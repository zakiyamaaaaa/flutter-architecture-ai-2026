import 'package:shared_preferences/shared_preferences.dart';

/// お気に入り商品IDの永続化を担うデータソース。
abstract interface class FavoritesDataSource {
  /// 保存済みのお気に入り商品ID（登録順）を読み込む。未保存なら空リスト。
  Future<List<String>> load();

  /// お気に入り商品ID（登録順）を保存する。
  Future<void> save(List<String> productIds);
}

/// SharedPreferences（端末ローカルストレージ）に保存する実装。
class SharedPreferencesFavoritesDataSource implements FavoritesDataSource {
  SharedPreferencesFavoritesDataSource({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const storageKey = 'favorite_product_ids';

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<String>> load() async {
    return await _preferences.getStringList(storageKey) ?? const [];
  }

  @override
  Future<void> save(List<String> productIds) {
    return _preferences.setStringList(storageKey, productIds);
  }
}

/// メモリ上に保持する実装（テスト・モック用）。
class InMemoryFavoritesDataSource implements FavoritesDataSource {
  InMemoryFavoritesDataSource([List<String> initial = const []])
    : _stored = [...initial];

  List<String> _stored;

  @override
  Future<List<String>> load() async => [..._stored];

  @override
  Future<void> save(List<String> productIds) async {
    _stored = [...productIds];
  }
}
