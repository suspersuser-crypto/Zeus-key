import os
import time
import random
import string
import telebot
from telebot import types
import psycopg2
import psycopg2.extras
import requests

# ==========================================
# НАСТРОЙКИ
# ==========================================
BOT_TOKEN = os.environ.get("BOT_TOKEN", "").strip()
DATABASE_URL = os.environ.get('DATABASE_URL', '').strip()

ADMIN_LOGIN = os.environ.get("ADMIN_LOGIN", "admin")
ADMIN_PASSWORD = os.environ.get("ADMIN_PASSWORD", "")
SERVER_URL = "https://zeus-key-mjep.onrender.com"

bot = telebot.TeleBot(BOT_TOKEN)

def get_db():
    if not DATABASE_URL: raise Exception("No DB URL")
    url = DATABASE_URL
    if url.endswith('?'): url = url[:-1]
    if not url.endswith('sslmode=require'):
        if '?' in url: url = url.split('?')[0] + '?sslmode=require'
        else: url += '?sslmode=require'
    return psycopg2.connect(url)

def generate_random_key(prefix="PREM"):
    def part(n): return ''.join(random.choices(string.ascii_uppercase + string.digits, k=n))
    return f"{prefix}-{part(4)}-{part(4)}-{part(4)}"

# ==========================================
# ГЛАВНОЕ МЕНЮ
# ==========================================
def main_menu():
    markup = types.InlineKeyboardMarkup(row_width=2)
    
    btn_my_keys = types.InlineKeyboardButton("🔑 МОИ КЛЮЧИ", callback_data="my_keys")
    btn_free = types.InlineKeyboardButton("🎁 FREE ВЕРСИЯ", callback_data="get_free")
    btn_buy = types.InlineKeyboardButton("💎 КУПИТЬ PREMIUM", url=f"{SERVER_URL}/shop.html")
    btn_site = types.InlineKeyboardButton("🌐 НАШ САЙТ", url="https://suspersuser-crypto.github.io/Zeus-key/index.html")
    btn_admin = types.InlineKeyboardButton("⚙️ СЕКРЕТНАЯ ЗОНА", callback_data="admin_zone")
    
    markup.add(btn_my_keys, btn_free)
    markup.add(btn_buy)
    markup.add(btn_site, btn_admin)
    return markup

# ==========================================
# ЦЕНЫ В ЗВЁЗДАХ
# ==========================================
PRICES = {
    "buy_99": {"stars": 75, "days": 3, "title": "Пробный доступ (3 дня)"},
    "buy_499": {"stars": 380, "days": 30, "title": "Premium (30 дней)"},
    "buy_1499": {"stars": 1150, "days": 365, "title": "Premium (Навсегда)"}
}

# ==========================================
# СТАРТ (с обработкой перехода на оплату)
# ==========================================
@bot.message_handler(commands=['start'])
def start(message):
    user_id = message.from_user.id
    username = message.from_user.username or "no_username"
    first_name = message.from_user.first_name or "User"
    now = int(time.time())

    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT * FROM bot_users WHERE tg_id=%s", (user_id,))
                user = cur.fetchone()
                if not user:
                    cur.execute("INSERT INTO bot_users (tg_id, username, first_name, join_date, last_seen) VALUES (%s, %s, %s, %s, %s)", (user_id, username, first_name, now, now))
                else:
                    cur.execute("UPDATE bot_users SET last_seen=%s WHERE tg_id=%s", (now, user_id))
            conn.commit()
    except Exception as e:
        print(f"[DB ERROR] {e}")

    # Проверяем, пришел ли пользователь по ссылке с сайта
    args = message.text.split()
    if len(args) > 1 and args[1].startswith("buy_"):
        plan_id = args[1]
        if plan_id in PRICES:
            plan = PRICES[plan_id]
            prices = [types.LabeledPrice(label=plan["title"], amount=plan["stars"])]
            
            bot.send_invoice(
                message.chat.id,
                title=plan["title"],
                description=f"Доступ к Zeus-X Premium на {plan['days']} дней.",
                invoice_payload=plan_id,
                provider_token="",
                currency="XTR",
                prices=prices,
                start_parameter="zeus-premium"
            )
            return # Прерываем, чтобы не показывать меню поверх счета

    text = (
        f"⚡️ <b>ДОБРО ПОЖАЛОВАТЬ В ZEUS-X</b> ⚡️\n\n"
        f"👤 Привет, <b>{first_name}</b>!\n"
        f"🆔 Твой ID: <code>{user_id}</code>\n\n"
        f"Это система премиум-софта для Roblox. Доминируй, а не выживай.\n"
        f"━━━━━━━━━━━━━━━━━━━━\n"
        f"👇 <b>Выбери действие ниже:</b>"
    )
    bot.send_message(message.chat.id, text, reply_markup=main_menu(), parse_mode="HTML")

