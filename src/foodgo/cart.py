"""Giỏ hàng FoodGo – mã nguồn mẫu để pipeline CI có test chạy (hiện thực UC-02)."""


class Cart:
    def __init__(self):
        self.items = {}  # tên món -> (đơn giá, số lượng)

    def add(self, name: str, price: int, qty: int = 1) -> None:
        if qty <= 0 or price < 0:
            raise ValueError("Số lượng phải > 0 và giá không âm")
        _, old = self.items.get(name, (price, 0))
        self.items[name] = (price, old + qty)

    def total(self) -> int:
        return sum(p * q for p, q in self.items.values())

    def checkout(self) -> dict:
        if not self.items:
            raise ValueError("Giỏ hàng trống")
        return {"status": "Chờ xác nhận", "total": self.total()}
