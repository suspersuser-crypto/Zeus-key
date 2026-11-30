// Zeus-X keygate web server — the Flask app in server.py, on Node for Prisma
// Compute. Same routes, same SQL, same responses; the database connection and
// the admin secrets arrive through the service declaration, not the environment.
import http from "node:http";
import fs from "node:fs";
import os from "node:os";
import { Pool } from "pg";
import service from "./service.mjs";

const { db } = service.load();
const input = service.input();
const ADMIN_KEY = input.adminKey.expose();
const ADMIN_PASSWORD = input.adminPassword.expose();

const ADMIN_LOGIN = "admin";
const MAX_ACTIVATIONS = 50;
const BASE_SCRIPT_URL = "https://suspersuser-crypto.github.io/Zeus-key".replace(/\/+$/, "");

const START_TIME = Date.now() / 1000;

const CURRENT_VERSIONS = {
  lite: "3.4",
  aggressive: "1.0",
};

const CHECK_COUNTER = { total: 0, ok: 0, fail: 0 };
const DOWNLOAD_COUNTER = { full: 0, lite: 0, aggressive: 0 };

// int8 columns come back as strings from pg; the Flask app saw Python ints.
const BIGINT_FIELDS = new Set([
  "expiry", "activated_at", "tg_id", "checked_at", "downloaded_at",
  "join_date", "last_seen", "expires_at", "last_login", "last_hwid_reset",
]);

function fixRow(row) {
  const out = { ...row };
  for (const k of Object.keys(out)) {
    if (BIGINT_FIELDS.has(k) && out[k] !== null && out[k] !== undefined) out[k] = Number(out[k]);
  }
  return out;
}
function fixRows(rows) {
  return rows.map(fixRow);
}

const pool = new Pool({
  connectionString: db.url,
  max: 3,
  idleTimeoutMillis: 10000,
  connectionTimeoutMillis: 15000,
});
pool.on("error", (err) => console.log("[pg pool error]", err.message));

process.on("uncaughtException", (err) => console.log("[uncaughtException]", err));
process.on("unhandledRejection", (err) => console.log("[unhandledRejection]", err));

// `with get_db() as conn:` in the Flask app: one transaction per request path,
// committed on success.
async function withTx(fn) {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const result = await fn(client);
    await client.query("COMMIT");
    return result;
  } catch (err) {
    try { await client.query("ROLLBACK"); } catch {}
    throw err;
  } finally {
    client.release();
  }
}

