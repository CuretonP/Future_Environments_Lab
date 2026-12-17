// DTNET+ card game – multiplayer server.
// Serves the game from ./public and keeps shared tables in sync over WebSockets.
// Start:  npm install  then  npm start      (Node.js 18 or newer)
// Settings (environment variables):
//   PORT          port to listen on (default 8080; cloud hosts set this for you)
//   ACCESS_CODE   if set, players must type this code to join a table
//   DATA_FILE     where tables are saved (default ./data/tables.json)
"use strict";
const http = require("http");
const fs = require("fs");
const path = require("path");
const os = require("os");
const { WebSocketServer } = require("ws");
const Ops = require("./public/ops.js");

const PORT = Number(process.env.PORT) || 8080;
const ACCESS_CODE = process.env.ACCESS_CODE || "";
const DATA_FILE = process.env.DATA_FILE || path.join(__dirname, "data", "tables.json");
const PUBLIC = path.join(__dirname, "public");
const COLOURS = ["#e4572e", "#2e86ab", "#8e44ad", "#d4a017", "#17a589", "#c0392b", "#2c3e50", "#e67e22", "#16a085", "#7d3c98"];

// ---------------------------------------------------------------- tables (saved to disk)
let tables = {};
try { tables = JSON.parse(fs.readFileSync(DATA_FILE, "utf8")); for (const k in tables) tables[k] = Ops.cleanTable(tables[k]); }
catch (e) { tables = {}; }
let saveTimer = null;
function saveSoon() {
  clearTimeout(saveTimer);
  saveTimer = setTimeout(saveNow, 1500);
}
function saveNow() {
  clearTimeout(saveTimer);
  try {
    fs.mkdirSync(path.dirname(DATA_FILE), { recursive: true });
    fs.writeFileSync(DATA_FILE + ".tmp", JSON.stringify(tables));
    fs.renameSync(DATA_FILE + ".tmp", DATA_FILE);
  } catch (e) { console.error("Could not save tables:", e.message); }
}
const tableName = s => String(s || "").toLowerCase().replace(/[^a-z0-9-]+/g, "-").replace(/^-+|-+$/g, "").slice(0, 40) || "main";

// ---------------------------------------------------------------- static files
const TYPES = { ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css", ".webp": "image/webp",
  ".png": "image/png", ".mp3": "audio/mpeg", ".ttf": "font/ttf", ".txt": "text/plain; charset=utf-8", ".json": "application/json", ".svg": "image/svg+xml" };
const server = http.createServer((req, res) => {
  let p = decodeURIComponent((req.url || "/").split("?")[0]);
  if (p === "/") p = "/index.html";
  if (p === "/health") { res.writeHead(200, { "Content-Type": "text/plain" }); return res.end("ok"); }
  const file = path.join(PUBLIC, path.normalize(p).replace(/^(\.\.[/\\])+/, ""));
  if (!file.startsWith(PUBLIC)) { res.writeHead(403); return res.end(); }
  fs.readFile(file, (err, data) => {
    if (err) { res.writeHead(404, { "Content-Type": "text/plain" }); return res.end("Not found"); }
    res.writeHead(200, { "Content-Type": TYPES[path.extname(file).toLowerCase()] || "application/octet-stream",
      "Cache-Control": /\.(webp|mp3|ttf)$/.test(file) ? "public, max-age=86400" : "no-cache" });
    res.end(data);
  });
});

// ---------------------------------------------------------------- live tables
const wss = new WebSocketServer({ server, path: "/ws", maxPayload: 64 * 1024 });
const rooms = new Map();                 // table name -> Set of clients
let nextId = 1;
const send = (ws, msg) => { if (ws.readyState === 1) ws.send(JSON.stringify(msg)); };
const others = (ws, msg) => { for (const c of rooms.get(ws.table) || []) if (c !== ws) send(c, msg); };
const peerInfo = c => ({ id: c.id, name: c.name, colour: c.colour });

wss.on("connection", ws => {
  ws.isAlive = true;
  ws.on("pong", () => { ws.isAlive = true; });
  ws.on("message", raw => {
    let m; try { m = JSON.parse(raw); } catch (e) { return; }
    if (!m || typeof m !== "object") return;

    if (m.t === "hello") {
      if (ws.table) return;
      if (ACCESS_CODE && String(m.code || "") !== ACCESS_CODE) return send(ws, { t: "denied", reason: "code" });
      ws.id = nextId++;
      ws.name = String(m.name || "Player").replace(/\s+/g, " ").trim().slice(0, 24) || "Player";
      ws.table = tableName(m.table);
      if (!tables[ws.table]) { tables[ws.table] = Ops.newTable(); saveSoon(); }
      const room = rooms.get(ws.table) || new Set(); rooms.set(ws.table, room);
      const used = new Set([...room].map(c => c.colour));
      ws.colour = COLOURS.find(c => !used.has(c)) || COLOURS[ws.id % COLOURS.length];
      room.add(ws);
      send(ws, { t: "welcome", id: ws.id, colour: ws.colour, table: ws.table, state: tables[ws.table], peers: [...room].filter(c => c !== ws).map(peerInfo) });
      others(ws, { t: "join", peer: peerInfo(ws) });
      return;
    }
    if (!ws.table) return;

    if (m.t === "cursor") {               // pointer positions are relayed, never stored
      return others(ws, { t: "cursor", id: ws.id, b: String(m.b || "").slice(0, 24), x: Number(m.x) || 0, y: Number(m.y) || 0, drag: !!m.drag });
    }
    if (m.t === "op") {
      const done = Ops.apply(tables[ws.table], m.op);
      if (done) { others(ws, { t: "op", op: done, by: ws.id }); saveSoon(); }
      else send(ws, { t: "sync", state: tables[ws.table] });   // rejected: put this player back in step
    }
  });
  ws.on("close", () => {
    const room = rooms.get(ws.table); if (!room) return;
    room.delete(ws);
    for (const c of room) send(c, { t: "leave", id: ws.id });
    if (!room.size) rooms.delete(ws.table);
  });
});
// drop connections that have silently gone away
setInterval(() => { for (const ws of wss.clients) { if (!ws.isAlive) { ws.terminate(); continue; } ws.isAlive = false; ws.ping(); } }, 30000);

for (const sig of ["SIGINT", "SIGTERM"]) process.on(sig, () => { saveNow(); process.exit(0); });

server.listen(PORT, () => {
  const ips = Object.values(os.networkInterfaces()).flat().filter(i => i && i.family === "IPv4" && !i.internal).map(i => i.address);
  console.log(`DTNET+ card game is running.`);
  console.log(`  On this computer:      http://localhost:${PORT}`);
  for (const ip of ips) console.log(`  Others on the network: http://${ip}:${PORT}`);
  if (ACCESS_CODE) console.log(`  Access code required:  ${ACCESS_CODE}`);
  console.log(`  Tables are saved to ${DATA_FILE}`);
});
