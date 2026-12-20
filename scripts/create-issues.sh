#!/usr/bin/env bash
# Tạo 14 issue mẫu (2 NEED, 4 FEAT, 5 UC, 3 SUPL) và liên kết NEED → FEAT → UC bằng task list.
# Thứ tự tạo: NEED → FEAT → UC → SUPL, sau đó sửa body của cha để thêm task list con.
set -euo pipefail
mk() { # $1=title $2=labels $3=body  -> in ra số issue
  gh issue create --title "$1" --label "$2" --body "$3" | sed 's#.*/##'
}

N1=$(mk "[NEED-01] Khách hàng đặt món nhanh, tiện lợi" "need,epic,need: customer,priority: must,status: approved" \
"**NEED ID:** NEED-01
**Stakeholder:** Khách hàng
Khách hàng muốn tìm, đặt và thanh toán món ăn trong vài phút trên điện thoại.")
N2=$(mk "[NEED-02] Nhà hàng xử lý đơn hiệu quả" "need,epic,need: restaurant,priority: must,status: approved" \
"**NEED ID:** NEED-02
**Stakeholder:** Nhà hàng
Nhà hàng muốn nhận, xác nhận và theo dõi đơn hàng mà không phải gọi điện.")

F1=$(mk "[FEAT-01] Tìm kiếm và duyệt thực đơn" "feature,priority: must,status: approved,furps: functionality" "**FEAT ID:** FEAT-01
Parent: #$N1
**Kano:** Must-be")
F2=$(mk "[FEAT-02] Giỏ hàng và đặt món" "feature,priority: must,status: approved,furps: functionality" "**FEAT ID:** FEAT-02
Parent: #$N1
**Kano:** Must-be")
F3=$(mk "[FEAT-03] Thanh toán trực tuyến" "feature,priority: should,status: analyzing,furps: functionality" "**FEAT ID:** FEAT-03
Parent: #$N1
**Kano:** Performance")
F4=$(mk "[FEAT-04] Quản lý đơn hàng cho nhà hàng" "feature,priority: must,status: analyzing,furps: functionality" "**FEAT ID:** FEAT-04
Parent: #$N2
**Kano:** Must-be")

uc() { mk "$1" "use-case,$2,furps: functionality" "**UC ID:** $3
FEAT: #$4

**User story:** $5

**Tiêu chí chấp nhận:**
- $6"; }
U1=$(uc "[UC-01] Tìm món theo tên hoặc danh mục" "priority: must,status: approved" UC-01 $F1 \
  "Là khách hàng, tôi muốn tìm món theo tên hoặc danh mục để chọn nhanh." \
  "Given thực đơn có món 'Phở bò' When tôi gõ 'phở' Then danh sách hiện 'Phở bò'.")
U2=$(uc "[UC-02] Thêm món vào giỏ và đặt hàng" "priority: must,status: approved" UC-02 $F2 \
  "Là khách hàng, tôi muốn thêm món vào giỏ và đặt hàng để nhận đồ ăn." \
  "Given giỏ có 2 món When tôi bấm Đặt hàng Then đơn được tạo với trạng thái 'Chờ xác nhận'.")
U3=$(uc "[UC-03] Thanh toán bằng ví điện tử" "priority: should,status: analyzing" UC-03 $F3 \
  "Là khách hàng, tôi muốn trả tiền bằng ví điện tử để không cần tiền mặt." \
  "Given đơn hợp lệ When thanh toán ví thành công Then đơn chuyển 'Đã thanh toán'.")
U4=$(uc "[UC-04] Nhà hàng xác nhận hoặc từ chối đơn" "priority: must,status: analyzing" UC-04 $F4 \
  "Là nhà hàng, tôi muốn xác nhận hoặc từ chối đơn để chủ động bếp." \
  "Given có đơn mới When nhà hàng bấm Từ chối Then khách nhận thông báo trong ≤ 10 giây.")
U5=$(uc "[UC-05] Khách theo dõi trạng thái đơn" "priority: could,status: draft" UC-05 $F4 \
  "Là khách hàng, tôi muốn xem trạng thái đơn theo thời gian thực để biết khi nào nhận món." \
  "Given đơn đã xác nhận When nhà hàng đổi trạng thái Then màn hình khách cập nhật.")

mk "[SUPL-01] Tìm kiếm trả kết quả ≤ 2 giây" "supplementary,priority: must,status: analyzing,furps: performance" \
"**SUPL ID:** SUPL-01 · **FURPS+:** Performance
UC: #$U1, FEAT: #$F1
Hệ thống phải trả kết quả tìm kiếm trong ≤ 2 giây (p95) với 1.000 người dùng đồng thời." >/dev/null
mk "[SUPL-02] Thanh toán mã hoá TLS 1.2+, không lưu số thẻ" "supplementary,priority: must,status: analyzing,furps: plus" \
"**SUPL ID:** SUPL-02 · **FURPS+:** + (Security)
UC: #$U3, FEAT: #$F3
Mọi giao dịch thanh toán dùng TLS 1.2 trở lên; hệ thống không lưu số thẻ đầy đủ." >/dev/null
mk "[SUPL-03] Đặt món hoàn tất trong ≤ 3 bước" "supplementary,priority: should,status: draft,furps: usability" \
"**SUPL ID:** SUPL-03 · **FURPS+:** Usability
UC: #$U2, FEAT: #$F2
Người dùng mới hoàn tất đặt món từ giỏ hàng trong ≤ 3 màn hình." >/dev/null

# Thêm task list vào issue cha (NEED → FEAT, FEAT → UC)
addtl() { local n=$1; shift; local body; body=$(gh issue view "$n" --json body -q .body)
  local list=$'\n\n**Issue con:**'; for c in "$@"; do list+=$'\n'"- [ ] #$c"; done
  gh issue edit "$n" --body "$body$list" >/dev/null; }
addtl $N1 $F1 $F2 $F3
addtl $N2 $F4
addtl $F1 $U1
addtl $F2 $U2
addtl $F3 $U3
addtl $F4 $U4 $U5
echo "Xong: NEED #$N1 #$N2 | FEAT #$F1-#$F4 | UC #$U1-#$U5 | SUPL đã tạo."