async function initDb() {
  await withTx(async (cur) => {
    await cur.query(`
      CREATE TABLE IF NOT EXISTS keys (
        key TEXT PRIMARY KEY, expiry BIGINT NOT NULL, hwid TEXT,
        used BOOLEAN DEFAULT FALSE, activated_at BIGINT, ip TEXT,
        username TEXT, banned BOOLEAN DEFAULT FALSE,
        last_hwid_reset BIGINT DEFAULT 0, version TEXT DEFAULT 'unknown',
        tg_username TEXT DEFAULT '—', tg_id BIGINT DEFAULT 0,
        referred_by TEXT DEFAULT NULL
      )
    `);
    await cur.query("CREATE TABLE IF NOT EXISTS settings (name TEXT PRIMARY KEY, value TEXT)");
    await cur.query(`
      CREATE TABLE IF NOT EXISTS activations (
        id SERIAL PRIMARY KEY, key TEXT NOT NULL, hwid TEXT, ip TEXT,
        username TEXT, version TEXT, activated_at BIGINT NOT NULL,
        tg_username TEXT DEFAULT '—', tg_id BIGINT DEFAULT 0
      )
    `);
    await cur.query(`
      CREATE TABLE IF NOT EXISTS check_log (
        id SERIAL PRIMARY KEY, key TEXT, hwid TEXT, ip TEXT,
        username TEXT, version TEXT, checked_at BIGINT NOT NULL
      )
    `);
    await cur.query(`
      CREATE TABLE IF NOT EXISTS downloads (
        id SERIAL PRIMARY KEY, version TEXT NOT NULL, ip TEXT, downloaded_at BIGINT NOT NULL
      )
    `);
    await cur.query(`
      CREATE TABLE IF NOT EXISTS promocodes (
        code TEXT PRIMARY KEY, days INTEGER NOT NULL,
        max_uses INTEGER NOT NULL, uses INTEGER DEFAULT 0
      )
    `);
    await cur.query(`
      CREATE TABLE IF NOT EXISTS bot_users (
        tg_id BIGINT PRIMARY KEY, username TEXT, first_name TEXT,
        promo_used TEXT, join_date BIGINT NOT NULL, last_seen BIGINT NOT NULL
      )
    `);
    await cur.query(`
      CREATE TABLE IF NOT EXISTS temp_admins (
        login TEXT PRIMARY KEY, password TEXT NOT NULL, expires_at BIGINT NOT NULL,
        last_ip TEXT DEFAULT '—', last_agent TEXT DEFAULT '—', last_login BIGINT DEFAULT 0
      )
    `);
    await cur.query(`
      CREATE TABLE IF NOT EXISTS referrals (
        referrer_key TEXT NOT NULL,
        new_key TEXT PRIMARY KEY,
        created_at BIGINT NOT NULL
      )
    `);
    const settingsRow = await cur.query("SELECT value FROM settings WHERE name='activations_left'");
    if (settingsRow.rows.length === 0) {
      await cur.query("INSERT INTO settings (name, value) VALUES ('activations_left', $1)", [String(MAX_ACTIVATIONS)]);
    }
    const alters = [
      "ALTER TABLE keys ADD COLUMN IF NOT EXISTS last_hwid_reset BIGINT DEFAULT 0",
      "ALTER TABLE keys ADD COLUMN IF NOT EXISTS version TEXT DEFAULT 'unknown'",
      "ALTER TABLE keys ADD COLUMN IF NOT EXISTS tg_username TEXT DEFAULT '—'",
      "ALTER TABLE keys ADD COLUMN IF NOT EXISTS tg_id BIGINT DEFAULT 0",
      "ALTER TABLE keys ADD COLUMN IF NOT EXISTS referred_by TEXT DEFAULT NULL",
      "ALTER TABLE activations ADD COLUMN IF NOT EXISTS tg_username TEXT DEFAULT '—'",
      "ALTER TABLE activations ADD COLUMN IF NOT EXISTS tg_id BIGINT DEFAULT 0",
      "ALTER TABLE temp_admins ADD COLUMN IF NOT EXISTS last_ip TEXT DEFAULT '—'",
      "ALTER TABLE temp_admins ADD COLUMN IF NOT EXISTS last_agent TEXT DEFAULT '—'",
      "ALTER TABLE temp_admins ADD COLUMN IF NOT EXISTS last_login BIGINT DEFAULT 0",
      "CREATE INDEX IF NOT EXISTS idx_check_log_time ON check_log (checked_at)",
      "CREATE INDEX IF NOT EXISTS idx_downloads_time ON downloads (downloaded_at)",
    ];
    for (const alter of alters) {
      try { await cur.query(alter); } catch {}
    }
  });
}

async function getActivationsLeft() {
  const { rows } = await pool.query("SELECT value FROM settings WHERE name='activations_left'");
  return rows[0] ? parseInt(rows[0].value, 10) : 0;
}

function part(n) {
  const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  let s = "";
  for (let i = 0; i < n; i++) s += chars[Math.floor(Math.random() * chars.length)];
  return s;
}
function generateRandomKey() {
  return `VANTA-${part(4)}-${part(4)}-${part(4)}`;
}

function getClientIp(req) {
  const fwd = req.headers["x-forwarded-for"];
  if (fwd) return String(fwd).split(",")[0].trim();
  return req.socket.remoteAddress || "unknown";
}

const CHECK_RATE = new Map();
const CHECK_LIMIT_PER_MIN = 30;
const CHECK_BLOCK_SEC = 60;

function checkRateLimit(ip) {
  const now = Date.now() / 1000;
  const times = (CHECK_RATE.get(ip) || []).filter((t) => now - t < CHECK_BLOCK_SEC);
  if (times.length >= CHECK_LIMIT_PER_MIN) {
    CHECK_RATE.set(ip, times);
    return false;
  }
  times.push(now);
  CHECK_RATE.set(ip, times);
  return true;
}

