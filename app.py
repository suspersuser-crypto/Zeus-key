import json
import time
import os
import random
import string
import threading
import psycopg2
import psycopg2.extras
from flask import Flask, request, jsonify
import telebot
from telebot import types

# --- НАСТРОЙКИ ---
BOT_TOKEN = os.environ.get("9002915128:AAEAMLcKMcU7Gx_C-17Aq1qvyBComI2W6Kg", "")
ADMIN_ID = int(os.environ.get("8882559913", "0"))
DATABASE_URL = os.environ.get('postgres://153db3fbcb7b9cfa844e1d8dbc545389f140ca7fae4d12982ca5d80e66f7d50d:sk_sYNC0Pb6omK5tjzvddZav@db.prisma.io:5432/postgres?sslmode=require', '')
ADMIN_PASSWORD = os.environ.get("z3uxint", "zeuxelss")
ADMIN_KEY = os.environ.get("zx_9f8e7d6c5b4a3f2e1d0c9b8a7f6e5d4c2b1a", "zeushack")

app = Flask(__name__)
bot = telebot.TeleBot(BOT_TOKEN) if BOT_TOKEN else None

def get_db():
    return psycopg2.connect(DATABASE_URL)

# ==========================================
# 1. ЛОГИКА БОТА (Telegram)
# ==========================================
def generate_random_key(prefix="PROMO"):
    def part(n): return ''.join(random.choices(string.ascii_uppercase + string.digits, k=n))
    return f"{prefix}-{part(4)}-{part(4)}-{part(4)}"

def main_menu():
    markup = types.InlineKeyboardMarkup(row_width=1)
    markup.add(types.InlineKeyboardButton("🎁 ЗАБРАТЬ FREE ВЕРСИЮ", callback_data="get_free"))
    markup.add(types.InlineKeyboardButton("💎 КУПИТЬ PREMIUM", callback_data="buy_premium"))
    markup.add(types.InlineKeyboardButton("🌐 ПЕРЕЙТИ НА САЙТ", url="https://zeus-key-mjep.onrender.com/"))
    return markup

@bot.message_handler(commands=['start'])
def start(message):
    user_id = message.from_user.id
    username = message.from_user.username or "no_username"
    first_name = message.from_user.first_name or "User"
    now = int(time.time())
    promo_code = None
    is_new = False

    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT * FROM bot_users WHERE tg_id=%s", (user_id,))
                user = cur.fetchone()
                if not user:
                    is_new = True
                    promo_code = generate_random_key("PROMO")
                    cur.execute("INSERT INTO promocodes (code, days, max_uses, uses) VALUES (%s, 3, 1, 0)", (promo_code,))
                    cur.execute("INSERT INTO bot_users (tg_id, username, first_name, promo_used, join_date, last_seen) VALUES (%s, %s, %s, %s, %s, %s)", (user_id, username, first_name, promo_code, now, now))
                else:
                    cur.execute("UPDATE bot_users SET last_seen=%s WHERE tg_id=%s", (now, user_id))
            conn.commit()
    except Exception as e:
        print(f"[DB ERROR] {e}")

    text = f"⚡️ <b>ДОБРО ПОЖАЛОВАТЬ В ZEUS-X</b> ⚡️\n\n"
    text += f"👤 Привет, <b>{first_name}</b>!\n"
    text += f"🆔 Твой ID: <code>{user_id}</code>\n\n"
    text += "Это система премиум-софта для Roblox. Доминируй, а не выживай.\n"
    text += "━━━━━━━━━━━━━━━━━━━━\n"
    if is_new and promo_code:
        text += f"🎁 <b>Твой подарок:</b> Пробный ключ на 3 дня!\n"
        text += f"<code>{promo_code}</code>\n"
        text += "<i>Активируй его на сайте в личном кабинете.</i>\n"
        text += "━━━━━━━━━━━━━━━━━━━━\n"
    text += "👇 <b>Выбери действие ниже:</b>"
    bot.send_message(message.chat.id, text, reply_markup=main_menu(), parse_mode="HTML")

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
                    text = f"⚠️ <b>Ты уже получал бесплатный ключ</b>\n\n🔑 Твой ключ: <code>{existing['key']}</code>\n\nОн дает доступ только к базовой версии (ESP + Speed).\nХочешь Aimbot и Silent Aim? Выбирай <b>PREMIUM</b>."
                else:
                    new_key = generate_random_key("FREE")
                    now = int(time.time())
                    cur.execute("INSERT INTO keys (key, expiry, used, banned, version, tg_id, tg_username, username) VALUES (%s, %s, false, false, 'free', %s, %s, %s)", (new_key, now + (30 * 86400), user_id, call.from_user.username, call.from_user.first_name))
                    conn.commit()
                    text = f"🎁 <b>ТВОЙ FREE КЛЮЧ ГОТОВ!</b>\n\n<code>{new_key}</code>\n\n📉 Это <b>FREE версия</b> (базовый ESP и Speed).\nЧтобы получить Aimbot, Silent Aim и Fly — купи PREMIUM.\n\n<i>Скопируй ключ и вставь на сайте.</i>"
    except Exception as e:
        text = f"❌ Ошибка базы данных."
    markup = types.InlineKeyboardMarkup()
    markup.add(types.InlineKeyboardButton("⬅️ В главное меню", callback_data="back_menu"))
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

