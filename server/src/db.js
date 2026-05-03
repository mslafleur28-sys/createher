import Database from "better-sqlite3";
import { randomUUID } from "crypto";
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

/** @type {Database.Database | null} */
let db = null;

export function getDb() {
  if (!db) {
    const file = process.env.SQLITE_PATH || path.join(__dirname, "..", "data", "createher.sqlite");
    fs.mkdirSync(path.dirname(file), { recursive: true });
    db = new Database(file);
    db.pragma("journal_mode = WAL");
    migrate(db);
  }
  return db;
}

function migrate(database) {
  database.exec(`
    CREATE TABLE IF NOT EXISTS users (
      id TEXT PRIMARY KEY,
      device_id TEXT NOT NULL UNIQUE,
      created_at TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS threads (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL REFERENCES users(id),
      companion_key TEXT NOT NULL,
      title TEXT NOT NULL,
      avatar_letter TEXT NOT NULL,
      human_online INTEGER NOT NULL DEFAULT 1,
      last_preview TEXT NOT NULL DEFAULT '',
      last_message_at TEXT NOT NULL,
      unread_count INTEGER NOT NULL DEFAULT 0,
      UNIQUE(user_id, companion_key)
    );

    CREATE TABLE IF NOT EXISTS messages (
      id TEXT PRIMARY KEY,
      thread_id TEXT NOT NULL REFERENCES threads(id),
      is_from_user INTEGER NOT NULL,
      text TEXT NOT NULL,
      sent_at TEXT NOT NULL,
      is_human_backed INTEGER NOT NULL DEFAULT 0
    );

    CREATE INDEX IF NOT EXISTS idx_messages_thread ON messages(thread_id, sent_at);
    CREATE INDEX IF NOT EXISTS idx_threads_user ON threads(user_id);
  `);

  const msgCols = database.prepare(`PRAGMA table_info(messages)`).all();
  const hasPersonalityDna = msgCols.some((c) => c.name === "personality_dna");
  if (!hasPersonalityDna) {
    database.exec(`ALTER TABLE messages ADD COLUMN personality_dna TEXT`);
  }
}

const COMPANIONS = [
  { key: "ava", title: "Ava", letter: "A" },
  { key: "jules", title: "Jules", letter: "J" },
  { key: "mina", title: "Mina", letter: "M" },
];

export function findOrCreateUserByDevice(deviceId) {
  const database = getDb();
  const existing = database.prepare(`SELECT id FROM users WHERE device_id = ?`).get(deviceId);
  if (existing) return existing.id;

  const userId = randomUUID();
  const now = new Date().toISOString();
  database.prepare(`INSERT INTO users (id, device_id, created_at) VALUES (?, ?, ?)`).run(
    userId,
    deviceId,
    now,
  );

  const base = Date.now();
  for (const c of COMPANIONS) {
    const threadId = randomUUID();

    if (c.key === "ava") {
      const m0 = "Hey — I'm here when you're ready.";
      const t0 = new Date(base - 14 * 60 * 1000).toISOString();
      const t1 = new Date(base - 13 * 60 * 1000).toISOString();
      const t2 = new Date(base - 12 * 60 * 1000).toISOString();
      const m2 = "I'm with you. A real human is here too — take your time.";
      database
        .prepare(
          `INSERT INTO threads (id, user_id, companion_key, title, avatar_letter, human_online, last_preview, last_message_at, unread_count)
           VALUES (?, ?, ?, ?, ?, 1, ?, ?, 2)`,
        )
        .run(threadId, userId, c.key, c.title, c.letter, m2, t2);
      database
        .prepare(
          `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed) VALUES (?, ?, 0, ?, ?, 1)`,
        )
        .run(randomUUID(), threadId, m0, t0);
      database
        .prepare(
          `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed) VALUES (?, ?, 1, ?, ?, 0)`,
        )
        .run(randomUUID(), threadId, "I had a rough afternoon.", t1);
      database
        .prepare(
          `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed) VALUES (?, ?, 0, ?, ?, 1)`,
        )
        .run(randomUUID(), threadId, m2, t2);
      continue;
    }

    if (c.key === "jules") {
      const m0 = "Human online — want to pick up where we left off?";
      const t0 = new Date(base - (60 + 4) * 60 * 1000).toISOString();
      database
        .prepare(
          `INSERT INTO threads (id, user_id, companion_key, title, avatar_letter, human_online, last_preview, last_message_at, unread_count)
           VALUES (?, ?, ?, ?, ?, 1, ?, ?, 0)`,
        )
        .run(threadId, userId, c.key, c.title, c.letter, m0, t0);
      database
        .prepare(
          `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed) VALUES (?, ?, 0, ?, ?, 1)`,
        )
        .run(randomUUID(), threadId, m0, t0);
      continue;
    }

    const m0 = "Thinking of you today.";
    const m1 = "♥";
    const t0 = new Date(base - (24 * 60 + 30) * 60 * 1000).toISOString();
    const t1 = new Date(base - 24 * 60 * 60 * 1000).toISOString();
    database
      .prepare(
        `INSERT INTO threads (id, user_id, companion_key, title, avatar_letter, human_online, last_preview, last_message_at, unread_count)
         VALUES (?, ?, ?, ?, ?, 0, ?, ?, 1)`,
      )
      .run(threadId, userId, c.key, c.title, c.letter, m1, t1);
    database
      .prepare(
        `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed) VALUES (?, ?, 0, ?, ?, 1)`,
      )
      .run(randomUUID(), threadId, m0, t0);
    database
      .prepare(
        `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed) VALUES (?, ?, 0, ?, ?, 1)`,
      )
      .run(randomUUID(), threadId, m1, t1);
  }

  return userId;
}

