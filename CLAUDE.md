# uhami — ハーネス構成

編入試験過去問解答プラットフォーム。マスターリポジトリにfrontend/backendサブモジュールを持つ。

## リポジトリ構造

```
uhami/                          ← マスターリポ（このファイルがある場所）
├── feature_list.json           ← 機能リスト（自律開発の単位）
├── claude-progress.txt         ← セッション間の進捗・申し送り
├── init.sh                     ← 環境復元スクリプト
├── compose.dev.yaml            ← Docker統合開発環境
├── frontend/                   ← サブモジュール (gdsc-osaka/uhami-front)
│   ├── CLAUDE.md              ← フロントエンド規約（必ず参照）
│   └── .claude/settings.json  ← hooks設定
└── backend/                    ← サブモジュール (gdsc-osaka/kosen-uhami)
    ├── .claude/CLAUDE.md      ← バックエンド規約（必ず参照）
    └── docs/                  ← API仕様書・開発計画
```

## セッション種別

セッションは2種類ある。1セッション内で両方を混ぜない。

### 実装セッション

```
1. claude-progress.txt を読む → 前セッションの申し送りを確認
2. feature_list.json を読む → depends_on が全て passes:true かつマージ済みの機能から次を選択
3. 該当機能の仕様を確認（backend/docs/ 配下）
4. ブランチ作成（後述のブランチ運用を参照）
5. Backend 実装 → pytest 通過
6. Frontend 実装 → vitest 通過
7. 全テスト通過を確認
8. git commit（機能ごとに意味のあるメッセージ）
9. feature_list.json の status を "implemented" に更新
10. claude-progress.txt に作業内容・次セッションへの申し送りを記録
11. クリーン状態で終了（ビルド通る、テスト通る、未コミットの変更なし）
```

### 評価セッション

```
1. claude-progress.txt を読む
2. init.sh で環境起動・ヘルスチェック
3. Claude in Chrome で直近の実装をブラウザ検証
   - 正常系の操作フロー確認
   - エラー時の表示確認
   - レスポンシブ / UI崩れ確認
4. 問題なし → feature_list.json の tested:true, passes:true に更新
5. 問題あり → feature_list.json に問題の詳細をメモ、次の実装セッションで修正
6. passes:true の機能が揃ったら PR 作成
7. claude-progress.txt に評価結果を記録
```

## ブランチ運用

### 基本ルール

- Backend ベースブランチ: `main`
- Frontend ベースブランチ: `develop`
- 命名規則: `feature/{name}` / `fix/{name}`（既存プロジェクトの慣例に従う）
- 1機能でbackend/frontend両方に変更がある場合、同名ブランチを両リポジトリに作成

### 依存がある機能の積み上げ

依存関係がある機能は前のブランチから切る:

```
main ← feature/admin-phase1 ← feature/admin-phase2 ← feature/admin-phase5
```

独立した機能は main/develop から直接切る:

```
main ← feature/admin-stats    （Phase 3、独立）
main ← feature/admin-reports  （Phase 4、独立）
```

### PRとマージ

- PRは機能ごとに作成（差分を小さく保つ）
- 積み上げの場合: 各PRのベースは前のブランチ
- レビューは機能ごと、マージは最後のブランチ→mainで一括
- PRレビューはrockが /uhami-pr-review で実施（ハーネス外）

### ブランチ操作の手順

```bash
# Backend でブランチ作成
cd backend
git fetch origin
git checkout -b feature/xxx origin/main

# Frontend でブランチ作成
cd frontend
git fetch origin
git checkout -b feature/xxx origin/develop

# 依存ブランチから切る場合
cd backend
git checkout -b feature/admin-phase2 feature/admin-phase1
```

## テスト規約

### Backend (pytest)

- テストファイル: `backend/api/tests/test_{app名}.py`
- フィクスチャ: `backend/api/tests/conftest.py` の既存フィクスチャを使う
- マーカー: pytest.ini に定義されている慣例に従う（スネークケース、日本語コメント）
- 関数名: `test_{操作}_{条件}`

各APIエンドポイントに対して以下を必ずテスト:
- 正常系（期待するレスポンス）
- 認証（未認証でのアクセス拒否）
- 権限（他ユーザーのリソースへのアクセス制御）
- バリデーション（不正入力のエラーレスポンス）
- 境界値（空リスト、存在しないID）

### Frontend (vitest)

- テストファイル: `frontend/src/__tests__/`
- MSWハンドラー: `frontend/src/mocks/handlers.ts` にモック追加
- MSWモック作成時は必ず curl で実APIレスポンスを確認してから書く（推測で書かない）

各ページ/コンポーネントに対して以下をテスト:
- レンダリング（正常にマウントされるか）
- データ表示（APIレスポンスが正しく反映されるか）
- ユーザー操作（ボタンクリック、フォーム送信）
- エラー状態（APIエラー時の表示）

### テスト実行

```bash
# Backend（Docker内）
docker compose -f compose.dev.yaml exec backend bash -c "cd /work/api && python -m pytest --tb=short -q"

# Frontend（Docker内）
docker compose -f compose.dev.yaml exec app npx vitest run

# カバレッジ付き
docker compose -f compose.dev.yaml exec backend bash -c "cd /work/api && python -m pytest --cov=. --cov-report=term-missing"
docker compose -f compose.dev.yaml exec app npx vitest run --coverage
```

## 品質ゲート

コミット前に以下がすべて通ること:

| チェック | Backend | Frontend |
|---------|---------|----------|
| 型チェック | — | `tsc --noEmit` |
| Lint | pylint | eslint |
| テスト | pytest | vitest |
| カバレッジ | 閾値以上 | 閾値以上 |

## コーディング規約

### Backend
`backend/docs/coding-conventions.md` を参照。特に重要:
- エラーレスポンス: `{"detail": "..."}` または `{"field": ["..."]}` 形式
- URLパス: `/v1/` プレフィックス、ケバブケース、末尾スラッシュ
- エラーメッセージ: 日本語
- 認証不要API: `permission_classes = [AllowAny]` と `authentication_classes = []` を対で指定

### Frontend
`frontend/CLAUDE.md` を参照。特に重要:
- API通信: `src/lib/apiClient.ts` のメソッドを使う
- 型定義: `src/types/` に定義、バックエンド変更時は `npm run generate-api-types` で再生成
- Windows上で直接 `npm run dev` は動かない（Docker経由）

## 参照ファイル

| 情報 | ファイル |
|------|---------|
| API仕様一覧 | `backend/API_SPECIFICATIONS.md` |
| 管理者API計画 | `backend/docs/admin-api-development-plan.md` |
| AI機能計画 | `backend/docs/ai-agent-development-plan.md` |
| フロントエンド計画 | `frontend/docs/frontend-development-plan.md` |
| コーディング規約 | `backend/docs/coding-conventions.md` |
| バックエンド開発環境 | `backend/.claude/CLAUDE.md` |
| フロントエンド開発環境 | `frontend/CLAUDE.md` |