# ==========================================
# ОПЛАТА ЗВЁЗДАМИ (ПРОВЕРКА)
# ==========================================
@bot.pre_checkout_query_handler(func=lambda query: True)
def process_pre_checkout(pre_checkout_query):
    bot.answer_pre_checkout_query(pre_checkout_query.id, ok=True)

@bot.message_handler(content_types=['successful_payment'])
def got_payment(message):
    payload = message.successful_payment.invoice_payload
    user_id = message.from_user.id
    username = message.from_user.username or "no_username"
    
    if payload in PRICES:
        plan = PRICES[payload]
        days = plan["days"]
        
        new_key = generate_random_key("PREM")
        now = int(time.time())
        
        try:
            with get_db() as conn:
                with conn.cursor() as cur:
                    cur.execute("""
                        INSERT INTO keys (key, expiry, used, banned, version, tg_id, tg_username, username) 
                        VALUES (%s, %s, false, false, 'premium', %s, %s, %s)
                    """, (new_key, now + (days * 86400), user_id, username, message.from_user.first_name))
                conn.commit()
            
            text = (
                f"✅ <b>ОПЛАТА ПРОШЛА УСПЕШНО!</b>\n\n"
                f"Твой Premium-ключ: <code>{new_key}</code>\n"
                f"Срок действия: {days} дней.\n\n"
                f"<i>Скопируй ключ и активируй его на сайте.</i>"
            )
            bot.send_message(message.chat.id, text, parse_mode="HTML")
            
        except Exception as e:
            bot.send_message(message.chat.id, f"❌ Ошибка при выдаче ключа. Напиши @cot3007.")
# ==========================================
# МОИ КЛЮЧИ
# ==========================================
@bot.callback_query_handler(func=lambda call: call.data == "my_keys")
def callback_my_keys(call):
    user_id = call.from_user.id
    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT * FROM keys WHERE tg_id=%s", (user_id,))
                keys = cur.fetchall()
                
                if not keys:
                    text = "У тебя пока нет ключей.\n\nЗабери бесплатную версию или купи Premium!"
                else:
                    text = "🔑 <b>ТВОИ КЛЮЧИ:</b>\n\n"
                    for k in keys:
                        days = max(0, int((k['expiry'] - time.time()) / 86400))
                        status = "🟢 Активен" if days > 0 else "🔴 Истек"
                        text += f"<code>{k['key']}</code>\n└ {k['version'].upper()} | {status} ({days} дн.)\n\n"
    except Exception as e:
        text = f"Ошибка: {e}"
    
    markup = types.InlineKeyboardMarkup()
    markup.add(types.InlineKeyboardButton("⬅️ Назад", callback_data="back_menu"))
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

# ==========================================
# ВЫДАЧА FREE КЛЮЧА (на 3 дня)
# ==========================================
@bot.callback_query_handler(func=lambda call: call.data == "get_free")
def callback_get_free(call):
    bot.answer_callback_query(call.id, "Генерирую ключ... ⏳")
    user_id = call.from_user.id
    
    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT * FROM keys WHERE tg_id=%s AND version='free'", (user_id,))
                existing = cur.fetchone()
                
                if existing:
                    days = max(0, int((existing['expiry'] - time.time()) / 86400))
                    text = (
                        f"⚠️ <b>Ты уже получал бесплатный ключ</b>\n\n"
                        f"🔑 Ключ: <code>{existing['key']}</code>\n"
                        f"⏳ Осталось: {days} дн.\n\n"
                        f"Хочешь Aimbot и Silent Aim? Выбирай <b>PREMIUM</b>."
                    )
                else:
                    new_key = generate_random_key("FREE")
                    now = int(time.time())
                    # Выдаем на 3 дня (3 * 86400)
                    cur.execute("INSERT INTO keys (key, expiry, used, banned, version, tg_id, tg_username, username) VALUES (%s, %s, false, false, 'free', %s, %s, %s)", 
                                (new_key, now + (3 * 86400), user_id, call.from_user.username, call.from_user.first_name))
                    conn.commit()
                    text = (
                        f"🎁 <b>ТВОЙ FREE КЛЮЧ ГОТОВ!</b>\n\n"
                        f"<code>{new_key}</code>\n\n"
                        f"📉 Это <b>FREE версия</b> (базовый ESP и Speed) на 3 дня.\n"
                        f"Чтобы получить Aimbot, Silent Aim и Fly — купи PREMIUM.\n\n"
                        f"<i>Скопируй ключ и вставь его на сайте.</i>"
                    )
    except Exception as e:
        text = f"❌ Ошибка базы данных: {e}"

    markup = types.InlineKeyboardMarkup()
    markup.add(types.InlineKeyboardButton("⬅️ В главное меню", callback_data="back_menu"))
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