export function getThreadsForUser(userId) {
  const database = getDb();
  return database
    .prepare(
      `SELECT id, title, avatar_letter AS avatarLetter, last_preview AS lastPreview,
              last_message_at AS lastMessageAt, unread_count AS unreadCount, human_online AS humanOnline
       FROM threads WHERE user_id = ? ORDER BY last_message_at DESC`,
    )
    .all(userId);
}

export function getThreadForUser(threadId, userId) {
  const database = getDb();
  return database
    .prepare(`SELECT * FROM threads WHERE id = ? AND user_id = ?`)
    .get(threadId, userId);
}

export function listAllThreadsForAdmin() {
  const database = getDb();
  return database
    .prepare(
      `SELECT t.id AS threadId, t.user_id AS userId, u.device_id AS deviceId, t.companion_key AS companionKey,
              t.title, t.avatar_letter AS avatarLetter, t.last_preview AS lastPreview,
              t.last_message_at AS lastMessageAt, t.unread_count AS unreadCount, t.human_online AS humanOnline
       FROM threads t
       JOIN users u ON u.id = t.user_id
       ORDER BY t.last_message_at DESC`,
    )
    .all();
}

export function getMessages(threadId) {
  const database = getDb();
  const rows = database
    .prepare(
      `SELECT id, text, sent_at AS sentAt, is_from_user AS isFromUser, is_human_backed AS isHumanBacked,
              personality_dna AS personalityDnaRaw
       FROM messages WHERE thread_id = ? ORDER BY sent_at ASC`,
    )
    .all(threadId);
  return rows.map((row) => {
    let personalityDna = null;
    if (row.personalityDnaRaw && typeof row.personalityDnaRaw === "string") {
      try {
        personalityDna = JSON.parse(row.personalityDnaRaw);
      } catch (_) {
        personalityDna = null;
      }
    }
    const { personalityDnaRaw: _, ...rest } = row;
    return personalityDna ? { ...rest, personalityDna } : rest;
  });
}

/** @param {Record<string, unknown> | null | undefined} personalityDna */
export function insertUserMessage(threadId, userId, text, personalityDna = null) {
  const database = getDb();
  const row = database.prepare(`SELECT id FROM threads WHERE id = ? AND user_id = ?`).get(threadId, userId);
  if (!row) return null;

  const id = randomUUID();
  const sentAt = new Date().toISOString();
  let dnaJson = null;
  if (personalityDna != null && typeof personalityDna === "object" && !Array.isArray(personalityDna)) {
    try {
      dnaJson = JSON.stringify(personalityDna);
    } catch (_) {
      dnaJson = null;
    }
  }

  database
    .prepare(
      `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed, personality_dna)
       VALUES (?, ?, 1, ?, ?, 0, ?)`,
    )
    .run(id, threadId, text, sentAt, dnaJson);

  database
    .prepare(
      `UPDATE threads SET last_preview = ?, last_message_at = ? WHERE id = ?`,
    )
    .run(text, sentAt, threadId);

  return {
    id,
    threadId,
    text,
    sentAt,
    isFromUser: true,
    isHumanBacked: false,
    personalityDna: personalityDna && typeof personalityDna === "object" ? personalityDna : null,
  };
}

export function insertCompanionMessage(threadId, text, humanBacked = true) {
  const database = getDb();
  const thread = database.prepare(`SELECT id, user_id FROM threads WHERE id = ?`).get(threadId);
  if (!thread) return null;

  const id = randomUUID();
  const sentAt = new Date().toISOString();
  database
    .prepare(
      `INSERT INTO messages (id, thread_id, is_from_user, text, sent_at, is_human_backed)
       VALUES (?, ?, 0, ?, ?, ?)`,
    )
    .run(id, threadId, text, sentAt, humanBacked ? 1 : 0);

  database
    .prepare(
      `UPDATE threads SET last_preview = ?, last_message_at = ?, unread_count = unread_count + 1 WHERE id = ?`,
    )
    .run(text, sentAt, threadId);

  return {
    id,
    threadId,
    text,
    sentAt,
    isFromUser: false,
    isHumanBacked: humanBacked,
    userId: thread.user_id,
  };
}

export function markThreadRead(threadId, userId) {
  const database = getDb();
  const res = database
    .prepare(`UPDATE threads SET unread_count = 0 WHERE id = ? AND user_id = ?`)
    .run(threadId, userId);
  return res.changes > 0;
}

export function updateThreadHumanOnline(threadId, humanOnline) {
  const database = getDb();
  const res = database
    .prepare(`UPDATE threads SET human_online = ? WHERE id = ?`)
    .run(humanOnline ? 1 : 0, threadId);
  return res.changes > 0;
}

export function verifyAdminPassword(password) {
  const expected = process.env.ADMIN_PASSWORD || "dev-admin-change-me";
  return typeof password === "string" && password === expected;
}
