import { randomUUID } from "crypto";
import cors from "cors";
import express from "express";
import http from "http";
import path from "path";
import { fileURLToPath } from "url";
import { WebSocketServer } from "ws";

import { signAdminToken, signDeviceToken, verifyAdminToken, verifyDeviceToken } from "./auth.js";
import {
  findOrCreateUserByDevice,
  getMessages,
  getThreadForUser,
  getThreadsForUser,
  insertCompanionMessage,
  insertUserMessage,
  listAllThreadsForAdmin,
  markThreadRead,
  updateThreadHumanOnline,
  verifyAdminPassword,
} from "./db.js";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const PORT = Number(process.env.PORT || 8787);

/** Mood keys accepted from operator UI — must match app `RpmAvatarMoods`. */
const ALLOWED_MOOD_KEYS = new Set(["idle", "happy", "wave", "dance"]);

const app = express();
app.use(cors());
app.use(express.json({ limit: "256kb" }));

/** @type {Map<string, Set<import('ws').WebSocket>>} */
const socketsByUser = new Map();

function broadcast(userId, payload) {
  const msg = JSON.stringify(payload);
  const set = socketsByUser.get(userId);
  if (!set) return;
  for (const ws of set) {
    if (ws.readyState === 1) ws.send(msg);
  }
}

function deviceBearer(req) {
  const h = req.headers.authorization;
  if (!h || !h.startsWith("Bearer ")) return null;
  return h.slice(7);
}

function adminBearer(req) {
  return deviceBearer(req);
}

function requireDevice(req, res, next) {
  try {
    const tok = deviceBearer(req);
    if (!tok) return res.status(401).json({ error: "missing bearer token" });
    req.userId = verifyDeviceToken(tok);
    next();
  } catch (_) {
    return res.status(401).json({ error: "invalid device token" });
  }
}

function requireAdmin(req, res, next) {
  try {
    const tok = adminBearer(req);
    if (!tok) return res.status(401).json({ error: "missing bearer token" });
    verifyAdminToken(tok);
    next();
  } catch (_) {
    return res.status(401).json({ error: "invalid admin token" });
  }
}

// -------- Device auth --------
app.post("/api/v1/auth/device", (req, res) => {
  let deviceId = typeof req.body?.deviceId === "string" ? req.body.deviceId.trim() : "";
  if (!deviceId) deviceId = randomUUID();
  const userId = findOrCreateUserByDevice(deviceId);
  const token = signDeviceToken(userId);
  res.json({ token, userId, deviceId });
});

app.post("/api/v1/auth/admin", (req, res) => {
  const password = req.body?.password;
  if (!verifyAdminPassword(password)) {
    return res.status(401).json({ error: "invalid admin password" });
  }
  res.json({ token: signAdminToken() });
});

// -------- App API --------
app.get("/api/v1/conversations", requireDevice, (req, res) => {
  const rows = getThreadsForUser(req.userId);
  const conversations = rows.map(rowToConversation);
  res.json({ conversations });
});

app.get("/api/v1/conversations/:threadId/messages", requireDevice, (req, res) => {
  const { threadId } = req.params;
  if (!getThreadForUser(threadId, req.userId)) {
    return res.status(404).json({ error: "thread not found" });
  }
  const messages = getMessages(threadId).map(rowToMessage);
  res.json({ messages });
});

app.post("/api/v1/conversations/:threadId/messages", requireDevice, (req, res) => {
  const { threadId } = req.params;
  const text = typeof req.body?.text === "string" ? req.body.text.trim() : "";
  if (!text) return res.status(400).json({ error: "text required" });
  const personalityDna =
    req.body?.personalityDna != null && typeof req.body.personalityDna === "object"
      ? req.body.personalityDna
      : null;
  const msg = insertUserMessage(threadId, req.userId, text, personalityDna);
  if (!msg) return res.status(404).json({ error: "thread not found" });
  broadcast(req.userId, {
    event: "message.created",
    threadId: msg.threadId,
    message: devicePayloadMessage(msg),
  });
  const summary = getThreadsForUser(req.userId).find((t) => t.id === threadId);
  if (summary) {
    broadcast(req.userId, {
      event: "conversation.updated",
      conversation: rowToConversation(summary),
    });
  }
  res.json({ message: devicePayloadMessage(msg) });
});

