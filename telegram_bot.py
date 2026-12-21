# telegram_bot.py | Python 3.10+ | python-telegram-bot 21.x
# Zeus-X Key Bot v4.0
# pip install python-telegram-bot==21.6

import os
import time
import sqlite3
import secrets
from datetime import datetime, timezone

from telegram import Update, InlineKeyboardButton, InlineKeyboardMarkup
from telegram.ext import (
    Application,
    CommandHandler,
    CallbackQueryHandler,
    MessageHandler,
    ContextTypes,
    filters,
)
from telegram.constants import ParseMode

# ============================================================
# CONFIG
# ============================================================
BOT_TOKEN = os.getenv("BOT_TOKEN", "9002915128:AAGBiAw8tHHVlFYfL0QKV3C0-j99dScbX5U")
ADMIN_IDS = set(
    int(x) for x in os.getenv("ADMIN_IDS", "8882559913").split(",") if x.strip()
)
DB_PATH = os.getenv("DB_PATH", "zeusx.db")

SHOP_URL = "https://suspersuser-crypto.github.io/Zeus-key/shop.html"
SITE_URL = "https://suspersuser-crypto.github.io/Zeus-key/"
LITE_URL = "https://raw.githubusercontent.com/suspersuser-crypto/Zeus-key/main/cheat-lite.lua"
AGGRESSIVE_URL = "https://raw.githubusercontent.com/suspersuser-crypto/Zeus-key/main/cheat-aggressive.lua"
TG_LINK = "https://t.me/cot3007"

FREE_KEY_TTL_HOURS = 24
FREE_KEY_ACTIVATIONS = 1
PREMIUM_KEY_TTL_HOURS = 24 * 30
PREMIUM_KEY_ACTIVATIONS = 5
RATE_LIMIT_SECONDS = 15
# ============================================================
# DB
# ============================================================
def db_init():
    con = sqlite3.connect(DB_PATH)
    cur = con.cursor()
    cur.execute("""
        CREATE TABLE IF NOT EXISTS keys (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            token TEXT UNIQUE NOT NULL,
            tier TEXT NOT NULL DEFAULT 'free',
            owner_id INTEGER,
            owner_name TEXT,
            hwid TEXT,
            activations_left INTEGER NOT NULL DEFAULT 1,
            created_at INTEGER NOT NULL,
            expires_at INTEGER NOT NULL,
            banned INTEGER NOT NULL DEFAULT 0
        )
    """)
    cur.execute("""
        CREATE TABLE IF NOT EXISTS users (
            user_id INTEGER PRIMARY KEY,
            username TEXT,
            first_seen INTEGER,
            last_seen INTEGER,
            free_claimed INTEGER DEFAULT 0,
            premium_until INTEGER DEFAULT 0
        )
    """)
    cur.execute("CREATE INDEX IF NOT EXISTS idx_keys_token ON keys(token)")
    cur.execute("CREATE INDEX IF NOT EXISTS idx_keys_owner ON keys(owner_id)")
    con.commit()
    con.close()


def db():
    con = sqlite3.connect(DB_PATH)
    con.row_factory = sqlite3.Row
    return con


def register_user(user):
    con = db()
    now = int(time.time())
    con.execute(
        "INSERT INTO users (user_id, username, first_seen, last_seen) VALUES (?, ?, ?, ?) "
        "ON CONFLICT(user_id) DO UPDATE SET username=excluded.username, last_seen=excluded.last_seen",
        (user.id, user.username or user.first_name, now, now),
    )
    con.commit()
    con.close()
# ============================================================
# KEY LOGIC
# ============================================================
def gen_token(prefix="ZX"):
    return f"{prefix}-{secrets.token_hex(4).upper()}-{secrets.token_hex(4).upper()}"


