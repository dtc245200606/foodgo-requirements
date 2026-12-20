"""AI Triage cho FoodGo (Bài 3b).

Với một issue mới:
  (a) phân loại: feature / use-case / bug / non-functional
  (b) gợi ý priority theo MoSCoW
  (c) gợi ý assignee dựa trên lịch sử: ai từng được giao nhiều issue cùng loại nhất
Có ANTHROPIC_API_KEY → gọi Claude. Không có → mô phỏng bằng luật từ khoá.

Chạy tay: ISSUE_NUMBER=5 python scripts/ai_triage.py
Chạy thử không cần GitHub:  python scripts/ai_triage.py --demo
"""
import collections
import json
import os
import subprocess
import sys

CATEGORIES = ["feature", "use-case", "bug", "non-functional"]
LABEL_OF = {"feature": "feature", "use-case": "use-case", "bug": "bug", "non-functional": "supplementary"}
PRIORITIES = ["must", "should", "could", "wont"]


def gh(*args):
    return subprocess.run(["gh", *args], check=True, capture_output=True, text=True).stdout


def assignee_history(limit=200):
    """Đếm số issue mỗi người đã được giao, theo từng loại label."""
    data = json.loads(gh("issue", "list", "--state", "all", "--limit", str(limit),
                         "--json", "labels,assignees"))
    stats = collections.defaultdict(collections.Counter)
    for it in data:
        labels = {l["name"] for l in it["labels"]}
        for cat, lab in LABEL_OF.items():
            if lab in labels:
                for a in it["assignees"]:
                    stats[cat][a["login"]] += 1
    return {cat: dict(c) for cat, c in stats.items()}


def classify_mock(title, body):
    text = f"{title} {body}".lower()
    if any(k in text for k in ["lỗi", "bug", "crash", "không hoạt động", "error", "fail"]):
        cat = "bug"
    elif any(k in text for k in ["giây", "hiệu năng", "bảo mật", "tls", "≤", "đồng thời", "performance"]):
        cat = "non-functional"
    elif any(k in text for k in ["là khách hàng", "là nhà hàng", "tôi muốn", "[uc", "user story"]):
        cat = "use-case"
    else:
        cat = "feature"
    pri = "must" if any(k in text for k in ["thanh toán", "crash", "bảo mật", "đặt hàng"]) else "should"
    return {"category": cat, "priority": pri, "reason": "Mô phỏng: suy ra từ từ khoá trong tiêu đề/nội dung."}


def classify_claude(title, body, history):
    import anthropic

    client = anthropic.Anthropic()
    schema = {
        "type": "object",
        "properties": {
            "category": {"type": "string", "enum": CATEGORIES},
            "priority": {"type": "string", "enum": PRIORITIES},
            "assignee": {"type": ["string", "null"]},
            "reason": {"type": "string"},
        },
        "required": ["category", "priority", "assignee", "reason"],
        "additionalProperties": False,
    }
    prompt = (
        "Bạn là kỹ sư yêu cầu của dự án FoodGo (ứng dụng đặt đồ ăn). Phân loại issue sau.\n"
        "category: feature (tính năng mới), use-case (user story/use case), bug (lỗi), "
        "non-functional (hiệu năng, bảo mật, khả dụng...).\n"
        "priority theo MoSCoW: must / should / could / wont.\n"
        "assignee: chọn login trong lịch sử phân công dưới đây, người đã xử lý nhiều issue cùng loại; "
        "null nếu không có ai phù hợp.\n"
        "reason: một câu tiếng Việt giải thích.\n\n"
        f"Lịch sử phân công (loại -> {{login: số issue}}): {json.dumps(history, ensure_ascii=False)}\n\n"
        f"<issue>\nTiêu đề: {title}\n\n{body}\n</issue>"
    )
    resp = client.beta.messages.create(
        model="claude-opus-5-5",
        max_tokens=1024,
        betas=["server-side-fallback-2026-07-01"],
        fallbacks="default",
        output_config={"effort": "low", "format": {"type": "json_schema", "schema": schema}},
        messages=[{"role": "user", "content": prompt}],
    )
    if resp.stop_reason == "refusal":
        raise RuntimeError("Claude từ chối yêu cầu")
    text = next(b.text for b in resp.content if b.type == "text")
    return json.loads(text)


def triage(title, body, history):
    if os.environ.get("ANTHROPIC_API_KEY"):
        try:
            result = classify_claude(title, body, history)
            result["engine"] = "Claude (claude-opus-5-5)"
            return result
        except Exception as e:  # lỗi mạng/khoá sai → vẫn chạy được bằng mô phỏng
            print(f"Gọi Claude lỗi ({e}); chuyển sang mô phỏng.", file=sys.stderr)
    result = classify_mock(title, body)
    top = collections.Counter(history.get(result["category"], {})).most_common(1)
    result["assignee"] = top[0][0] if top else None
    result["engine"] = "Mô phỏng (không có API key)"
    return result


def main():
    if "--demo" in sys.argv:
        samples = [
            ("[UC-06] Đánh giá món ăn", "Là khách hàng, tôi muốn chấm sao món ăn sau khi nhận."),
            ("Ứng dụng crash khi thanh toán bằng ví", "Bấm Thanh toán thì app bị đóng, lỗi 500."),
            ("Trang chủ tải trong ≤ 1,5 giây", "Hiệu năng: với 4G, trang chủ phải hiển thị trong 1,5 giây."),
        ]
        hist = {"bug": {"an-dev": 3}, "use-case": {"binh-ba": 5}, "non-functional": {"chi-qa": 2}}
        for t, b in samples:
            print(t, "->", json.dumps(triage(t, b, hist), ensure_ascii=False))
        return

    num = os.environ["ISSUE_NUMBER"]
    issue = json.loads(gh("issue", "view", num, "--json", "title,body"))
    result = triage(issue["title"], issue.get("body") or "", assignee_history())
    print(json.dumps(result, ensure_ascii=False, indent=2))

    gh("issue", "edit", num, "--add-label", LABEL_OF[result["category"]],
       "--add-label", f"priority: {result['priority']}", "--add-label", "ai-triaged")
    if result.get("assignee"):
        try:
            gh("issue", "edit", num, "--add-assignee", result["assignee"])
        except subprocess.CalledProcessError:
            print("Không gán được assignee (không phải collaborator).", file=sys.stderr)
    gh("issue", "comment", num, "--body",
       "🤖 **AI Triage**\n\n"
       f"| Mục | Gợi ý |\n|---|---|\n| Loại | `{result['category']}` |\n"
       f"| Priority | `{result['priority']}` |\n| Assignee | {('@' + result['assignee']) if result.get('assignee') else '–'} |\n"
       f"| Lý do | {result['reason']} |\n| Engine | {result['engine']} |")


if __name__ == "__main__":
    main()
