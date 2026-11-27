# ============================================
#  باجی کالکشن - اپ فروشگاه لباس زنانه
#  نسخه نهایی و کامل
#  اجرا: python main.py
# ============================================

from kivy.app import App
from kivy.uix.screenmanager import ScreenManager, Screen
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.gridlayout import GridLayout
from kivy.uix.scrollview import ScrollView
from kivy.uix.button import Button
from kivy.uix.label import Label
from kivy.uix.textinput import TextInput
from kivy.uix.popup import Popup
from kivy.uix.spinner import Spinner
from kivy.core.window import Window
from kivy.utils import get_color_from_hex
import json
import os
import uuid
from datetime import datetime

# ---------- تنظیمات ----------
FONT = "Vazirmatn-Regular.ttf"

COLORS = {
    "primary": get_color_from_hex("#E91E63"),
    "dark": get_color_from_hex("#880E4F"),
    "light": get_color_from_hex("#FCE4EC"),
    "white": get_color_from_hex("#FFFFFF"),
    "gray": get_color_from_hex("#757575"),
    "gold": get_color_from_hex("#FFD700"),
}

# ---------- محصولات ----------
PRODUCTS = [
    {"id": 1, "name": "پیراهن مجلسی", "price": 850000, "size": "S,M,L",
     "desc": "پیراهن مجلسی شیک با پارچه حریر", "cat": "مجلسی"},
    {"id": 2, "name": "مانتو اداری", "price": 1200000, "size": "M,L,XL",
     "desc": "مانتو رسمی با دوخت حرفه ای", "cat": "اداری"},
    {"id": 3, "name": "شال و روسری", "price": 250000, "size": "یک سایز",
     "desc": "شال نخی با طرح های خاص", "cat": "اکسسوری"},
    {"id": 4, "name": "دامن بلند", "price": 650000, "size": "S,M,L",
     "desc": "دامن بلند با پارچه نخی", "cat": "تابستانی"},
    {"id": 5, "name": "بلوز تابستانی", "price": 450000, "size": "S,M,L,XL",
     "desc": "بلوز خنک با پارچه لینن", "cat": "تابستانی"},
    {"id": 6, "name": "کت و شلوار زنانه", "price": 2500000, "size": "M,L",
     "desc": "کت و شلوار مجلسی لوکس", "cat": "مجلسی"},
]

cart = []  # سبد خرید

# ---------- مدیریت سفارش ها ----------
ORDERS_FILE = "orders.json"

def save_order(order_data):
    orders = load_orders()
    orders.append(order_data)
    with open(ORDERS_FILE, "w", encoding="utf-8") as f:
        json.dump(orders, f, ensure_ascii=False, indent=2)