@bot.callback_query_handler(func=lambda call: call.data == "buy_premium")
def callback_buy(call):
    bot.answer_callback_query(call.id, "Загружаю тарифы... 💎")
    markup = types.InlineKeyboardMarkup(row_width=1)
    markup.add(types.InlineKeyboardButton("💳 ОФОРМИТЬ ПОДПИСКУ", url="https://zeus-key-mjep.onrender.com/"))
    markup.add(types.InlineKeyboardButton("⬅️ Назад", callback_data="back_menu"))
    text = "💎 <b>ZEUS-X PREMIUM</b>\n━━━━━━━━━━━━━━━━━━━━\n🔥 <b>Что входит в подписку:</b>\n\n🎯 <b>Aimbot & Silent Aim</b> (100% Hit)\n⚡️ <b>Triggerbot</b> (мгновенная стрельба)\n👁 <b>Продвинутый ESP</b> (Chams, Skeleton)\n🚀 <b>Fly, Noclip, Speed</b>\n\n⚠️ <i>Free версия имеет ограничения. Премиум дает полный контроль.</i>"
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

@bot.callback_query_handler(func=lambda call: call.data == "back_menu")
def callback_back(call):
    bot.answer_callback_query(call.id)
    bot.edit_message_text("⚡️ <b>ГЛАВНОЕ МЕНЮ ZEUS-X</b> ⚡️\n\n👇 Выбери действие:", call.message.chat.id, call.message.message_id, reply_markup=main_menu(), parse_mode="HTML")

def run_bot():
    print("[Zeus-X] Бот запущен в фоновом потоке...")
    bot.infinity_polling()

# ==========================================
# 2. ЛОГИКА СЕРВЕРА (Flask API)
# ==========================================
@app.route('/')
def index():
    return "Zeus-X v3.4 is running (combined server+bot)"

@app.route('/check')
def check():
    token = request.args.get('token', '').strip()
    hwid = request.args.get('hwid', '').strip()
    username = request.args.get('username', '').strip()
    version = request.args.get('ver', 'unknown').strip()
    ip = request.headers.get('X-Forwarded-For', request.remote_addr or "unknown").split(',')[0].strip()

    if token == ADMIN_KEY:
        return jsonify({"ok": True, "left": 9999999999, "admin": True})

    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys WHERE key=%s", (token,))
            info = cur.fetchone()
            if not info: return jsonify({"ok": False, "reason": "invalid"})
            if info["banned"]: return jsonify({"ok": False, "reason": "banned"})
            if info["hwid"] and info["hwid"] != hwid: return jsonify({"ok": False, "reason": "hwid_mismatch"})
            if time.time() > info["expiry"]: return jsonify({"ok": False, "reason": "expired"})

            if not info["used"]:
                now = int(time.time())
                cur.execute("UPDATE keys SET used=TRUE, hwid=%s, activated_at=%s, ip=%s, username=%s, version=%s WHERE key=%s", (hwid, now, ip, username, version, token))
            else:
                cur.execute("UPDATE keys SET username=%s, ip=%s WHERE key=%s", (username, ip, token))
            conn.commit()

    return jsonify({"ok": True, "left": int(info["expiry"] - time.time())})

# --- АДМИНКА ---
@app.route('/admin/login')
def admin_login():
    login = request.args.get('login', '')
    pwd = request.args.get('pwd', '')
    if pwd == ADMIN_PASSWORD: return jsonify({"ok": True})
    return jsonify({"ok": False, "reason": "wrong_credentials"})

@app.route('/admin/keys')
def admin_keys():
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys ORDER BY used ASC, expiry DESC")
            rows = cur.fetchall()
    result = []
    now = time.time()
    for info in rows:
        result.append({
            "key": info["key"], "used": info["used"], "banned": info["banned"],
            "hwid": info["hwid"], "ip": info["ip"], "username": info["username"],
            "days_left": max(0, int((info["expiry"] - now) / 86400)),
            "version": info.get("version") or "unknown"
        })
    return jsonify({"ok": True, "keys": result})

# ==========================================
# 3. ЗАПУСК ВСЕГО ВМЕСТЕ
# ==========================================
def init_db():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                CREATE TABLE IF NOT EXISTS keys (
                    key TEXT PRIMARY KEY, expiry BIGINT NOT NULL, hwid TEXT,
                    used BOOLEAN DEFAULT FALSE, activated_at BIGINT, ip TEXT,
                    username TEXT, banned BOOLEAN DEFAULT FALSE,
                    version TEXT DEFAULT 'unknown', tg_username TEXT DEFAULT '—', tg_id BIGINT DEFAULT 0
                )
            """)
            cur.execute("CREATE TABLE IF NOT EXISTS promocodes (code TEXT PRIMARY KEY, days INTEGER NOT NULL, max_uses INTEGER NOT NULL, uses INTEGER DEFAULT 0)")
            cur.execute("CREATE TABLE IF NOT EXISTS bot_users (tg_id BIGINT PRIMARY KEY, username TEXT, first_name TEXT, promo_used TEXT, join_date BIGINT NOT NULL, last_seen BIGINT NOT NULL)")
            conn.commit()

if __name__ == '__main__':
    # Инициализация базы
    try:
        init_db()
        print("[zeusx] database initialized")
    except Exception as e:
        print("[init_db error]", e)

    # Запуск бота в фоне
    if bot:
        threading.Thread(target=run_bot, daemon=True).start()

    # Запуск Flask сервера (для Render)
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)