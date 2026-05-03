import jwt from "jsonwebtoken";

const DEVICE_SECRET = process.env.DEVICE_JWT_SECRET || "dev-device-secret-change-me";
const ADMIN_SECRET = process.env.ADMIN_JWT_SECRET || "dev-admin-secret-change-me";

export function signDeviceToken(userId) {
  return jwt.sign({ typ: "device", sub: userId }, DEVICE_SECRET, { expiresIn: "365d" });
}

/** @returns {string} user id */
export function verifyDeviceToken(token) {
  const payload = jwt.verify(token, DEVICE_SECRET);
  if (payload.typ !== "device" || typeof payload.sub !== "string") {
    throw new Error("invalid device token");
  }
  return payload.sub;
}

export function signAdminToken() {
  return jwt.sign({ typ: "admin" }, ADMIN_SECRET, { expiresIn: "12h" });
}

export function verifyAdminToken(token) {
  const payload = jwt.verify(token, ADMIN_SECRET);
  if (payload.typ !== "admin") throw new Error("invalid admin token");
  return true;
}
