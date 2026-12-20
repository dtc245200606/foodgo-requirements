#!/usr/bin/env bash
# Tạo bộ label cho FoodGo. Chạy trong thư mục repo: bash scripts/setup-labels.sh
set -euo pipefail
L() { gh label create "$1" --color "$2" --description "$3" --force; }

# Loại yêu cầu
L "need"           "5319e7" "NEED – nhu cầu stakeholder"
L "epic"           "3e1f8a" "Epic"
L "feature"        "1d76db" "FEAT – tính năng"
L "use-case"       "0e8a16" "UC – use case / user story"
L "supplementary"  "fbca04" "SUPL – yêu cầu phi chức năng"
L "bug"            "d73a4a" "Lỗi"
# NEED (stakeholder nguồn)
L "need: customer"   "c5def5" "Nhu cầu của khách hàng"
L "need: restaurant" "c5def5" "Nhu cầu của nhà hàng"
# Ưu tiên (MoSCoW)
L "priority: must"   "b60205" "Must have"
L "priority: should" "d93f0b" "Should have"
L "priority: could"  "fef2c0" "Could have"
L "priority: wont"   "ededed" "Won't have (lần này)"
# Trạng thái (khớp 5 cột Kanban)
L "status: draft"       "ffffff" "Mới tạo"
L "status: analyzing"   "bfdadc" "Đang phân tích"
L "status: approved"    "0e8a16" "Đã duyệt"
L "status: in-progress" "1d76db" "Đang hiện thực"
L "status: done"        "5319e7" "Hoàn tất"
# FURPS+
L "furps: functionality"  "e4e669" "F – Chức năng"
L "furps: usability"      "e4e669" "U – Khả dụng"
L "furps: reliability"    "e4e669" "R – Tin cậy"
L "furps: performance"    "e4e669" "P – Hiệu năng"
L "furps: supportability" "e4e669" "S – Hỗ trợ / bảo trì"
L "furps: plus"           "e4e669" "+ Ràng buộc thiết kế, bảo mật, pháp lý"
# Dùng cho Bài 3
L "ai-triaged"  "c2e0c6" "Đã được AI phân loại"
L "non-functional" "fbca04" "AI phân loại: phi chức năng"
echo "Xong: đã tạo labels."
