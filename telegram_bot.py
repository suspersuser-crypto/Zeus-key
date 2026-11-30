import os
import time
import random
import string
import telebot
from telebot import types
import psycopg2
import psycopg2.extras

# --- НАСТРОЙКИ ---
BOT_TOKEN = os.environ.get("9002915128:AAEAMLcKMcU7Gx_C-17Aq1qvyBComI2W6Kg", "")
DATABASE_URL = os.environ.get('postgres://153db3fbcb7b9cfa844e1d8dbc545389f140ca7fae4d12982ca5d80e66f7d50d:sk_sYNC0Pb6omK5tjzvddZav@db.prisma.io:5432/postgres?sslmode=require', '')
ADMIN_ID = int(os.environ.get("8882559913", "0"))

# Сюда вставь file_id своего крутого GIF/стикера, если хочешь анимацию при старте
WELCOME_GIF = "CAACAgIAAxkBAAE..." 

bot = telebot.TeleBot(BOT_TOKEN)

def get_db():
    return psycopg2.connect(DATABASE_URL)

def generate_random_key(prefix="PROMO"):
    def part(n): return ''.join(random.choices(string.ascii_uppercase + string.digits, k=n))
    return f"{prefix}-{part(4)}-{part(4)}-{part(4)}"

# --- КРАСИВОЕ ГЛАВНОЕ МЕНЮ ---
def main_menu():
    markup = types.InlineKeyboardMarkup(row_width=1)
    
    btn_free = types.InlineKeyboardButton("🎁 ЗАБРАТЬ FREE ВЕРСИЮ", callback_data="get_free")
    btn_buy = types.InlineKeyboardButton("💎 КУПИТЬ PREMIUM", callback_data="buy_premium")
    btn_site = types.InlineKeyboardButton("🌐 ПЕРЕЙТИ НА САЙТ", url="https://zeus-key-mjep.onrender.com/")
    
    markup.add(btn_free)
    markup.add(btn_buy)
    markup.add(btn_site)
    return markup

# --- СТАРТ ---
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
                    cur.execute("""
                        INSERT INTO bot_users (tg_id, username, first_name, promo_used, join_date, last_seen)
                        VALUES (%s, %s, %s, %s, %s, %s)
                    """, (user_id, username, first_name, promo_code, now, now))
                else:
                    cur.execute("UPDATE bot_users SET last_seen=%s WHERE tg_id=%s", (now, user_id))
            conn.commit()
    except Exception as e:
        print(f"[DB ERROR] {e}")

    # Текст приветствия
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

    # Отправляем GIF и сообщение (если ID стикера задан)
    if WELCOME_GIF and WELCOME_GIF.startswith("CAAC"):
        try:
            bot.send_animation(message.chat.id, WELCOME_GIF)
        except:
            pass
            
    bot.send_message(message.chat.id, text, reply_markup=main_menu(), parse_mode="HTML")

# --- ПОЛУЧЕНИЕ FREE КЛЮЧА ---
@bot.callback_query_handler(func=lambda call: call.data == "get_free")
def callback_get_free(call):
    # Эффект загрузки (меняем текст кнопки)
    bot.answer_callback_query(call.id, "Генерирую ключ... ⏳")
    
    user_id = call.from_user.id
    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT * FROM keys WHERE tg_id=%s AND version='free'", (user_id,))
                existing = cur.fetchone()
                
                if existing:
                    text = f"⚠️ <b>Ты уже получал бесплатный ключ</b>\n\n"
                    text += f"🔑 Твой ключ: <code>{existing['key']}</code>\n\n"
                    text += "Он дает доступ только к базовой версии (ESP + Speed).\n"
                    text += "Хочешь Aimbot и Silent Aim? Выбирай <b>PREMIUM</b>."
                else:
                    new_key = generate_random_key("FREE")
                    now = int(time.time())
                    cur.execute("""
                        INSERT INTO keys (key, expiry, used, banned, version, tg_id, tg_username, username) 
                        VALUES (%s, %s, false, false, 'free', %s, %s, %s)
                    """, (new_key, now + (30 * 86400), user_id, call.from_user.username, call.from_user.first_name))
                    conn.commit()
                    text = f"🎁 <b>ТВОЙ FREE КЛЮЧ ГОТОВ!</b>\n\n"
                    text += f"<code>{new_key}</code>\n\n"
                    text += "📉 Это <b>FREE версия</b> (базовый ESP и Speed).\n"
                    text += "Чтобы получить Aimbot, Silent Aim и Fly — купи PREMIUM.\n\n"
                    text += "<i>Скопируй ключ и вставь на сайте.</i>"
    except Exception as e:
        text = f"❌ Ошибка базы данных."

    # Кнопка "Назад"
    markup = types.InlineKeyboardMarkup()
    btn_back = types.InlineKeyboardButton("⬅️ В главное меню", callback_data="back_menu")
    markup.add(btn_back)

    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

# --- МАГАЗИН ПРЕМИУМА ---
@bot.callback_query_handler(func=lambda call: call.data == "buy_premium")
def callback_buy(call):
    bot.answer_callback_query(call.id, "Загружаю тарифы... 💎")
    
    markup = types.InlineKeyboardMarkup(row_width=1)
    btn_site = types.InlineKeyboardButton("💳 ОФОРМИТЬ ПОДПИСКУ", url="https://zeus-key-mjep.onrender.com/")
    btn_back = types.InlineKeyboardButton("⬅️ Назад", callback_data="back_menu")
    markup.add(btn_site)
    markup.add(btn_back)
    
    text = "💎 <b>ZEUS-X PREMIUM</b>\n"
    text += "━━━━━━━━━━━━━━━━━━━━\n"
    text += "🔥 <b>Что входит в подписку:</b>\n\n"
    text += "🎯 <b>Aimbot & Silent Aim</b> (100% Hit)\n"
    text += "⚡️ <b>Triggerbot</b> (мгновенная стрельба)\n"
    text += "👁 <b>Продвинутый ESP</b> (Chams, Skeleton)\n"
    text += "🚀 <b>Fly, Noclip, Speed</b>\n\n"
    text += "⚠️ <i>Free версия имеет ограничения. Премиум дает полный контроль.</i>\n"
    text += "━━━━━━━━━━━━━━━━━━━━\n"
    text += "👇 Нажми кнопку ниже, чтобы выбрать тариф и оплатить."
    
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

# --- НАЗАД В МЕНЮ ---
@bot.callback_query_handler(func=lambda call: call.data == "back_menu")
def callback_back(call):
    bot.answer_callback_query(call.id)
    
    text = "⚡️ <b>ГЛАВНОЕ МЕНЮ ZEUS-X</b> ⚡️\n\n"
    text += "👇 Выбери действие:"
    
    bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=main_menu(), parse_mode="HTML")

if __name__ == '__main__':
    print("[Zeus-X Bot] Бот запущен...")
    bot.infinity_polling()