def load_orders():
    if os.path.exists(ORDERS_FILE):
        with open(ORDERS_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    return []

def generate_order_id():
    return f"BAJI-{uuid.uuid4().hex[:8].upper()}"

# ---------- اتصال اسنپ پی ----------
# برای پرداخت واقعی، این دو مقدار را از پنل اسنپ پی پر کن
SNAP_PAY_API_KEY = "YOUR_SNAP_PAY_API_KEY"
SNAP_PAY_MERCHANT_ID = "YOUR_MERCHANT_ID"
SNAP_PAY_BASE = "https://sandbox.snappay.ir"  # حالت تست

def create_snap_pay_payment(amount, order_id, callback_url, phone):
    """ایجاد لینک پرداخت اسنپ پی"""
    try:
        import requests
        headers = {
            "Authorization": f"Bearer {SNAP_PAY_API_KEY}",
            "Content-Type": "application/json"
        }
        payload = {
            "amount": amount,
            "order_id": order_id,
            "callback_url": callback_url,
            "phone": phone,
            "description": "سفارش باجی کالکشن"
        }
        response = requests.post(
            f"{SNAP_PAY_BASE}/v1/payment",
            json=payload, headers=headers, timeout=15
        )
        if response.status_code == 200:
            return response.json().get("payment_url")
        return None
    except Exception:
        return None

# ============================================
#  صفحه ها
# ============================================

class HomeScreen(Screen):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        layout = BoxLayout(orientation="vertical", padding=20, spacing=15)
        layout.add_widget(Label(
            text="باجی کالکشن", font_name=FONT,
            font_size=40, bold=True, color=COLORS["primary"]
        ))
        layout.add_widget(Label(
            text="لباس های زنانه شیک و باکیفیت\nبا پرداخت آنلاین اسنپ پی",
            font_name=FONT, font_size=18, color=COLORS["gray"]
        ))
        btn_shop = Button(
            text="مشاهده محصولات", font_name=FONT,
            background_color=COLORS["primary"], size_hint=(1, 0.15)
        )
        btn_shop.bind(on_press=lambda x: setattr(self.manager, "current", "shop"))
        btn_cart = Button(
            text="سبد خرید", font_name=FONT,
            background_color=COLORS["dark"], size_hint=(1, 0.15)
        )
        btn_cart.bind(on_press=lambda x: setattr(self.manager, "current", "cart"))
        btn_track = Button(
            text="پیگیری سفارش", font_name=FONT,
            background_color=COLORS["gray"], size_hint=(1, 0.15)
        )
        btn_track.bind(on_press=lambda x: setattr(self.manager, "current", "track"))
        layout.add_widget(btn_shop)
        layout.add_widget(btn_cart)
        layout.add_widget(btn_track)
        self.add_widget(layout)


class ShopScreen(Screen):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        layout = BoxLayout(orientation="vertical")
        layout.add_widget(Label(
            text="محصولات باجی کالکشن",
            font_name=FONT, font_size=24, color=COLORS["primary"], size_hint=(1, 0.1)
        ))
        scroll = ScrollView()
        grid = GridLayout(cols=2, spacing=10, padding=10, size_hint_y=None)
        grid.bind(minimum_height=grid.setter("height"))
        for p in PRODUCTS:
            card = BoxLayout(orientation="vertical", spacing=5, size_hint_y=None, height=180)
            card.add_widget(Label(
                text=p["name"], font_name=FONT, font_size=16, bold=True
            ))
            card.add_widget(Label(
                text=f"{p['price']:,} تومان", font_name=FONT, color=COLORS["primary"]
            ))
            btn = Button(
                text="انتخاب", font_name=FONT,
                background_color=COLORS["primary"], size_hint_y=None, height=40
            )
            btn.bind(on_press=lambda inst, pid=p["id"]: self.open_detail(pid))
            card.add_widget(btn)
            grid.add_widget(card)
        scroll.add_widget(grid)
        layout.add_widget(scroll)
        btn_back = Button(
            text="بازگشت به خانه", font_name=FONT,
            background_color=COLORS["gray"], size_hint=(1, 0.1)
        )
        btn_back.bind(on_press=lambda x: setattr(self.manager, "current", "home"))
        layout.add_widget(btn_back)
        self.add_widget(layout)

    def open_detail(self, pid):
        product = next(p for p in PRODUCTS if p["id"] == pid)
        self.manager.get_screen("detail").show_product(product)
        self.manager.current = "detail"


class ProductDetailScreen(Screen):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.product = None
        self.layout = BoxLayout(orientation="vertical", padding=20, spacing=10)
        self.add_widget(self.layout)

    def show_product(self, product):
        self.product = product
        self.layout.clear_widgets()
        self.layout.add_widget(Label(
            text=product["name"], font_name=FONT,
            font_size=26, bold=True, color=COLORS["primary"]
        ))
        self.layout.add_widget(Label(
            text=f"{product['price']:,} تومان", font_name=FONT,
            font_size=22, color=COLORS["dark"]
        ))
        self.layout.add_widget(Label(
            text=product["desc"], font_name=FONT, font_size=16, color=COLORS["gray"]
        ))
        self.layout.add_widget(Label(text="انتخاب سایز:", font_name=FONT, font_size=16))
        sizes = product["size"].split(",")
        self.size_spinner = Spinner(
            text=sizes[0], values=sizes, font_name=FONT, size_hint=(1, 0.1)
        )
        self.layout.add_widget(self.size_spinner)
        self.layout.add_widget(Label(text="تعداد:", font_name=FONT, font_size=16))
        self.qty_input = TextInput(
            text="1", font_name=FONT, input_filter="int",
            size_hint=(1, 0.1), multiline=False
        )
        self.layout.add_widget(self.qty_input)
        btn_add = Button(
            text="افزودن به سبد خرید", font_name=FONT,
            background_color=COLORS["primary"], size_hint=(1, 0.15)
        )
        btn_add.bind(on_press=self.add_to_cart)
        self.layout.add_widget(btn_add)
        btn_back = Button(
            text="بازگشت به محصولات", font_name=FONT,
            background_color=COLORS["gray"], size_hint=(1, 0.1)
        )
        btn_back.bind(on_press=lambda x: setattr(self.manager, "current", "shop"))
        self.layout.add_widget(btn_back)

    def add_to_cart(self, instance):
        try:
            qty = int(self.qty_input.text)
        except ValueError:
            qty = 1
        cart.append({
            "product": self.product,
            "size": self.size_spinner.text,
            "qty": qty
        })
        popup = Popup(
            title="افزوده شد!",
            content=Label(
                text=f"{self.product['name']} (سایز {self.size_spinner.text})\n"
                     f"تعداد {qty} به سبد اضافه شد",
                font_name=FONT
            ),
            size_hint=(0.7, 0.4)
        )
        popup.open()


class CartScreen(Screen):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.layout = BoxLayout(orientation="vertical", padding=20, spacing=10)
        self.add_widget(self.layout)

    def on_enter(self):
        self.layout.clear_widgets()
        self.layout.add_widget(Label(
            text="سبد خرید", font_name=FONT, font_size=24, color=COLORS["primary"]
        ))
        if not cart:
            self.layout.add_widget(Label(
                text="سبد خرید شما خالی است", font_name=FONT, color=COLORS["gray"]
            ))
        else:
            total = 0
            for item in cart:
                line_total = item["product"]["price"] * item["qty"]
                total += line_total
                self.layout.add_widget(Label(
                    text=f"{item['product']['name']} | سایز {item['size']} | "
                         f"تعداد {item['qty']} | {line_total:,} تومان",
                    font_name=FONT, font_size=14
                ))
            self.layout.add_widget(Label(
                text=f"جمع کل: {total:,} تومان",
                font_name=FONT, font_size=20, bold=True, color=COLORS["primary"]
            ))
            btn_checkout = Button(
                text="پرداخت با اسنپ پی", font_name=FONT,
                background_color=COLORS["gold"], size_hint=(1, 0.15)
            )
            btn_checkout.bind(on_press=lambda x: setattr(self.manager, "current", "checkout"))
            self.layout.add_widget(btn_checkout)
        btn_back = Button(
            text="بازگشت", font_name=FONT,
            background_color=COLORS["gray"], size_hint=(1, 0.1)
        )
        btn_back.bind(on_press=lambda x: setattr(self.manager, "current", "home"))
        self.layout.add_widget(btn_back)


class CheckoutScreen(Screen):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        layout = BoxLayout(orientation="vertical", padding=20, spacing=10)
        layout.add_widget(Label(
            text="تکمیل سفارش", font_name=FONT,
            font_size=24, color=COLORS["primary"]
        ))
        self.name_input = TextInput(hint_text="نام و نام خانوادگی", font_name=FONT)
        self.phone_input = TextInput(hint_text="شماره موبایل", font_name=FONT)
        self.address_input = TextInput(hint_text="آدرس کامل", font_name=FONT, multiline=True)
        layout.add_widget(self.name_input)
        layout.add_widget(self.phone_input)
        layout.add_widget(self.address_input)
        self.total_label = Label(text="", font_name=FONT, font_size=18, color=COLORS["dark"])
        layout.add_widget(self.total_label)
        btn_pay = Button(
            text="پرداخت آنلاین با اسنپ پی", font_name=FONT,
            background_color=COLORS["gold"], size_hint=(1, 0.15)
        )
        btn_pay.bind(on_press=self.pay)
        layout.add_widget(btn_pay)
        btn_back = Button(
            text="بازگشت به سبد", font_name=FONT,
            background_color=COLORS["gray"], size_hint=(1, 0.1)
        )
        btn_back.bind(on_press=lambda x: setattr(self.manager, "current", "cart"))
        layout.add_widget(btn_back)
        self.add_widget(layout)

    def on_enter(self):
        total = sum(i["product"]["price"] * i["qty"] for i in cart)
        self.total_label.text = f"جمع کل: {total:,} تومان"

    def pay(self, instance):
        if not self.name_input.text or not self.phone_input.text:
            popup = Popup(
                title="خطا",
                content=Label(text="لطفا نام و شماره موبایل را کامل کنید", font_name=FONT),
                size_hint=(0.7, 0.4)
            )
            popup.open()
            return

        total = sum(i["product"]["price"] * i["qty"] for i in cart)
        order_id = generate_order_id()

        order_data = {
            "order_id": order_id,
            "name": self.name_input.text,
            "phone": self.phone_input.text,
            "address": self.address_input.text,
            "items": [
                {"name": i["product"]["name"], "size": i["size"], "qty": i["qty"]}
                for i in cart
            ],
            "total": total,
            "status": "pending",
            "date": str(datetime.now())
        }
        save_order(order_data)

        payment_url = create_snap_pay_payment(
            amount=total * 10,  # تومان به ریال
            order_id=order_id,
            callback_url="https://your-site.com/callback",
            phone=self.phone_input.text
        )

        if payment_url:
            popup = Popup(
                title="پرداخت",
                content=Label(
                    text=f"سفارش {order_id} ثبت شد!\n"
                         f"مبلغ: {total:,} تومان\n\n"
                         f"لینک پرداخت اسنپ پی:\n{payment_url}",
                    font_name=FONT
                ),
                size_hint=(0.85, 0.6)
            )
            popup.open()
        else:
            popup = Popup(
                title="خطا در پرداخت",
                content=Label(
                    text="اتصال به اسنپ پی برقرار نشد.\n"
                         "کلید API مرچنت را بررسی کنید.",
                    font_name=FONT
                ),
                size_hint=(0.7, 0.4)
            )
            popup.open()


class TrackScreen(Screen):
    def __init__(self, **kwargs):
        super().__init__(**kwargs)
        self.layout = BoxLayout(orientation="vertical", padding=20, spacing=10)
        self.add_widget(self.layout)

    def on_enter(self):
        self.layout.clear_widgets()
        self.layout.add_widget(Label(
            text="پیگیری سفارش", font_name=FONT,
            font_size=24, color=COLORS["primary"]
        ))
        orders = load_orders()
        if not orders:
            self.layout.add_widget(Label(
                text="هنوز سفارشی ثبت نشده", font_name=FONT, color=COLORS["gray"]
            ))
        else:
            status_map = {
                "pending": "در انتظار پرداخت",
                "paid": "پرداخت شده",
                "shipped": "ارسال شده",
                "delivered": "تحویل شده"
            }
            for order in orders[-5:]:
                st = status_map.get(order.get("status"), "نامشخص")
                self.layout.add_widget(Label(
                    text=f"{order['order_id']} | {st} | {order['total']:,} تومان",
                    font_name=FONT, font_size=14
                ))
        btn_back = Button(
            text="بازگشت", font_name=FONT,
            background_color=COLORS["gray"], size_hint=(1, 0.1)
        )
        btn_back.bind(on_press=lambda x: setattr(self.manager, "current", "home"))
        self.layout.add_widget(btn_back)


# ============================================
#  اجرای اپ
# ============================================

class BajiApp(App):
    def build(self):
        Window.clearcolor = COLORS["light"]
        sm = ScreenManager()
        sm.add_widget(HomeScreen(name="home"))
        sm.add_widget(ShopScreen(name="shop"))
        sm.add_widget(ProductDetailScreen(name="detail"))
        sm.add_widget(CartScreen(name="cart"))
        sm.add_widget(CheckoutScreen(name="checkout"))
        sm.add_widget(TrackScreen(name="track"))
        return sm


if __name__ == "__main__":
    BajiApp().run()
