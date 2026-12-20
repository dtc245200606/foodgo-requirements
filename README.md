# FoodGo – Requirements Management (RM)

Repository này là "kho yêu cầu" của nhóm RE cho ứng dụng đặt đồ ăn **FoodGo**.
Mỗi yêu cầu là một **GitHub Issue**, được phân loại bằng **Label**, liên kết bằng **task list**
và theo dõi trên **GitHub Project (Kanban 5 cột)**.

## 1. Mô hình phân cấp yêu cầu

```
NEED (Epic – nhu cầu stakeholder)
 └── FEAT (Feature – tính năng hệ thống)
      └── UC (Use case / User story)
           └── SUPL (Yêu cầu bổ sung – phi chức năng, FURPS+)  ← liên kết tới UC và FEAT
```

| Tiền tố | Loại | Label loại | Template |
|---|---|---|---|
| NEED-xx | Nhu cầu stakeholder (Epic) | `need` | NEED Epic |
| FEAT-xx | Tính năng | `feature` | Feature Request (FEAT) |
| UC-xx | Use case / User story | `use-case` | User Story (UC) |
| SUPL-xx | Yêu cầu bổ sung (phi chức năng) | `supplementary` | Supplementary (SUPL) |
| BUG | Lỗi phát hiện khi kiểm thử | `bug` | Bug Report |

## 2. Quy ước

- **Tiêu đề issue:** `[ID] Tên ngắn`, ví dụ `[UC-02] Thêm món vào giỏ và đặt hàng`.
- **Truy vết (traceability):** issue cha có *task list* liệt kê issue con (`- [ ] #12`);
  issue con ghi dòng `Parent: #n` (UC ghi `FEAT: #n`). Workflow *Check Traceability* kiểm tra hằng tuần.
- **Ưu tiên (MoSCoW):** `priority: must`, `priority: should`, `priority: could`, `priority: wont`.
- **Trạng thái:** `status: draft` → `status: analyzing` → `status: approved` → `status: in-progress` → `status: done`
  (trùng với 5 cột Kanban).
- **FURPS+:** `furps: functionality`, `furps: usability`, `furps: reliability`, `furps: performance`,
  `furps: supportability`, `furps: plus` (ràng buộc thiết kế, bảo mật, pháp lý...).

## 3. Cấu trúc thư mục

```
.github/
  ISSUE_TEMPLATE/      5 mẫu issue (FEAT, UC, Bug + NEED, SUPL)
  workflows/
    check-traceability.yml   Bài 1g – phát hiện UC không liên kết FEAT (mỗi tuần)
    ci-pipeline.yml          Bài 3 – CI, cập nhật issue / tạo bug tự động
    ai-triage.yml            Bài 3 – AI phân loại issue mới
scripts/
  setup-labels.sh      tạo bộ label
  create-issues.sh     tạo 14 issue mẫu và liên kết task list
  setup-project.sh     tạo Project Kanban và thêm issue vào board
  ai_triage.py         script AI (Anthropic API hoặc mô phỏng)
src/, tests/           mã nguồn mẫu để CI có test chạy
```

## 4. Bảng theo dõi

Project **FoodGo RM Board** (Kanban): `Backlog` · `Analyzing` · `Approved` · `In Progress` · `Done`.
