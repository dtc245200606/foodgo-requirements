#!/usr/bin/env bash
# Tạo GitHub Project "FoodGo RM Board" và thêm toàn bộ issue của repo vào board.
# Cần: gh auth refresh -s project
# Dùng: bash scripts/setup-project.sh <owner>   (owner = tên tài khoản hoặc tổ chức)
set -euo pipefail
OWNER=${1:?Nhập owner, ví dụ: bash scripts/setup-project.sh my-user}
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
NUM=$(gh project create --owner "$OWNER" --title "FoodGo RM Board" --format json -q .number)
echo "Đã tạo project số $NUM"
gh project link "$NUM" --owner "$OWNER" --repo "$REPO" || true
for url in $(gh issue list --repo "$REPO" --state all --limit 200 --json url -q '.[].url'); do
  gh project item-add "$NUM" --owner "$OWNER" --url "$url" >/dev/null && echo "  + $url"
done
echo "Mở project trên web để đổi tên các option của trường Status thành 5 cột:"
echo "  Backlog, Analyzing, Approved, In Progress, Done"