const failedAttempts = new Map();
const MAX_FAILED = 3;

function isBlocked(ip) {
  const info = failedAttempts.get(ip);
  return info ? info.count >= MAX_FAILED : false;
}
function registerFail(ip) {
  const info = failedAttempts.get(ip) || { count: 0 };
  info.count += 1;
  failedAttempts.set(ip, info);
}

async function checkAdminAuth(req, q, ip) {
  const userAgent = String(req.headers["user-agent"] || "Unknown").slice(0, 100);
  if (isBlocked(ip)) return [false, "banned_ip"];
  const login = q.get("login") || "";
  const pwd = q.get("pwd") || "";

  if (ADMIN_PASSWORD && login === ADMIN_LOGIN && pwd === ADMIN_PASSWORD) {
    return [true, "ok"];
  }

  try {
    return await withTx(async (cur) => {
      const { rows } = await cur.query("SELECT * FROM temp_admins WHERE login=$1 AND password=$2", [login, pwd]);
      const temp = rows[0];
      if (temp) {
        if (Date.now() / 1000 < Number(temp.expires_at)) {
          await cur.query("UPDATE temp_admins SET last_ip=$1, last_agent=$2, last_login=$3 WHERE login=$4", [ip, userAgent, Math.floor(Date.now() / 1000), login]);
          return [true, "ok"];
        } else {
          await cur.query("DELETE FROM temp_admins WHERE login=$1", [login]);
          return [false, "expired"];
        }
      }
      return null;
    }).then((r) => r ?? [false, null]);
  } catch {}

  registerFail(ip);
  return [false, "wrong_credentials"];
}

function checkRootAuth(q) {
  const login = q.get("login") || "";
  const pwd = q.get("pwd") || "";
  return Boolean(ADMIN_PASSWORD && login === ADMIN_LOGIN && pwd === ADMIN_PASSWORD);
}

// ---- routes -------------------------------------------------------------

const routes = new Map();
function route(path, handler) {
  routes.set(path, handler);
}

route("/", () => ({ text: "Zeus-X v3.4 keygate is running (postgres)" }));

route("/version", (q) => {
  const verType = (q.get("type") || "lite").toLowerCase();
  if (!(verType in CURRENT_VERSIONS)) return { json: { ok: false, reason: "unknown_type" } };
  return {
    json: { ok: true, version: CURRENT_VERSIONS[verType], url: `${BASE_SCRIPT_URL}/cheat-${verType}.lua` },
  };
});

route("/check", async (q, ip) => {
  const token = (q.get("token") || "").trim();
  const hwid = (q.get("hwid") || "").trim();
  const username = (q.get("username") || "").trim();
  const version = (q.get("ver") || "unknown").trim();
  const tgUsername = (q.get("tg_username") || "—").trim();
  const tgId = parseInt(q.get("tg_id") || "0", 10) || 0;

  if (token !== ADMIN_KEY && !checkRateLimit(ip)) {
    return { json: { ok: false, reason: "too_many_attempts" } };
  }

  CHECK_COUNTER.total += 1;

  if (token === ADMIN_KEY) {
    CHECK_COUNTER.ok += 1;
    return { json: { ok: true, left: 9999999999, admin: true } };
  }

  return withTx(async (cur) => {
    const { rows } = await cur.query("SELECT * FROM keys WHERE key=$1", [token]);
    const info = rows[0];
    if (!info) return { json: { ok: false, reason: "invalid" } };
    if (info.banned) return { json: { ok: false, reason: "banned" } };
    if (info.hwid && info.hwid !== hwid) return { json: { ok: false, reason: "hwid_mismatch" } };
    if (Date.now() / 1000 > Number(info.expiry)) return { json: { ok: false, reason: "expired" } };

    const sres = await cur.query("SELECT value FROM settings WHERE name='activations_left'");
    let activationsLeft = sres.rows[0] ? parseInt(sres.rows[0].value, 10) : 0;

    if (!info.used) {
      if (activationsLeft <= 0) return { json: { ok: false, reason: "no_activations" } };
      const now = Math.floor(Date.now() / 1000);
      await cur.query(
        "UPDATE keys SET used=TRUE, hwid=$1, activated_at=$2, ip=$3, username=$4, version=$5, tg_username=$6, tg_id=$7 WHERE key=$8",
        [hwid, now, ip, username, version, tgUsername, tgId, token]
      );
      await cur.query(
        "INSERT INTO activations (key, hwid, ip, username, version, activated_at, tg_username, tg_id) VALUES ($1, $2, $3, $4, $5, $6, $7, $8)",
        [token, hwid, ip, username, version, now, tgUsername, tgId]
      );
      await cur.query("UPDATE settings SET value=$1 WHERE name='activations_left'", [String(activationsLeft - 1)]);
      activationsLeft -= 1;
    } else {
      await cur.query(
        "UPDATE keys SET username=$1, tg_username=$2, tg_id=$3, ip=$4 WHERE key=$5",
        [username, tgUsername, tgId, ip, token]
      );
    }

    return {
      json: {
        ok: true,
        left: Math.trunc(Number(info.expiry) - Date.now() / 1000),
        activations_left: activationsLeft,
      },
    };
  });
});