app.post("/api/v1/conversations/:threadId/read", requireDevice, (req, res) => {
  const { threadId } = req.params;
  const ok = markThreadRead(threadId, req.userId);
  if (!ok) return res.status(404).json({ error: "thread not found" });
  const summary = getThreadsForUser(req.userId).find((t) => t.id === threadId);
  if (summary) {
    broadcast(req.userId, {
      event: "conversation.updated",
      conversation: rowToConversation(summary),
    });
  }
  res.json({ ok: true });
});

// -------- Admin API --------
app.get("/api/v1/admin/threads", requireAdmin, (_req, res) => {
  const threads = listAllThreadsForAdmin().map((row) => ({
    threadId: row.threadId,
    userId: row.userId,
    deviceId: row.deviceId,
    companionKey: row.companionKey,
    title: row.title,
    avatarLetter: row.avatarLetter,
    lastPreview: row.lastPreview,
    lastMessageAt: row.lastMessageAt,
    unreadCount: Number(row.unreadCount ?? 0),
    humanOnline: Number(row.humanOnline ?? 0) !== 0,
  }));
  res.json({ threads });
});

app.get("/api/v1/admin/threads/:threadId/messages", requireAdmin, (req, res) => {
  const { threadId } = req.params;
  const exists = listAllThreadsForAdmin().some((t) => t.threadId === threadId);
  if (!exists) return res.status(404).json({ error: "thread not found" });
  const messages = getMessages(threadId);
  res.json({ messages: messages.map(rowToMessage) });
});

app.post("/api/v1/admin/threads/:threadId/messages", requireAdmin, (req, res) => {
  const { threadId } = req.params;
  const text = typeof req.body?.text === "string" ? req.body.text.trim() : "";
  if (!text) return res.status(400).json({ error: "text required" });
  const msg = insertCompanionMessage(threadId, text, true);
  if (!msg) return res.status(404).json({ error: "thread not found" });
  broadcast(msg.userId, {
    event: "message.created",
    threadId: msg.threadId,
    message: devicePayloadMessage(stripUserId(msg)),
  });
  const summary = getThreadsForUser(msg.userId).find((t) => t.id === threadId);
  broadcast(msg.userId, { event: "conversation.updated", conversation: rowToConversation(summary) });
  res.json({ message: stripUserId(msg) });
});

app.patch("/api/v1/admin/threads/:threadId", requireAdmin, (req, res) => {
  const { threadId } = req.params;
  const humanOnline = req.body?.humanOnline;
  if (typeof humanOnline !== "boolean") {
    return res.status(400).json({ error: "humanOnline boolean required" });
  }
  const ok = updateThreadHumanOnline(threadId, humanOnline);
  if (!ok) return res.status(404).json({ error: "thread not found" });
  const row = listAllThreadsForAdmin().find((t) => t.threadId === threadId);
  if (row) broadcast(row.userId, { event: "conversation.updated", conversation: adminRowToConversation(row) });
  res.json({ ok: true });
});

/** Tell the user device to play an RPM mood (WebSocket → Flutter RPM screen). */
app.post("/api/v1/admin/threads/:threadId/avatar-animation", requireAdmin, (req, res) => {
  const { threadId } = req.params;
  const moodKey = typeof req.body?.moodKey === "string" ? req.body.moodKey.trim() : "";
  if (!moodKey) return res.status(400).json({ error: "moodKey required" });
  if (!ALLOWED_MOOD_KEYS.has(moodKey)) {
    return res.status(400).json({ error: "invalid moodKey" });
  }
  const row = listAllThreadsForAdmin().find((t) => t.threadId === threadId);
  if (!row) return res.status(404).json({ error: "thread not found" });
  broadcast(row.userId, { event: "avatar.animation.play", moodKey });
  res.json({ ok: true });
});

