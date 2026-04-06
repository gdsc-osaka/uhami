# Uhami

大学編入試験過去問解答プラットフォーム

## リポジトリ構成

| ディレクトリ | 内容 | リポジトリ |
|-------------|------|-----------|
| `frontend/` | React + TypeScript + Vite | [gdsc-osaka/uhami-front](https://github.com/gdsc-osaka/uhami-front) |
| `backend/` | Django REST Framework API | [gdsc-osaka/kosen-uhami](https://github.com/gdsc-osaka/kosen-uhami) |
| `docs/legal/` | 利用規約・特商法表示等 | (このリポジトリ) |

## セットアップ

```bash
# クローン（サブモジュール含む）
git clone --recursive git@github.com:gdsc-osaka/uhami.git
cd uhami

# 既にクローン済みの場合
git submodule update --init --recursive
```

## 開発環境の起動

```bash
# フロントエンド + バックエンド統合起動
docker compose -f compose.dev.yaml up -d
```

- フロントエンド: http://localhost:3000
- バックエンド API: http://localhost:8000

各サービスの詳細は `frontend/README.md`、`backend/README.md` を参照。