route("/referral/info", async (q) => {
  const token = (q.get("token") || "").trim();
  if (!token) return { json: { ok: false, reason: "no_token" } };
  return withTx(async (cur) => {
    const key = await cur.query("SELECT * FROM keys WHERE key=$1", [token]);
    if (key.rows.length === 0) return { json: { ok: false, reason: "invalid_key" } };
    const count = await cur.query("SELECT COUNT(*) as c FROM referrals WHERE referrer_key=$1", [token]);
    const n = Number(count.rows[0].c);
    return { json: { ok: true, count: n, earned_days: n * 3 } };
  });
});

route("/referral/apply", async (q) => {
  const newToken = (q.get("new_token") || "").trim();
  const referrerToken = (q.get("referrer") || "").trim();
  if (!newToken || !referrerToken) return { json: { ok: false, reason: "empty" } };
  if (newToken === referrerToken) return { json: { ok: false, reason: "same_key" } };
  return withTx(async (cur) => {
    const ref = await cur.query("SELECT * FROM keys WHERE key=$1", [referrerToken]);
    if (ref.rows.length === 0) return { json: { ok: false, reason: "invalid_referrer" } };
    const used = await cur.query("SELECT * FROM keys WHERE key=$1 AND referred_by IS NOT NULL", [newToken]);
    if (used.rows.length > 0) return { json: { ok: false, reason: "already_referred" } };
    const now = Math.floor(Date.now() / 1000);
    await cur.query("INSERT INTO referrals (referrer_key, new_key, created_at) VALUES ($1, $2, $3)", [referrerToken, newToken, now]);
    await cur.query("UPDATE keys SET referred_by=$1 WHERE key=$2", [referrerToken, newToken]);
    await cur.query("UPDATE keys SET expiry = expiry + 259200 WHERE key=$1", [referrerToken]);
    return { json: { ok: true, bonus_days: 3 } };
  });
});

route("/admin/login", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  return ok ? { json: { ok: true } } : { json: { ok: false, reason } };
});

route("/admin/keys", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const now = Date.now() / 1000;
  const { rows } = await pool.query("SELECT * FROM keys ORDER BY used ASC, expiry DESC");
  const result = fixRows(rows).map((info) => {
    const expired = now > info.expiry;
    const used = info.used;
    const banned = info.banned;
    const status = banned || expired ? "red" : used ? "green" : "grey";
    return {
      key: info.key, status, used, banned,
      expired, hwid: info.hwid, activated_at: info.activated_at,
      ip: info.ip, username: info.username, expiry: info.expiry,
      days_left: Math.max(0, Math.trunc((info.expiry - now) / 86400)),
      version: info.version || "unknown",
      tg_username: info.tg_username || "—",
      tg_id: info.tg_id || 0,
    };
  });
  return {
    json: {
      ok: true,
      activations_left: await getActivationsLeft(),
      total_keys: rows.length,
      keys: result,
    },
  };
});