def create_key(tier, owner_id=None, owner_name=None, ttl_hours=None, activations=None):
    if ttl_hours is None:
        ttl_hours = FREE_KEY_TTL_HOURS if tier == "free" else PREMIUM_KEY_TTL_HOURS
    if activations is None:
        activations = FREE_KEY_ACTIVATIONS if tier == "free" else PREMIUM_KEY_ACTIVATIONS
    prefix = "ZXF" if tier == "free" else "ZXP"
    token = gen_token(prefix)
    now = int(time.time())
    expires = now + ttl_hours * 3600
    con = db()
    con.execute(
        "INSERT INTO keys (token, tier, owner_id, owner_name, activations_left, created_at, expires_at) "
        "VALUES (?, ?, ?, ?, ?, ?, ?)",
        (token, tier, owner_id, owner_name, activations, now, expires),
    )
    con.commit()
    con.close()
    return token, expires


def find_key(token):
    con = db()
    row = con.execute("SELECT * FROM keys WHERE token = ?", (token,)).fetchone()
    con.close()
    return row


def bind_hwid(token, hwid):
    con = db()
    row = con.execute("SELECT * FROM keys WHERE token = ?", (token,)).fetchone()
    if not row:
        con.close()
        return False, "invalid"
    now = int(time.time())
    if row["banned"]:
        con.close()
        return False, "banned"
    if row["expires_at"] < now:
        con.close()
        return False, "expired"
    if row["hwid"] and row["hwid"] != hwid:
        con.close()
        return False, "hwid_mismatch"
    if not row["hwid"]:
        if row["activations_left"] <= 0:
            con.close()
            return False, "no_activations"
        con.execute(
            "UPDATE keys SET hwid = ?, activations_left = activations_left - 1 WHERE token = ?",
            (hwid, token),
        )
    con.commit()
    left = row["expires_at"] - now
    con.close()
    return True, left


def revoke_key(token):
    con = db()
    con.execute("UPDATE keys SET banned = 1 WHERE token = ?", (token,))
    con.commit()
    con.close()


def unrevoke_key(token):
    con = db()
    con.execute("UPDATE keys SET banned = 0 WHERE token = ?", (token,))
    con.commit()
    con.close()


def extend_key(token, hours):
    con = db()
    row = con.execute("SELECT expires_at FROM keys WHERE token = ?", (token,)).fetchone()
    if not row:
        con.close()
        return False
    new_exp = max(int(time.time()), row["expires_at"]) + hours * 3600
    con.execute("UPDATE keys SET expires_at = ? WHERE token = ?", (new_exp, token))
    con.commit()
    con.close()
    return True


def list_keys(tier=None, limit=10, offset=0):
    con = db()
    if tier:
        rows = con.execute(
            "SELECT * FROM keys WHERE tier = ? ORDER BY id DESC LIMIT ? OFFSET ?",
            (tier, limit, offset),
        ).fetchall()
    else:
        rows = con.execute(
            "SELECT * FROM keys ORDER BY id DESC LIMIT ? OFFSET ?",
            (limit, offset),
        ).fetchall()
    con.close()
    return rows


def stats():
    con = db()
    total = con.execute("SELECT COUNT(*) FROM keys").fetchone()[0]
    free = con.execute("SELECT COUNT(*) FROM keys WHERE tier='free'").fetchone()[0]
    premium = con.execute("SELECT COUNT(*) FROM keys WHERE tier='premium'").fetchone()[0]
    banned = con.execute("SELECT COUNT(*) FROM keys WHERE banned=1").fetchone()[0]
    users = con.execute("SELECT COUNT(*) FROM users").fetchone()[0]
    now = int(time.time())
    active = con.execute(
        "SELECT COUNT(*) FROM keys WHERE banned=0 AND expires_at > ?", (now,)
    ).fetchone()[0]
    con.close()
    return {
        "total": total, "free": free, "premium": premium,
        "banned": banned, "active": active, "users": users,
    }


def can_claim_free(user_id):
    con = db()
    now = int(time.time())
    row = con.execute(
        "SELECT created_at FROM keys WHERE owner_id = ? AND tier='free' ORDER BY id DESC LIMIT 1",
        (user_id,),
    ).fetchone()
    con.close()
    if not row:
        return True, 0
    diff = now - row["created_at"]
    if diff < RATE_LIMIT_SECONDS * 4:
        return False, RATE_LIMIT_SECONDS * 4 - diff
    return True, 0
