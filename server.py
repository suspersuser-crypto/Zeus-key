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

# ==========================================
# НАСТРОЙКИ
# ==========================================
BOT_TOKEN = os.environ.get("BOT_TOKEN", "9002915128:AAGBiAw8tHHVlFYfL0QKV3C0-j99dScbX5U").strip()
DATABASE_URL = os.environ.get('DATABASE_URL', '').strip()
ADMIN_ID = int(os.environ.get("ADMIN_ID", "8882559913"))
ADMIN_LOGIN = os.environ.get("ADMIN_LOGIN", "zeuxelss")
ADMIN_PASSWORD = os.environ.get("ADMIN_PASSWORD", "z3uxint")
ADMIN_KEY = os.environ.get("ADMIN_KEY", "zeushack")
MAX_ACTIVATIONS = 50

app = Flask(__name__)
bot = telebot.TeleBot(BOT_TOKEN) if BOT_TOKEN and ":" in BOT_TOKEN else None

CURRENT_VERSIONS = {"lite": "3.4", "aggressive": "1.0", "free": "1.0"}
BASE_SCRIPT_URL = os.environ.get("BASE_SCRIPT_URL", "https://suspersuser-crypto.github.io/Zeus-key").rstrip("/")

@app.after_request
def add_cors_headers(response):
    response.headers['Access-Control-Allow-Origin'] = '*'
    response.headers['Access-Control-Allow-Methods'] = 'GET, POST, OPTIONS'
    response.headers['Access-Control-Allow-Headers'] = 'Content-Type'
    return response

CHECK_RATE = {}
failed_attempts = {}

def get_db():
    if not DATABASE_URL:
        raise Exception("DATABASE_URL is not set")
    url = DATABASE_URL
    if url.endswith('?'): url = url[:-1]
    if not url.endswith('sslmode=require'):
        if '?' in url: url = url.split('?')[0] + '?sslmode=require'
        else: url += '?sslmode=require'
    return psycopg2.connect(url)