route("/admin/activations", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const { rows } = await pool.query("SELECT * FROM activations ORDER BY activated_at DESC LIMIT 200");
  return { json: { ok: true, activations: fixRows(rows) } };
});

route("/admin/bot_users", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const { rows } = await pool.query("SELECT * FROM bot_users ORDER BY join_date DESC");
  return { json: { ok: true, users: fixRows(rows) } };
});

route("/admin/create_promo", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const code = (q.get("code") || "").trim().toUpperCase();
  const days = parseInt(q.get("days") || "3", 10);
  const maxUses = parseInt(q.get("max_uses") || "10", 10);
  if (!code) return { json: { ok: false, reason: "empty_code" } };
  try {
    await withTx(async (cur) => {
      await cur.query("INSERT INTO promocodes (code, days, max_uses, uses) VALUES ($1, $2, $3, 0)", [code, days, maxUses]);
    });
    return { json: { ok: true, code } };
  } catch (err) {
    if (err && err.code === "23505") return { json: { ok: false, reason: "code_exists" } };
    throw err;
  }
});

route("/admin/stats", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const now = Date.now() / 1000;
  const nowSql = Math.floor(now);
  return withTx(async (cur) => {
    const one = async (sql, params) => Number(Object.values((await cur.query(sql, params)).rows[0])[0]);
    const total = await one("SELECT COUNT(*) FROM keys");
    const used = await one("SELECT COUNT(*) FROM keys WHERE used=TRUE");
    const active = await one("SELECT COUNT(*) FROM keys WHERE used=TRUE AND banned=FALSE AND expiry > $1", [nowSql]);
    const banned = await one("SELECT COUNT(*) FROM keys WHERE banned=TRUE");
    const actToday = await one("SELECT COUNT(*) FROM activations WHERE activated_at > $1", [nowSql - 86400]);
    const actWeek = await one("SELECT COUNT(*) FROM activations WHERE activated_at > $1", [nowSql - 7 * 86400]);
    const online5min = await one("SELECT COUNT(DISTINCT hwid) FROM check_log WHERE checked_at > $1", [nowSql - 300]);
    // Same client as the transaction: a second pool connection while the
    // transaction is open wedges the local Postgres emulator's shared session.
    const activationsLeft = await one("SELECT value FROM settings WHERE name='activations_left'").then((v) => parseInt(String(v), 10) || 0);
    return {
      json: {
        ok: true,
        activations_left: activationsLeft,
        total_keys: total, used_keys: used,
        active_keys: active, banned_keys: banned,
        activations_today: actToday,
        activations_week: actWeek,
        online_5min: online5min,
      },
    };
  });
});

route("/admin/ban", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const key = q.get("key") || "";
  await withTx(async (cur) => {
    await cur.query("UPDATE keys SET banned=TRUE WHERE key=$1", [key]);
  });
  return { json: { ok: true } };
});

route("/admin/unban", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const key = q.get("key") || "";
  await withTx(async (cur) => {
    await cur.query("UPDATE keys SET banned=FALSE WHERE key=$1", [key]);
  });
  return { json: { ok: true } };
});

route("/admin/reset_hwid", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const key = q.get("key") || "";
  await withTx(async (cur) => {
    await cur.query("UPDATE keys SET hwid=NULL, used=FALSE, last_hwid_reset=0 WHERE key=$1", [key]);
  });
  return { json: { ok: true } };
});

route("/admin/blocked_ips", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const blockedList = [];
  for (const [addr, data] of failedAttempts) {
    if (data.count >= MAX_FAILED) blockedList.push({ ip: addr, attempts: data.count });
  }
  return { json: { ok: true, blocked: blockedList } };
});

route("/admin/unblock_ip", async (q, ip, req) => {
  const [ok, reason] = await checkAdminAuth(req, q, ip);
  if (!ok) return { json: { ok: false, reason } };
  const addr = q.get("ip") || "";
  failedAttempts.delete(addr);
  return { json: { ok: true } };
});

