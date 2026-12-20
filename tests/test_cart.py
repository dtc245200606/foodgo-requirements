import pytest
from foodgo.cart import Cart


def test_total():
    c = Cart()
    c.add("Phở bò", 50000, 2)
    c.add("Trà đá", 5000)
    assert c.total() == 105000


def test_checkout_status():  # UC-02: đơn mới ở trạng thái "Chờ xác nhận"
    c = Cart()
    c.add("Cơm tấm", 40000)
    assert c.checkout()["status"] == "Chờ xác nhận"


def test_empty_cart_rejected():
    with pytest.raises(ValueError):
        Cart().checkout()
