---
paths:
  - "lib/**/*.dart"
  - "test/**/*.dart"
---

# Flutter Architecture & Development Guidelines

Flutter公式推奨のレイヤードアーキテクチャおよび設計原則に厳密に従って開発すること。

## 1. ディレクトリ構成

すべての機能コードは `lib/features/<feature_name>/` 配下に配置し、共通モデルやDI設定は `lib/core/` に配置する。

```text
lib/
├── core/
│   ├── models/          # 複数機能で共有する不変（Immutable）データモデル
│   └── di/              # 依存性の注入（DI）コンテナ・プロバイダ定義
└── features/
    └── <feature_name>/
        ├── data/
        │   ├── data_sources/   # モックAPIやストレージなどの生データ取得
        │   └── repositories/   # データの加工・キャッシュ・SSOTを担うRepository
        ├── domain/             # 複雑なビジネスロジック・計算ルール（純粋なDartクラス）
        └── presentation/
            ├── view_models/    # 画面状態（State）の保持とUIイベント処理
            └── views/          # 描画のみを行う純粋なWidget（ビジネスロジック禁止）
```

## 2. 厳守すべき設計原則

1. **関心の分離（Separation of Concerns）**
   - **Views（Widget）:** UI描画とユーザー操作の受付のみを行う。計算ロジックやAPI呼び出しを直接記述しない。
   - **Domain:** 割引計算やバリデーションなどの純粋なビジネスロジックは、Flutter SDKに依存しない純粋なDartクラスとして切り出す。
   - **Data:** データの取得・保存・メモリキャッシュのみを担当する。

2. **単一方向のデータフロー（Unidirectional Data Flow）**
   - **データの流れ:** `DataSource` → `Repository` → `ViewModel` → `View` の一方向のみ。
   - **イベントの流れ:** `View` → `ViewModel` → `Domain / Repository` の向きで呼び出す。
   - `View` から `Repository` や `DataSource` を直接呼び出すことは禁止。

3. **SSOT（Single Source of Truth）**
   - 共有データ（商品リスト、在庫数、カートの中身、お気に入り状態）の「正」は単一の `Repository` 内に一元管理する。
   - 複数の `ViewModel` が独自にデータコピーを保持して同期ズレを起こす設計は禁止。

4. **テスト容易性と疎結合（Testability & DI）**
   - `ViewModel` は `Repository` の抽象クラスまたはモック差し替え可能な依存性をコンストラクタ等で受け取る形にする。
   - `Domain` 層および `ViewModel` 層は、Widgetを描画せずに `flutter test` で単体テストが実行できる構造にする。

## 3. 検証・テスト方針

- 実装完了後は必ず `dart analyze` を実行し、警告・エラーをゼロにする。
- テスト作成時は UIテスト（`testWidgets`）に頼らず、ビジネスロジック（`domain`）と状態遷移（`view_models` / `repositories`）に対する高速な単体テスト（`test`）を記述する。