route("/redeem_promo", async (q, ip, req) => {
  const token = (q.get("token") || "").trim();
  const code = (q.get("code") || "").trim().toUpperCase();
  if (!token || !code) return { json: { ok: false, reason: "empty" } };
  return withTx(async (cur) => {
    const key = await cur.query("SELECT * FROM keys WHERE key=$1", [token]);
    const info = key.rows[0];
    if (!info) return { json: { ok: false, reason: "invalid_key" } };
    if (info.banned) return { json: { ok: false, reason: "banned" } };

    const promoRes = await cur.query("SELECT * FROM promocodes WHERE code=$1", [code]);
    const promo = promoRes.rows[0];
    if (!promo) return { json: { ok: false, reason: "invalid_promo" } };
    if (promo.uses >= promo.max_uses) return { json: { ok: false, reason: "promo_exhausted" } };

    await cur.query("UPDATE promocodes SET uses = uses + 1 WHERE code=$1", [code]);
    await cur.query("UPDATE keys SET expiry = expiry + $1 WHERE key=$2", [promo.days * 86400, token]);
    return { json: { ok: true, days: promo.days } };
  });
});

route("/user/info", async (q) => {
  const token = (q.get("token") || "").trim();
  if (!token) return { json: { ok: false, reason: "empty" } };
  const { rows } = await pool.query("SELECT * FROM keys WHERE key=$1", [token]);
  const info = rows[0];
  if (!info) return { json: { ok: false, reason: "invalid" } };

  const fixed = fixRow(info);
  const now = Date.now() / 1000;
  const expired = now > fixed.expiry;
  const daysLeft = Math.max(0, Math.trunc((fixed.expiry - now) / 86400));

  return {
    json: {
      ok: true, key: fixed.key, banned: fixed.banned,
      used: fixed.used, expired, days_left: daysLeft,
      hwid: fixed.hwid,
    },
  };
});

function randStr(n) {
  const chars = "abcdefghijklmnopqrstuvwxyz0123456789";
  let s = "";
  for (let i = 0; i < n; i++) s += chars[Math.floor(Math.random() * chars.length)];
  return s;
}

route("/root/create_temp", async (q) => {
  if (!checkRootAuth(q)) return { json: { ok: false, reason: "access_denied" } };
  const minutes = parseInt(q.get("minutes") || "30", 10);
  const now = Math.floor(Date.now() / 1000);
  const login = "mod_" + randStr(5);
  const pwd = randStr(8);
  const expiresAt = now + minutes * 60;
  try {
    await withTx(async (cur) => {
      await cur.query("INSERT INTO temp_admins (login, password, expires_at) VALUES ($1, $2, $3)", [login, pwd, expiresAt]);
    });
    return { json: { ok: true, login, pwd, minutes } };
  } catch (err) {
    return { json: { ok: false, reason: String(err) } };
  }
});

route("/root/temp_list", async (q) => {
  if (!checkRootAuth(q)) return { json: { ok: false, reason: "access_denied" } };
  const { rows } = await pool.query("SELECT * FROM temp_admins ORDER BY expires_at DESC");
  return { json: { ok: true, admins: fixRows(rows) } };
});

route("/api/bot_start", async (q) => {
  const userId = q.get("userId");
  const username = q.get("username") || "no_username";
  const firstName = q.get("firstName") || "User";
  if (!userId) return { json: { ok: false, reason: "no_user_id" } };
  const now = Math.floor(Date.now() / 1000);
  let promo = null;
  let isNew = false;
  try {
    return await withTx(async (cur) => {
      const existing = await cur.query("SELECT * FROM bot_users WHERE tg_id=$1", [userId]);
      const user = existing.rows[0];
      if (!user) {
        isNew = true;
        promo = generateRandomKey().replace("VANTA", "PROMO");
        await cur.query("INSERT INTO promocodes (code, days, max_uses, uses) VALUES ($1, 3, 1, 0)", [promo]);
        await cur.query(
          "INSERT INTO bot_users (tg_id, username, first_name, promo_used, join_date, last_seen) VALUES ($1, $2, $3, $4, $5, $6)",
          [userId, username, firstName, promo, now, now]
        );
      } else {
        await cur.query("UPDATE bot_users SET last_seen=$1 WHERE tg_id=$2", [now, userId]);
      }
      return { json: { ok: true, is_new: isNew, promo } };
    });
  } catch (err) {
    console.log("[API BOT ERROR]", err);
    return { json: { ok: false, reason: "db_error" } };
  }
});

