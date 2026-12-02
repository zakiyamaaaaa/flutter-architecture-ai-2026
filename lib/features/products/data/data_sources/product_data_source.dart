/// 商品の生データ（APIレスポンス相当のJSON）を取得するデータソース。
abstract interface class ProductDataSource {
  Future<List<Map<String, Object?>>> fetchProducts();
}

/// 一定時間の遅延後にダミーデータを返すモックAPI。
class MockProductDataSource implements ProductDataSource {
  const MockProductDataSource({this.delay = const Duration(seconds: 1)});

  final Duration delay;

  @override
  Future<List<Map<String, Object?>>> fetchProducts() async {
    await Future<void>.delayed(delay);
    return _dummyProducts
        .map((json) => Map<String, Object?>.of(json))
        .toList(growable: false);
  }

  static const List<Map<String, Object?>> _dummyProducts = [
    {
      'id': 'p001',
      'name': 'ワイヤレスイヤホン',
      'price': 12800,
      'category': 'electronics',
      'stock': 15,
      'description': 'ノイズキャンセリング対応の完全ワイヤレスイヤホン。',
    },
    {
      'id': 'p002',
      'name': '電気ケトル 1.0L',
      'price': 3980,
      'category': 'electronics',
      'stock': 8,
      'description': '約3分でお湯が沸く、空焚き防止機能付きケトル。',
    },
    {
      'id': 'p003',
      'name': 'モバイルバッテリー 10000mAh',
      'price': 4580,
      'category': 'electronics',
      'stock': 3,
      'description': 'スマートフォンを約2回充電できる大容量バッテリー。',
    },
    {
      'id': 'p004',
      'name': 'LEDデスクライト',
      'price': 6200,
      'category': 'electronics',
      'stock': 0,
      'description': '調光・調色が可能な目に優しいデスクライト。',
    },
    {
      'id': 'p005',
      'name': '有機コーヒー豆 200g',
      'price': 1580,
      'category': 'food',
      'stock': 30,
      'description': '中深煎りの有機栽培アラビカ豆。',
    },
    {
      'id': 'p006',
      'name': '国産はちみつ 300g',
      'price': 2200,
      'category': 'food',
      'stock': 12,
      'description': '国産百花蜜100%の純粋はちみつ。',
    },
    {
      'id': 'p007',
      'name': 'ミックスナッツ 500g',
      'price': 1280,
      'category': 'food',
      'stock': 25,
      'description': '素焼き・無塩の4種ミックスナッツ。',
    },
    {
      'id': 'p008',
      'name': 'はじめてのFlutter',
      'price': 3300,
      'category': 'books',
      'stock': 5,
      'description': 'Flutterでのアプリ開発を基礎から学べる入門書。',
    },
    {
      'id': 'p009',
      'name': 'リーダブルなコード設計',
      'price': 2640,
      'category': 'books',
      'stock': 10,
      'description': '読みやすく保守しやすいコードを書くための実践ガイド。',
    },
    {
      'id': 'p010',
      'name': '世界の料理レシピ100',
      'price': 1980,
      'category': 'books',
      'stock': 7,
      'description': '家庭で作れる世界各国の料理を100品紹介。',
    },
  ];
}