/** Push a shared memory entry to the user device (WebSocket → Flutter vault). */
app.post("/api/v1/admin/threads/:threadId/memories/push", requireAdmin, (req, res) => {
  const { threadId } = req.params;
  const kindRaw = typeof req.body?.kind === "string" ? req.body.kind.trim().toLowerCase() : "";
  if (kindRaw !== "text" && kindRaw !== "image") {
    return res.status(400).json({ error: "kind must be text or image" });
  }
  const title = typeof req.body?.title === "string" ? req.body.title.trim().slice(0, 200) : "";
  const text = typeof req.body?.text === "string" ? req.body.text.trim() : "";
  let imageUrl = typeof req.body?.imageUrl === "string" ? req.body.imageUrl.trim() : "";
  if (imageUrl.length > 2048) imageUrl = imageUrl.slice(0, 2048);

  if (kindRaw === "text" && !text) {
    return res.status(400).json({ error: "text required for text memories" });
  }
  if (kindRaw === "image" && !imageUrl) {
    return res.status(400).json({ error: "imageUrl required for image memories" });
  }

  const row = listAllThreadsForAdmin().find((t) => t.threadId === threadId);
  if (!row) return res.status(404).json({ error: "thread not found" });

  const memory = {
    id: randomUUID(),
    kind: kindRaw,
    createdAt: new Date().toISOString(),
    source: "admin",
    title: title || null,
    text: text || null,
    imageUrl: kindRaw === "image" ? imageUrl : null,
  };
  broadcast(row.userId, { event: "memory.push", memory });
  res.json({ ok: true, memory });
});

function stripUserId(msg) {
  const { userId: _, ...rest } = msg;
  return rest;
}

/** Shape returned to Flutter WebSocket + POST clients (no internal fields). */
function devicePayloadMessage(msg) {
  const out = {
    id: msg.id,
    text: msg.text,
    sentAt: msg.sentAt,
    isFromUser: !!msg.isFromUser,
    isHumanBacked: !!msg.isHumanBacked,
  };
  if (msg.personalityDna != null && typeof msg.personalityDna === "object") {
    out.personalityDna = msg.personalityDna;
  }
  return out;
}

function rowToConversation(row) {
  if (!row) return null;
  return {
    id: row.id,
    title: row.title,
    avatarLetter: row.avatarLetter,
    lastPreview: row.lastPreview,
    lastMessageAt: row.lastMessageAt,
    unreadCount: Number(row.unreadCount ?? 0),
    humanOnline: Number(row.humanOnline ?? 0) !== 0,
  };
}

function adminRowToConversation(row) {
  return {
    id: row.threadId,
    title: row.title,
    avatarLetter: row.avatarLetter,
    lastPreview: row.lastPreview,
    lastMessageAt: row.lastMessageAt,
    unreadCount: Number(row.unreadCount ?? 0),
    humanOnline: Number(row.humanOnline ?? 0) !== 0,
  };
}

function rowToMessage(row) {
  const out = {
    id: row.id,
    text: row.text,
    sentAt: row.sentAt,
    isFromUser: Number(row.isFromUser ?? 0) !== 0,
    isHumanBacked: Number(row.isHumanBacked ?? 0) !== 0,
  };
  if (row.personalityDna != null && typeof row.personalityDna === "object") {
    out.personalityDna = row.personalityDna;
  }
  return out;
}

// Operator UI (static)
app.use("/admin", express.static(path.join(__dirname, "..", "admin")));
app.get("/", (_req, res) => {
  res.redirect("/admin/");
});

const server = http.createServer(app);

const wss = new WebSocketServer({ server, path: "/api/v1/stream" });

wss.on("connection", (ws, req) => {
  try {
    const url = new URL(req.url || "/", `http://${req.headers.host}`);
    const token = url.searchParams.get("token");
    if (!token) {
      ws.close(4001, "missing token");
      return;
    }
    const userId = verifyDeviceToken(token);
    let set = socketsByUser.get(userId);
    if (!set) {
      set = new Set();
      socketsByUser.set(userId, set);
    }
    set.add(ws);
    ws.on("close", () => {
      set.delete(ws);
      if (set.size === 0) socketsByUser.delete(userId);
    });
  } catch (_) {
    ws.close(4002, "invalid token");
  }
});

server.listen(PORT, () => {
  console.log(`CreateHER server listening on http://127.0.0.1:${PORT}`);
  console.log(`Operator UI: http://127.0.0.1:${PORT}/admin/`);
});