# ============================================================
# UI
# ============================================================
def main_menu():
    kb = [
        [InlineKeyboardButton("🎁 ЗАБРАТЬ FREE ВЕРСИЮ", callback_data="free_key")],
        [InlineKeyboardButton("💎 КУПИТЬ PREMIUM", url=SHOP_URL)],
        [InlineKeyboardButton("🔑 МОЙ КЛЮЧ", callback_data="my_key")],
        [InlineKeyboardButton("📖 ИНСТРУКЦИЯ", callback_data="help")],
        [InlineKeyboardButton("🌐 САЙТ", url=SITE_URL)],
    ]
    return InlineKeyboardMarkup(kb)


def admin_menu():
    kb = [
        [InlineKeyboardButton("📊 Статистика", callback_data="adm_stats")],
        [InlineKeyboardButton("🔑 Последние ключи", callback_data="adm_keys:0")],
        [InlineKeyboardButton("🎁 Выдать FREE", callback_data="adm_gen:free")],
        [InlineKeyboardButton("💎 Выдать PREMIUM", callback_data="adm_gen:premium")],
        [InlineKeyboardButton("📣 Рассылка", callback_data="adm_broadcast")],
        [InlineKeyboardButton("⬅️ Назад", callback_data="menu")],
    ]
    return InlineKeyboardMarkup(kb)


def back_menu():
    return InlineKeyboardMarkup([[InlineKeyboardButton("⬅️ В меню", callback_data="menu")]])


def key_actions(token):
    kb = [
        [
            InlineKeyboardButton("🔄 Продлить +24ч", callback_data=f"adm_ext:{token}:24"),
            InlineKeyboardButton("🔄 Продлить +7д", callback_data=f"adm_ext:{token}:168"),
        ],
        [
            InlineKeyboardButton("🚫 Бан", callback_data=f"adm_ban:{token}"),
            InlineKeyboardButton("✅ Разбан", callback_data=f"adm_unban:{token}"),
        ],
        [InlineKeyboardButton("⬅️ Назад", callback_data="adm_keys:0")],
    ]
    return InlineKeyboardMarkup(kb)