def init_db():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                CREATE TABLE IF NOT EXISTS keys (
                    key TEXT PRIMARY KEY, expiry BIGINT NOT NULL, hwid TEXT,
                    used BOOLEAN DEFAULT FALSE, activated_at BIGINT, ip TEXT,
                    username TEXT, banned BOOLEAN DEFAULT FALSE,
                    last_hwid_reset BIGINT DEFAULT 0, version TEXT DEFAULT 'unknown',
                    tg_username TEXT DEFAULT '—', tg_id BIGINT DEFAULT 0,
                    referred_by TEXT DEFAULT NULL
                )
            """)
            cur.execute("CREATE TABLE IF NOT EXISTS settings (name TEXT PRIMARY KEY, value TEXT)")
            cur.execute("""
                CREATE TABLE IF NOT EXISTS activations (
                    id SERIAL PRIMARY KEY, key TEXT NOT NULL, hwid TEXT, ip TEXT,
                    username TEXT, version TEXT, activated_at BIGINT NOT NULL,
                    tg_username TEXT DEFAULT '—', tg_id BIGINT DEFAULT 0
                )
            """)
            cur.execute("CREATE TABLE IF NOT EXISTS promocodes (code TEXT PRIMARY KEY, days INTEGER NOT NULL, max_uses INTEGER NOT NULL, uses INTEGER DEFAULT 0)")
            cur.execute("CREATE TABLE IF NOT EXISTS bot_users (tg_id BIGINT PRIMARY KEY, username TEXT, first_name TEXT, promo_used TEXT, join_date BIGINT NOT NULL, last_seen BIGINT NOT NULL)")
            cur.execute("CREATE TABLE IF NOT EXISTS temp_admins (login TEXT PRIMARY KEY, password TEXT NOT NULL, expires_at BIGINT NOT NULL, last_ip TEXT DEFAULT '—', last_agent TEXT DEFAULT '—', last_login BIGINT DEFAULT 0)")
            cur.execute("CREATE TABLE IF NOT EXISTS referrals (referrer_key TEXT NOT NULL, new_key TEXT PRIMARY KEY, created_at BIGINT NOT NULL)")
            cur.execute("SELECT value FROM settings WHERE name='activations_left'")
            if cur.fetchone() is None:
                cur.execute("INSERT INTO settings (name, value) VALUES ('activations_left', %s)", (str(MAX_ACTIVATIONS),))
        conn.commit()

def get_activations_left():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT value FROM settings WHERE name='activations_left'")
            row = cur.fetchone()
            return int(row[0]) if row else 0

def get_client_ip():
    if request.headers.get('X-Forwarded-For'):
        return request.headers.get('X-Forwarded-For').split(',')[0].strip()
    return request.remote_addr or "unknown"

def is_blocked(ip):
    if ip not in failed_attempts: return False
    return failed_attempts[ip].get("count", 0) >= 3

def register_fail(ip):
    if ip not in failed_attempts: failed_attempts[ip] = {"count": 0}
    failed_attempts[ip]["count"] += 1

def check_admin_auth():
    ip = get_client_ip()
    if is_blocked(ip): return False, "banned_ip"
    login = request.args.get('login', '')
    pwd = request.args.get('pwd', '')
    
    if ADMIN_PASSWORD and login == ADMIN_LOGIN and pwd == ADMIN_PASSWORD:
        return True, "ok"
        
    try:
        with get_db() as conn:
            with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                cur.execute("SELECT * FROM temp_admins WHERE login=%s AND password=%s", (login, pwd))
                temp = cur.fetchone()
                if temp:
                    if time.time() < temp["expires_at"]:
                        cur.execute("UPDATE temp_admins SET last_ip=%s, last_login=%s WHERE login=%s", (ip, int(time.time()), login))
                        conn.commit()
                        return True, "ok"
                    else:
                        cur.execute("DELETE FROM temp_admins WHERE login=%s", (login,))
                        conn.commit()
                        return False, "expired"
    except: pass
    register_fail(ip)
    return False, "wrong_credentials"

def check_root_auth():
    login = request.args.get('login', '')
    pwd = request.args.get('pwd', '')
    return bool(ADMIN_PASSWORD and login == ADMIN_LOGIN and pwd == ADMIN_PASSWORD)

def check_rate_limit(ip):
    now = time.time()
    if ip in CHECK_RATE: CHECK_RATE[ip] = [t for t in CHECK_RATE[ip] if now - t < 60]
    else: CHECK_RATE[ip] = []
    if len(CHECK_RATE[ip]) >= 30: return False
    CHECK_RATE[ip].append(now)
    return True
@app.route('/')
def index():
    return "Zeus-X v3.4 keygate is running (postgres)"

@app.route('/version')
def version():
    ver_type = request.args.get('type', 'lite').lower()
    if ver_type not in CURRENT_VERSIONS:
        return jsonify({"ok": False, "reason": "unknown_type"})
    url = f"{BASE_SCRIPT_URL}/cheat-{ver_type}.lua"
    return jsonify({"ok": True, "version": CURRENT_VERSIONS[ver_type], "url": url})

@app.route('/check')
def check():
    token = request.args.get('token', '').strip()
    hwid = request.args.get('hwid', '').strip()
    username = request.args.get('username', '').strip()
    version = request.args.get('ver', 'unknown').strip()
    tg_username = request.args.get('tg_username', '—').strip()
    tg_id = int(request.args.get('tg_id', 0))
    ip = get_client_ip()

    if token != ADMIN_KEY and not check_rate_limit(ip):
        return jsonify({"ok": False, "reason": "too_many_attempts"})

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

            cur.execute("SELECT value FROM settings WHERE name='activations_left'")
            row = cur.fetchone()
            activations_left = int(row["value"]) if row else 0

            if not info["used"]:
                if activations_left <= 0:
                    return jsonify({"ok": False, "reason": "no_activations"})
                now = int(time.time())
                cur.execute("UPDATE keys SET used=TRUE, hwid=%s, activated_at=%s, ip=%s, username=%s, version=%s, tg_username=%s, tg_id=%s WHERE key=%s",
                            (hwid, now, ip, username, version, tg_username, tg_id, token))
                cur.execute("INSERT INTO activations (key, hwid, ip, username, version, activated_at, tg_username, tg_id) VALUES (%s, %s, %s, %s, %s, %s, %s, %s)",
                            (token, hwid, ip, username, version, now, tg_username, tg_id))
                cur.execute("UPDATE settings SET value=%s WHERE name='activations_left'", (str(activations_left - 1),))
                activations_left -= 1
            else:
                cur.execute("UPDATE keys SET username=%s, tg_username=%s, tg_id=%s, ip=%s WHERE key=%s", (username, tg_username, tg_id, ip, token))
            conn.commit()

    return jsonify({
        "ok": True,
        "left": int(info["expiry"] - time.time()),
        "activations_left": activations_left,
    })

@app.route('/referral/info')
def referral_info():
    token = request.args.get('token', '').strip()
    if not token: return jsonify({"ok": False, "reason": "no_token"})
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys WHERE key=%s", (token,))
            if not cur.fetchone(): return jsonify({"ok": False, "reason": "invalid_key"})
            cur.execute("SELECT COUNT(*) as c FROM referrals WHERE referrer_key=%s", (token,))
            count = cur.fetchone()["c"]
            return jsonify({"ok": True, "count": count, "earned_days": count * 3})

@app.route('/referral/apply')
def referral_apply():
    new_token = request.args.get('new_token', '').strip()
    referrer_token = request.args.get('referrer', '').strip()
    if not new_token or not referrer_token: return jsonify({"ok": False, "reason": "empty"})
    if new_token == referrer_token: return jsonify({"ok": False, "reason": "same_key"})
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys WHERE key=%s", (referrer_token,))
            if not cur.fetchone(): return jsonify({"ok": False, "reason": "invalid_referrer"})
            cur.execute("SELECT * FROM keys WHERE key=%s AND referred_by IS NOT NULL", (new_token,))
            if cur.fetchone(): return jsonify({"ok": False, "reason": "already_referred"})
            now = int(time.time())
            cur.execute("INSERT INTO referrals (referrer_key, new_key, created_at) VALUES (%s, %s, %s)", (referrer_token, new_token, now))
            cur.execute("UPDATE keys SET referred_by=%s WHERE key=%s", (referrer_token, new_token))
            cur.execute("UPDATE keys SET expiry = expiry + 259200 WHERE key=%s", (referrer_token,))
            conn.commit()
    return jsonify({"ok": True, "bonus_days": 3})

@app.route('/user/info')
def user_info():
    token = request.args.get('token', '').strip()
    if not token: return jsonify({"ok": False, "reason": "empty"})
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys WHERE key=%s", (token,))
            info = cur.fetchone()
            if not info: return jsonify({"ok": False, "reason": "invalid"})
            now = time.time()
            return jsonify({
                "ok": True, "key": info["key"], "banned": info["banned"],
                "used": info["used"], "expired": now > info["expiry"], 
                "days_left": max(0, int((info["expiry"] - now) / 86400)), "hwid": info["hwid"]
            })

@app.route('/redeem_promo')
def redeem_promo():
    token = request.args.get('token', '').strip()
    code = request.args.get('code', '').strip().upper()
    if not token or not code: return jsonify({"ok": False, "reason": "empty"})
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys WHERE key=%s", (token,))
            info = cur.fetchone()
            if not info: return jsonify({"ok": False, "reason": "invalid_key"})
            if info["banned"]: return jsonify({"ok": False, "reason": "banned"})
            
            cur.execute("SELECT * FROM promocodes WHERE code=%s", (code,))
            promo = cur.fetchone()
            if not promo: return jsonify({"ok": False, "reason": "invalid_promo"})
            if promo["uses"] >= promo["max_uses"]: return jsonify({"ok": False, "reason": "promo_exhausted"})
            
            cur.execute("UPDATE promocodes SET uses = uses + 1 WHERE code=%s", (code,))
            cur.execute("UPDATE keys SET expiry = expiry + %s WHERE key=%s", (promo["days"] * 86400, token))
            conn.commit()
            return jsonify({"ok": True, "days": promo["days"]})
@app.route('/admin/login')
def admin_login():
    ok, reason = check_admin_auth()
    if ok: return jsonify({"ok": True})
    return jsonify({"ok": False, "reason": reason})

@app.route('/admin/keys')
def admin_keys():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    now = time.time()
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM keys ORDER BY used ASC, expiry DESC")
            rows = cur.fetchall()
    result = []
    for info in rows:
        expired = now > info["expiry"]
        used = info["used"]
        banned = info["banned"]
        status = "red" if (banned or expired) else ("green" if used else "grey")
        result.append({
            "key": info["key"], "status": status, "used": used, "banned": banned,
            "expired": expired, "hwid": info["hwid"], "activated_at": info["activated_at"],
            "ip": info["ip"], "username": info["username"], "expiry": info["expiry"],
            "days_left": max(0, int((info["expiry"] - now) / 86400)),
            "version": info.get("version") or "unknown",
            "tg_username": info.get("tg_username") or "—",
            "tg_id": info.get("tg_id") or 0,
        })
    return jsonify({"ok": True, "activations_left": get_activations_left(), "total_keys": len(rows), "keys": result})

@app.route('/admin/generate_keys')
def admin_generate_keys():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    now = int(time.time())
    def part(n): return ''.join(random.choices(string.ascii_uppercase + string.digits, k=n))
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("DELETE FROM keys WHERE used=FALSE AND version != 'admin'")
            cur.execute("UPDATE settings SET value='50' WHERE name='activations_left'")
            for _ in range(50):
                key = f"VANTA-{part(4)}-{part(4)}-{part(4)}"
                days = random.randint(1, 30)
                cur.execute("INSERT INTO keys (key, expiry, used, banned, version) VALUES (%s, %s, false, false, 'unknown') ON CONFLICT (key) DO NOTHING", (key, now + days * 86400))
        conn.commit()
    return jsonify({"ok": True})

@app.route('/admin/wipe_keys')
def admin_wipe_keys():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("DELETE FROM keys WHERE version != 'admin'")
        conn.commit()
    return jsonify({"ok": True})

@app.route('/admin/activations')
def admin_activations():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM activations ORDER BY activated_at DESC LIMIT 200")
            rows = cur.fetchall()
    return jsonify({"ok": True, "activations": rows})

@app.route('/admin/bot_users')
def admin_bot_users():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    with get_db() as conn:
        with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
            cur.execute("SELECT * FROM bot_users ORDER BY join_date DESC")
            rows = cur.fetchall()
    return jsonify({"ok": True, "users": rows})

@app.route('/admin/create_promo')
def admin_create_promo():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    code = request.args.get('code', '').strip().upper()
    days = int(request.args.get('days', '3'))
    max_uses = int(request.args.get('max_uses', '10'))
    if not code: return jsonify({"ok": False, "reason": "empty_code"})
    with get_db() as conn:
        with conn.cursor() as cur:
            try:
                cur.execute("INSERT INTO promocodes (code, days, max_uses, uses) VALUES (%s, %s, %s, 0)", (code, days, max_uses))
                conn.commit()
                return jsonify({"ok": True, "code": code})
            except psycopg2.errors.UniqueViolation:
                conn.rollback()
                return jsonify({"ok": False, "reason": "code_exists"})

@app.route('/admin/stats')
def admin_stats():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    now = time.time()
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT COUNT(*) FROM keys"); total = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM keys WHERE used=TRUE"); used = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM keys WHERE used=TRUE AND banned=FALSE AND expiry > %s", (now,)); active = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM keys WHERE banned=TRUE"); banned = cur.fetchone()[0]
            cur.execute("SELECT COUNT(*) FROM activations WHERE activated_at > %s", (now - 86400,)); act_today = cur.fetchone()[0]
    return jsonify({"ok": True, "activations_left": get_activations_left(), "total_keys": total, "used_keys": used, "active_keys": active, "banned_keys": banned, "activations_today": act_today})

@app.route('/admin/ban')
def admin_ban():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    key = request.args.get('key', '')
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("UPDATE keys SET banned=TRUE WHERE key=%s", (key,))
        conn.commit()
    return jsonify({"ok": True})

@app.route('/admin/unban')
def admin_unban():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    key = request.args.get('key', '')
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("UPDATE keys SET banned=FALSE WHERE key=%s", (key,))
        conn.commit()
    return jsonify({"ok": True})

@app.route('/admin/reset_hwid')
def admin_reset_hwid():
    ok, reason = check_admin_auth()
    if not ok: return jsonify({"ok": False, "reason": reason})
    key = request.args.get('key', '')
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("UPDATE keys SET hwid=NULL, used=FALSE WHERE key=%s", (key,))
        conn.commit()
    return jsonify({"ok": True})

# ==========================================
# 3. ЛОГИКА БОТА
# ==========================================
def main_menu():
    markup = types.InlineKeyboardMarkup(row_width=1)
    markup.add(types.InlineKeyboardButton("🎁 ЗАБРАТЬ FREE ВЕРСИЮ", callback_data="get_free"))
    markup.add(types.InlineKeyboardButton("💎 КУПИТЬ PREMIUM", url="https://zeus-key-mjep.onrender.com/"))
    return markup

if bot:
    @bot.message_handler(commands=['start'])
    def start(message):
        text = f"⚡️ <b>ZEUS-X</b> ⚡️\n\n👤 Привет, <b>{message.from_user.first_name}</b>!\n\nВыбери действие:"
        bot.send_message(message.chat.id, text, reply_markup=main_menu(), parse_mode="HTML")

    @bot.callback_query_handler(func=lambda call: call.data == "get_free")
    def callback_get_free(call):
        bot.answer_callback_query(call.id, "Генерирую... ⏳")
        user_id = call.from_user.id
        try:
            with get_db() as conn:
                with conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor) as cur:
                    cur.execute("SELECT * FROM keys WHERE tg_id=%s AND version='free'", (user_id,))
                    existing = cur.fetchone()
                    if existing:
                        text = f"⚠️ Ты уже получал FREE ключ:\n<code>{existing['key']}</code>"
                    else:
                        new_key = f"FREE-{''.join(random.choices(string.ascii_uppercase + string.digits, k=4))}-{''.join(random.choices(string.ascii_uppercase + string.digits, k=4))}"
                        now = int(time.time())
                        cur.execute("INSERT INTO keys (key, expiry, used, banned, version, tg_id, tg_username, username) VALUES (%s, %s, false, false, 'free', %s, %s, %s)", (new_key, now + (30 * 86400), user_id, call.from_user.username, call.from_user.first_name))
                        conn.commit()
                        text = f"🎁 <b>ТВОЙ FREE КЛЮЧ:</b>\n\n<code>{new_key}</code>\n\nВставь его на сайте."
        except Exception as e:
            text = f"❌ Ошибка: {e}"
        markup = types.InlineKeyboardMarkup()
        markup.add(types.InlineKeyboardButton("⬅️ Назад", callback_data="back_menu"))
        bot.edit_message_text(text, call.message.chat.id, call.message.message_id, reply_markup=markup, parse_mode="HTML")

    @bot.callback_query_handler(func=lambda call: call.data == "back_menu")
    def callback_back(call):
        bot.edit_message_text("⚡️ Главное меню:", call.message.chat.id, call.message.message_id, reply_markup=main_menu(), parse_mode="HTML")

def run_bot():
    print("[Bot] Запущен в фоне...")
    bot.infinity_polling()

# ==========================================
# 4. СТАРТ СЕРВЕРА
# ==========================================
try:
    init_db()
    print("[zeusx] database initialized")
    if bot: threading.Thread(target=run_bot, daemon=True).start()
except Exception as e:
    print("[init_db error]", e)

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)