#!/usr/bin/env bash
# Chạy MỘT LẦN bởi nhóm trưởng, sau khi repo đã được đẩy lên GitHub.
# Cần GitHub CLI (gh) đã đăng nhập: gh auth login
# Cách dùng: bash scripts/setup-github.sh <chủ-repo>/RiskScoringAPI
set -uo pipefail

REPO="${1:-}"
if [ -z "$REPO" ]; then
  echo "Cách dùng: bash scripts/setup-github.sh <chủ-repo>/RiskScoringAPI"
  exit 1
fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "Tạo Milestone Tuần 1 đến Tuần 12..."
for n in $(seq 1 12); do
  gh api "repos/$REPO/milestones" -f title="Tuần $n" >/dev/null 2>&1 \
    && echo "  Tuần $n: đã tạo" || echo "  Tuần $n: bỏ qua (có thể đã tồn tại)"
done

echo "Tạo nhãn..."
gh label create backend  --repo "$REPO" --color 1d76db --description "Lambda, DynamoDB, API" --force
gh label create frontend --repo "$REPO" --color 0e8a16 --description "App ngân hàng mô phỏng, trang admin" --force
gh label create docs     --repo "$REPO" --color fbca04 --description "Tài liệu, sơ đồ" --force
gh label create bug      --repo "$REPO" --color d73a4a --description "Lỗi" --force

echo "Tạo Issue rà soát an toàn repo Public (Milestone Tuần 12)..."
gh issue create --repo "$REPO" \
  --title "Rà soát an toàn repo Public trước hạn nộp" \
  --body-file "$ROOT/docs/setup/issue-chuyen-public.md" \
  --milestone "Tuần 12" \
  --label docs

echo "Xong."