# ============================================================
# HANDLERS
# ============================================================
async def start(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    user = update.effective_user
    register_user(user)
    text = (
        f"⚡ <b>Zeus-X Lite</b>\n"
        f"<i>premium cheat for Roblox</i>\n\n"
        f"Привет, <b>{user.first_name}</b>!\n"
        f"Выбери действие:"
    )
    await update.message.reply_text(text, reply_markup=main_menu(), parse_mode=ParseMode.HTML)


async def cmd_help(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    text = (
        "📖 <b>Инструкция</b>\n\n"
        "1. Нажми <b>«ЗАБРАТЬ FREE ВЕРСИЮ»</b> — получишь ключ на 24 часа.\n"
        "2. Скопируй скрипт:\n"
        f"<code>loadstring(game:HttpGet(\"{LITE_URL}\"))()</code>\n"
        "3. Запусти в Delta, введи ключ в окне.\n\n"
        "💎 <b>Premium</b> — 30 дней, 5 активаций, расширенный функционал.\n"
        "🔄 <b>HWID</b> привязывается к устройству при первом входе.\n"
        "🆘 Если ключ не работает — напиши в поддержку."
    )
    await update.message.reply_text(text, reply_markup=back_menu(), parse_mode=ParseMode.HTML)


async def cb_menu(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    await q.edit_message_text(
        "⚡ <b>Zeus-X Lite</b>\n<i>premium cheat for Roblox</i>\n\nВыбери действие:",
        reply_markup=main_menu(),
        parse_mode=ParseMode.HTML,
    )


async def cb_free_key(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    user = q.from_user
    register_user(user)
    ok, wait = can_claim_free(user.id)
    if not ok:
        await q.edit_message_text(
            f"⏳ Слишком часто. Попробуй через {wait} сек.",
            reply_markup=back_menu(),
        )
        return
    token, expires = create_key("free", user.id, user.username or user.first_name)
    dt = datetime.fromtimestamp(expires, timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    text = (
        "🎁 <b>Твой FREE ключ</b>\n\n"
        f"<code>{token}</code>\n\n"
        f"⏱ Действует до: <b>{dt}</b>\n"
        f"🔢 Активаций: <b>{FREE_KEY_ACTIVATIONS}</b>\n\n"
        "Запусти скрипт:\n"
        f"<code>loadstring(game:HttpGet(\"{LITE_URL}\"))()</code>\n\n"
        "Введи ключ в окне при запуске."
    )
    kb = InlineKeyboardMarkup([
        [InlineKeyboardButton("💎 Купить PREMIUM", url=SHOP_URL)],
        [InlineKeyboardButton("⬅️ В меню", callback_data="menu")],
    ])
    await q.edit_message_text(text, reply_markup=kb, parse_mode=ParseMode.HTML)


async def cb_my_key(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    user = q.from_user
    con = db()
    rows = con.execute(
        "SELECT * FROM keys WHERE owner_id = ? ORDER BY id DESC LIMIT 5", (user.id,)
    ).fetchall()
    con.close()
    if not rows:
        await q.edit_message_text(
            "У тебя пока нет ключей.\nНажми «ЗАБРАТЬ FREE ВЕРСИЮ».",
            reply_markup=back_menu(),
        )
        return
    lines = ["🔑 <b>Твои ключи</b>\n"]
    for r in rows:
        status = "🚫 бан" if r["banned"] else ("✅ активен" if r["expires_at"] > int(time.time()) else "⌛ истёк")
        dt = datetime.fromtimestamp(r["expires_at"], timezone.utc).strftime("%Y-%m-%d %H:%M")
        lines.append(
            f"<code>{r['token']}</code>\n"
            f"  {r['tier'].upper()} · {status} · до {dt}"
        )
    await q.edit_message_text("\n".join(lines), reply_markup=back_menu(), parse_mode=ParseMode.HTML)
# ============================================================
# ADMIN
# ============================================================
def is_admin(user_id):
    return user_id in ADMIN_IDS


async def cmd_admin(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    if not is_admin(update.effective_user.id):
        return
    await update.message.reply_text(
        "🛠 <b>Админ-панель</b>",
        reply_markup=admin_menu(),
        parse_mode=ParseMode.HTML,
    )


async def cb_adm_stats(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    s = stats()
    text = (
        "📊 <b>Статистика</b>\n\n"
        f"Всего ключей: <b>{s['total']}</b>\n"
        f"  FREE: <b>{s['free']}</b>\n"
        f"  PREMIUM: <b>{s['premium']}</b>\n"
        f"Активных: <b>{s['active']}</b>\n"
        f"Забанено: <b>{s['banned']}</b>\n"
        f"Пользователей: <b>{s['users']}</b>"
    )
    await q.edit_message_text(text, reply_markup=admin_menu(), parse_mode=ParseMode.HTML)


async def cb_adm_keys(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    offset = int(q.data.split(":")[1])
    rows = list_keys(limit=5, offset=offset)
    if not rows:
        await q.edit_message_text("Ключей нет.", reply_markup=admin_menu())
        return
    lines = [f"🔑 <b>Ключи (с {offset + 1})</b>\n"]
    kb = []
    for r in rows:
        dt = datetime.fromtimestamp(r["expires_at"], timezone.utc).strftime("%Y-%m-%d %H:%M")
        status = "🚫" if r["banned"] else ("✅" if r["expires_at"] > int(time.time()) else "⌛")
        lines.append(f"{status} <code>{r['token']}</code> · {r['tier']} · {dt}")
        kb.append([InlineKeyboardButton(f"⚙ {r['token']}", callback_data=f"adm_key:{r['token']}")])
    nav = []
    if offset > 0:
        nav.append(InlineKeyboardButton("⬅️", callback_data=f"adm_keys:{max(0, offset - 5)}"))
    if len(rows) == 5:
        nav.append(InlineKeyboardButton("➡️", callback_data=f"adm_keys:{offset + 5}"))
    if nav:
        kb.append(nav)
    kb.append([InlineKeyboardButton("⬅️ Назад", callback_data="adm_menu")])
    await q.edit_message_text("\n".join(lines), reply_markup=InlineKeyboardMarkup(kb), parse_mode=ParseMode.HTML)


async def cb_adm_gen(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    tier = q.data.split(":")[1]
    token, expires = create_key(tier, None, "admin")
    dt = datetime.fromtimestamp(expires, timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    await q.edit_message_text(
        f"✅ Создан <b>{tier.upper()}</b> ключ:\n\n<code>{token}</code>\n\nдо {dt}",
        reply_markup=admin_menu(),
        parse_mode=ParseMode.HTML,
    )


async def cb_adm_key_actions(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    token = q.data.split(":")[1]
    row = find_key(token)
    if not row:
        await q.edit_message_text("Ключ не найден.", reply_markup=admin_menu())
        return
    dt = datetime.fromtimestamp(row["expires_at"], timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    text = (
        f"🔑 <code>{row['token']}</code>\n"
        f"Tier: <b>{row['tier']}</b>\n"
        f"Owner: <code>{row['owner_id']}</code> ({row['owner_name']})\n"
        f"HWID: <code>{row['hwid'] or '—'}</code>\n"
        f"Активаций осталось: <b>{row['activations_left']}</b>\n"
        f"До: <b>{dt}</b>\n"
        f"Бан: <b>{'да' if row['banned'] else 'нет'}</b>"
    )
    await q.edit_message_text(text, reply_markup=key_actions(token), parse_mode=ParseMode.HTML)


async def cb_adm_extend(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    parts = q.data.split(":")
    token, hours = parts[1], int(parts[2])
    extend_key(token, hours)
    await q.edit_message_text(
        f"✅ Продлено на {hours}ч: <code>{token}</code>",
        reply_markup=admin_menu(),
        parse_mode=ParseMode.HTML,
    )


async def cb_adm_ban(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    token = q.data.split(":")[1]
    revoke_key(token)
    await q.edit_message_text(
        f"🚫 Забанен: <code>{token}</code>",
        reply_markup=admin_menu(),
        parse_mode=ParseMode.HTML,
    )


async def cb_adm_unban(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    token = q.data.split(":")[1]
    unrevoke_key(token)
    await q.edit_message_text(
        f"✅ Разбанен: <code>{token}</code>",
        reply_markup=admin_menu(),
        parse_mode=ParseMode.HTML,
    )
# ============================================================
# BROADCAST
# ============================================================
async def cb_adm_broadcast(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    ctx.user_data["broadcast"] = True
    await q.edit_message_text(
        "📣 Отправь текст рассылки следующим сообщением.\n"
        "Отмена: /cancel",
        reply_markup=back_menu(),
    )


async def cmd_cancel(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    ctx.user_data.pop("broadcast", None)
    await update.message.reply_text("Отменено.", reply_markup=main_menu())


async def on_broadcast_text(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    if not ctx.user_data.get("broadcast"):
        return
    ctx.user_data.pop("broadcast")
    text = update.message.text
    con = db()
    users = con.execute("SELECT user_id FROM users").fetchall()
    con.close()
    sent, failed = 0, 0
    for row in users:
        try:
            await ctx.bot.send_message(chat_id=row["user_id"], text=text)
            sent += 1
            await asyncio.sleep(0.05)
        except Exception:
            failed += 1
    await update.message.reply_text(
        f"📣 Рассылка завершена.\nОтправлено: {sent}\nОшибок: {failed}"
    )
# ============================================================
# ROUTER + MAIN
# ============================================================
async def cb_help(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    text = (
        "📖 <b>Инструкция</b>\n\n"
        "1. Нажми <b>«ЗАБРАТЬ FREE ВЕРСИЮ»</b> — получишь ключ на 24 часа.\n"
        "2. Скопируй скрипт:\n"
        f"<code>loadstring(game:HttpGet(\"{LITE_URL}\"))()</code>\n"
        "3. Запусти в Delta, введи ключ в окне.\n\n"
        "💎 <b>Premium</b> — 30 дней, 5 активаций, расширенный функционал."
    )
    await q.edit_message_text(text, reply_markup=back_menu(), parse_mode=ParseMode.HTML)


async def cb_adm_menu(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    q = update.callback_query
    await q.answer()
    if not is_admin(q.from_user.id):
        return
    await q.edit_message_text("🛠 <b>Админ-панель</b>", reply_markup=admin_menu(), parse_mode=ParseMode.HTML)


async def on_unknown_text(update: Update, ctx: ContextTypes.DEFAULT_TYPE):
    if ctx.user_data.get("broadcast"):
        await on_broadcast_text(update, ctx)
        return
    text = update.message.text or ""
    if text.startswith("/"):
        return
    if text.startswith("ZXF-") or text.startswith("ZXP-"):
        row = find_key(text.strip())
        if not row:
            await update.message.reply_text("❌ Ключ не найден.", reply_markup=main_menu())
            return
        dt = datetime.fromtimestamp(row["expires_at"], timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
        status = "🚫 бан" if row["banned"] else ("✅ активен" if row["expires_at"] > int(time.time()) else "⌛ истёк")
        await update.message.reply_text(
            f"🔑 <code>{row['token']}</code>\n"
            f"Tier: <b>{row['tier']}</b>\n"
            f"Статус: <b>{status}</b>\n"
            f"До: <b>{dt}</b>\n"
            f"Активаций: <b>{row['activations_left']}</b>",
            reply_markup=main_menu(),
            parse_mode=ParseMode.HTML,
        )
        return
    await update.message.reply_text("Используй /start.", reply_markup=main_menu())


def main():
    db_init()
    app = Application.builder().token(BOT_TOKEN).build()

    app.add_handler(CommandHandler("start", start))
    app.add_handler(CommandHandler("help", cmd_help))
    app.add_handler(CommandHandler("admin", cmd_admin))
    app.add_handler(CommandHandler("cancel", cmd_cancel))

    app.add_handler(CallbackQueryHandler(cb_menu, pattern="^menu$"))
    app.add_handler(CallbackQueryHandler(cb_free_key, pattern="^free_key$"))
    app.add_handler(CallbackQueryHandler(cb_my_key, pattern="^my_key$"))
    app.add_handler(CallbackQueryHandler(cb_help, pattern="^help$"))

    app.add_handler(CallbackQueryHandler(cb_adm_stats, pattern="^adm_stats$"))
    app.add_handler(CallbackQueryHandler(cb_adm_keys, pattern="^adm_keys:"))
    app.add_handler(CallbackQueryHandler(cb_adm_gen, pattern="^adm_gen:"))
    app.add_handler(CallbackQueryHandler(cb_adm_key_actions, pattern="^adm_key:"))
    app.add_handler(CallbackQueryHandler(cb_adm_extend, pattern="^adm_ext:"))
    app.add_handler(CallbackQueryHandler(cb_adm_ban, pattern="^adm_ban:"))
    app.add_handler(CallbackQueryHandler(cb_adm_unban, pattern="^adm_unban:"))
    app.add_handler(CallbackQueryHandler(cb_adm_broadcast, pattern="^adm_broadcast$"))
    app.add_handler(CallbackQueryHandler(cb_adm_menu, pattern="^adm_menu$"))

    app.add_handler(MessageHandler(filters.TEXT & ~filters.COMMAND, on_unknown_text))

    print("[zeusx-bot] started")
    app.run_polling(allowed_updates=Update.ALL_TYPES)


if __name__ == "__main__":
    main()