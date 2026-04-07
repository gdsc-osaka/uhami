#!/bin/bash
# uhami 開発環境初期化スクリプト
# 用途: セッション開始時に環境をクリーンな状態に復元する

set -e

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$REPO_ROOT"

echo "=== uhami 開発環境初期化 ==="

# 1. サブモジュール更新
echo "[1/5] サブモジュール更新..."
git submodule update --init --recursive

# 2. Docker Compose 起動
echo "[2/5] Docker Compose 起動..."
docker compose -f compose.dev.yaml up -d --build

# 3. バックエンドのヘルスチェック（マイグレーションはcompose.dev.yamlのcommandで自動実行）
echo "[3/5] バックエンド起動待ち..."
for i in $(seq 1 30); do
  if curl -s http://localhost:8000/v1/ > /dev/null 2>&1; then
    echo "  バックエンド起動完了"
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "  警告: バックエンドが30秒以内に応答しませんでした"
    echo "  docker compose -f compose.dev.yaml logs backend で確認してください"
  fi
  sleep 1
done

# 4. フロントエンドのヘルスチェック
echo "[4/5] フロントエンド起動待ち..."
for i in $(seq 1 30); do
  if curl -s http://localhost:3000 > /dev/null 2>&1; then
    echo "  フロントエンド起動完了"
    break
  fi
  if [ "$i" -eq 30 ]; then
    echo "  警告: フロントエンドが30秒以内に応答しませんでした"
    echo "  docker compose -f compose.dev.yaml logs app で確認してください"
  fi
  sleep 1
done

# 5. 状態表示
echo "[5/5] 状態確認..."
echo ""
echo "--- サービス状態 ---"
docker compose -f compose.dev.yaml ps
echo ""
echo "--- Git 状態 ---"
echo "Master: $(git branch --show-current)"
echo "Backend: $(cd backend && git branch --show-current)"
echo "Frontend: $(cd frontend && git branch --show-current)"
echo ""
echo "=== 初期化完了 ==="
echo "  フロントエンド: http://localhost:3000"
echo "  バックエンド:   http://localhost:8000"