@bot.callback_query_handler(func=lambda call: call.data == "back_menu")
def callback_back(call):
    bot.answer_callback_query(call.id)
    text = "⚡️ <b>ГЛАВНОЕ МЕНЮ ZEUS-X</b> ⚡️\n\n👇 Выбери действие:"
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=main_menu(), parse_mode="HTML")

# ==========================================
# СЕКРЕТНАЯ ЗОНА (АДМИНКА В БОТЕ)
# ==========================================
@bot.callback_query_handler(func=lambda call: call.data == "admin_zone")
def callback_admin_zone(call):
    msg = bot.send_message(call.message.chat.id, "🔒 <b>Вход в секретную зону</b>\n\nВведи логин и пароль через пробел (например: <code>admin 12345</code>):", parse_mode="HTML")
    bot.register_next_step_handler(msg, process_admin_login)

def process_admin_login(message):
    try:
        parts = message.text.split()
        login = parts[0]
        pwd = parts[1]
    except:
        bot.send_message(message.chat.id, "❌ Неверный формат. Напиши <b>логин пароль</b> через пробел.", parse_mode="HTML")
        return

    if login == ADMIN_LOGIN and pwd == ADMIN_PASSWORD:
        markup = types.InlineKeyboardMarkup(row_width=1)
        btn_gen = types.InlineKeyboardButton("⚡️ Сгенерировать 50 ключей", callback_data="admin_gen_keys")
        btn_stats = types.InlineKeyboardButton("📊 Статистика сервера", callback_data="admin_stats")
        btn_back = types.InlineKeyboardButton("⬅️ На главную", callback_data="back_menu")
        markup.add(btn_gen, btn_stats, btn_back)
        
        bot.send_message(message.chat.id, "✅ <b>ДОСТУП РАЗРЕШЕН</b>\n\nДобро пожаловать в панель управления!", reply_markup=markup, parse_mode="HTML")
    else:
        bot.send_message(message.chat.id, "❌ <b>НЕВЕРНЫЙ ЛОГИН ИЛИ ПАРОЛЬ</b>", parse_mode="HTML")

@bot.callback_query_handler(func=lambda call: call.data == "admin_gen_keys")
def callback_admin_gen_keys(call):
    try:
        url = f"{SERVER_URL}/admin/generate_keys?login={ADMIN_LOGIN}&pwd={ADMIN_PASSWORD}"
        res = requests.get(url)
        if res.json().get("ok"):
            bot.answer_callback_query(call.id, "✅ 50 ключей создано!", show_alert=True)
        else:
            bot.answer_callback_query(call.id, "❌ Ошибка сервера", show_alert=True)
    except:
        bot.answer_callback_query(call.id, "❌ Сервер недоступен", show_alert=True)

@bot.callback_query_handler(func=lambda call: call.data == "admin_stats")
def callback_admin_stats(call):
    try:
        url = f"{SERVER_URL}/admin/stats?login={ADMIN_LOGIN}&pwd={ADMIN_PASSWORD}"
        res = requests.get(url)
        data = res.json()
        if data.get("ok"):
            text = f"📊 <b>СТАТИСТИКА СЕРВЕРА</b>\n\n"
            text += f"🔑 Всего ключей: {data['total_keys']}\n"
            text += f"🟢 Активных: {data['active_keys']}\n"
            text += f"🔴 Забанено: {data['banned_keys']}\n"
            text += f"📈 Активаций сегодня: {data['activations_today']}\n"
            bot.edit_message_text(text, call.message.chat.id, call.message.message_id, parse_mode="HTML")
    except:
        bot.answer_callback_query(call.id, "❌ Ошибка сервера", show_alert=True)

# ==========================================
# ЗАПУСК
# ==========================================
if __name__ == '__main__':
    print("[Zeus-X Bot] Бот запущен...")
    bot.infinity_polling()