// ---- daily backup worker (was _backup_worker) ----------------------------

// Resolved through a function on purpose: the deploy's static dependency trace
// must not stage the run-time backups this worker writes, so the path may not
// be statically computable at the fs call sites.
function backupDir() {
  return `${os.tmpdir()}/zeusx_backups`;
}

async function backupWorkerLoop() {
  const DB_BACKUP_DIR = backupDir();
  fs.mkdirSync(DB_BACKUP_DIR, { recursive: true });
  for (;;) {
    try {
      const { rows: keys } = await pool.query("SELECT * FROM keys");
      const { rows: acts } = await pool.query("SELECT * FROM activations ORDER BY id DESC LIMIT 1000");
      const snap = { ts: Math.floor(Date.now() / 1000), keys: fixRows(keys), activations: fixRows(acts) };
      const fname = `${DB_BACKUP_DIR}/backup_${Math.floor(Date.now() / 1000)}.json`;
      fs.writeFileSync(fname, JSON.stringify(snap, null, 2));
      const files = fs.readdirSync(DB_BACKUP_DIR).filter((f) => f.startsWith("backup_")).sort();
      for (const old of files.slice(0, -7)) {
        try { fs.unlinkSync(`${DB_BACKUP_DIR}/${old}`); } catch {}
      }
    } catch (err) {
      console.log("[backup error]", err);
    }
    await new Promise((resolve) => setTimeout(resolve, 86400 * 1000));
  }
}

// ---- HTTP plumbing -------------------------------------------------------

function applyCors(res) {
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
  res.setHeader("Access-Control-Allow-Headers", "Content-Type");
}

function sendJson(res, status, obj) {
  const body = JSON.stringify(obj);
  res.writeHead(status, { "Content-Type": "application/json" });
  res.end(body);
}

function sendText(res, status, body, type = "text/html; charset=utf-8") {
  res.writeHead(status, { "Content-Type": type });
  res.end(body);
}

const server = http.createServer(async (req, res) => {
  applyCors(res);
  const url = new URL(req.url, "http://localhost");
  const path = url.pathname;
  const q = url.searchParams;
  const ip = getClientIp(req);

  if (req.method === "OPTIONS") {
    res.writeHead(200);
    res.end();
    return;
  }

  const handler = routes.get(path);
  if (!handler) {
    sendText(res, 404, "<!doctype html>\n<html lang=\"en\">\n<head>\n  <title>404 Not Found</title>\n</head>\n<body>\n  <h1>Not Found</h1>\n  <p>The requested URL was not found on the server.</p>\n</body>\n</html>");
    return;
  }
  if (req.method !== "GET" && req.method !== "HEAD") {
    res.setHeader("Allow", "GET, OPTIONS");
    sendText(res, 405, "<!doctype html>\n<html lang=\"en\">\n<head>\n  <title>405 Method Not Allowed</title>\n</head>\n<body>\n  <h1>Method Not Allowed</h1>\n</body>\n</html>");
    return;
  }

  try {
    const out = await handler(q, ip, req);
    if (out.json !== undefined) sendJson(res, 200, out.json);
    else sendText(res, 200, out.text);
  } catch (err) {
    console.log(`[error] ${path}:`, err);
    sendText(res, 500, "<!doctype html>\n<html lang=\"en\">\n<head>\n  <title>500 Internal Server Error</title>\n</head>\n<body>\n  <h1>Internal Server Error</h1>\n</body>\n</html>");
  }
});

initDb()
  .then(() => console.log("[zeusx] database initialized"))
  .then(backupWorkerLoop)
  .catch((err) => console.log("[init_db error]", err));

const port = service.port();
server.listen(port, "0.0.0.0", () => {
  console.log(`[zeusx] listening on 0.0.0.0:${port} (uptime base ${Math.floor(START_TIME)})`);
});
