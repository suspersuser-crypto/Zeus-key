import os
import time
import random
import string
import telebot
from telebot import types
import psycopg2
import psycopg2.extras

# ==========================================
# НАСТРОЙКИ
# ==========================================
BOT_TOKEN = os.environ.get("BOT_TOKEN", "").strip()
DATABASE_URL = os.environ.get('DATABASE_URL', '').strip()

bot = telebot.TeleBot(BOT_TOKEN)

def get_db():
    if not DATABASE_URL: raise Exception("No DB URL")
    url = DATABASE_URL
    if url.endswith('?'): url = url[:-1]
    if not url.endswith('sslmode=require'):
        if '?' in url: url = url.split('?')[0] + '?sslmode=require'
        else: url += '?sslmode=require'
    return psycopg2.connect(url)

def generate_random_key(prefix="FREE"):
    def part(n): return ''.join(random.choices(string.ascii_uppercase + string.digits, k=n))
    return f"{prefix}-{part(4)}-{part(4)}-{part(4)}"

# ==========================================
# КРАСИВОЕ МЕНЮ
# ==========================================
def main_menu():
    markup = types.InlineKeyboardMarkup(row_width=1)
    
    btn_free = types.InlineKeyboardButton("🎁 ЗАБРАТЬ FREE ВЕРСИЮ", callback_data="get_free")
    btn_buy = types.InlineKeyboardButton("💎 КУПИТЬ PREMIUM", callback_data="buy_premium")
    btn_site = types.InlineKeyboardButton("🌐 ПЕРЕЙТИ НА САЙТ", url="https://zeus-key-mjep.onrender.com/")
    
    markup.add(btn_free, btn_buy, btn_site)
    return markup

# ==========================================
# КОМАНДА /start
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
# ВЫДАЧА FREE КЛЮЧА
# ==========================================
@bot.callback_query_handler(func=lambda call: call.data == "get_free")
def callback_get_free(call):
    bot.answer_callback_query(call.id, "Генерирую ключ... ⏳")
    user_id = call.from_user.id
    
    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                # Проверяем, не брал ли он уже
                cur.execute("SELECT * FROM keys WHERE tg_id=%s AND version='free'", (user_id,))
                existing = cur.fetchone()
                
                if existing:
                    text = (
                        f"⚠️ <b>Ты уже получал бесплатный ключ</b>\n\n"
                        f"🔑 Твой ключ: <code>{existing['key']}</code>\n\n"
                        f"Он дает доступ только к базовой версии (ESP + Speed).\n"
                        f"Хочешь Aimbot и Silent Aim? Выбирай <b>PREMIUM</b>."
                    )
                else:
                    new_key = generate_random_key("FREE")
                    now = int(time.time())
                    cur.execute("INSERT INTO keys (key, expiry, used, banned, version, tg_id, tg_username, username) VALUES (%s, %s, false, false, 'free', %s, %s, %s)", 
                                (new_key, now + (30 * 86400), user_id, call.from_user.username, call.from_user.first_name))
                    conn.commit()
                    text = (
                        f"🎁 <b>ТВОЙ FREE КЛЮЧ ГОТОВ!</b>\n\n"
                        f"<code>{new_key}</code>\n\n"
                        f"📉 Это <b>FREE версия</b> (базовый ESP и Speed).\n"
                        f"Чтобы получить Aimbot, Silent Aim и Fly — купи PREMIUM.\n\n"
                        f"<i>Скопируй ключ и вставь его на сайте.</i>"
                    )
    except Exception as e:
        text = f"❌ Ошибка базы данных: {e}"

    markup = types.InlineKeyboardMarkup()
    markup.add(types.InlineKeyboardButton("⬅️ В главное меню", callback_data="back_menu"))
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

# ==========================================
# КУПИТЬ PREMIUM
# ==========================================
@bot.callback_query_handler(func=lambda call: call.data == "buy_premium")
def callback_buy(call):
    bot.answer_callback_query(call.id, "Загружаю тарифы... 💎")
    
    markup = types.InlineKeyboardMarkup(row_width=1)
    markup.add(types.InlineKeyboardButton("💳 ОФОРМИТЬ ПОДПИСКУ", url="https://zeus-key-mjep.onrender.com/"))
    markup.add(types.InlineKeyboardButton("⬅️ Назад", callback_data="back_menu"))
    
    text = (
        f"💎 <b>ZEUS-X PREMIUM</b>\n"
        f"━━━━━━━━━━━━━━━━━━━━\n"
        f"🔥 <b>Что входит в подписку:</b>\n\n"
        f"🎯 <b>Aimbot & Silent Aim</b> (100% Hit)\n"
        f"⚡️ <b>Triggerbot</b> (мгновенная стрельба)\n"
        f"👁 <b>Продвинутый ESP</b> (Chams, Skeleton)\n"
        f"🚀 <b>Fly, Noclip, Speed</b>\n\n"
        f"⚠️ <i>Free версия имеет ограничения. Премиум дает полный контроль.</i>\n"
        f"━━━━━━━━━━━━━━━━━━━━\n"
        f"👇 Нажми кнопку ниже, чтобы выбрать тариф."
    )
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

# ==========================================
# НАЗАД В МЕНЮ
# ==========================================
@bot.callback_query_handler(func=lambda call: call.data == "back_menu")
def callback_back(call):
    bot.answer_callback_query(call.id)
    text = "⚡️ <b>ГЛАВНОЕ МЕНЮ ZEUS-X</b> ⚡️\n\n👇 Выбери действие:"
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=main_menu(), parse_mode="HTML")

# ==========================================
# ЗАПУСК
# ==========================================
if __name__ == '__main__':
    print("[Zeus-X Bot] Бот запущен...")
    bot.infinity_polling()