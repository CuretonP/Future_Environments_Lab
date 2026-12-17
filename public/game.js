// DTNET+ card game – HTML5 multiplayer edition.
// With the bundled server (server.js) players join a named table and share it live.
// Without a server (plain static hosting) it falls back to a single-player game saved in the browser.
{
const $ = s => document.querySelector(s);
const el = (tag, cls) => { const e = document.createElement(tag); if (cls) e.className = cls; return e; };
const esc = s => String(s).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

// ---------------------------------------------------------------- constants (board units = A3 layout, 1684 x 1190)
const BW = 1684, BH = 1190, CW = 257 * 0.6, CH = 359 * 0.6, NS = 150;
const VPW = 1490, VPH = 1016;
const NOTE_COLS = ["#ffe873", "#ffbad2", "#b8f0b0", "#a8d8ff", "#ffcd96"];
const ZONES = ["Discussion Space", "Need to Have", "Want to Have", "Nice to Have", "Irrelevant", "Play Card Area", "DT Societal Benefits", "DT Societal Harms"];
const DEC = {
  Maybe: { pts: "1049,1003 1125,928 1125,1079", col: "#ffa532", lab: [1100, 1000], ink: "#153741" },
  Yes:   { pts: "1125,928 1201,1003 1125,1003", col: "#e44040", lab: [1158, 983],  ink: "#ffffff" },
  No:    { pts: "1125,1003 1201,1003 1125,1079", col: "#7aec7b", lab: [1158, 1015], ink: "#153741" }
};
const SAVE_KEY = "dtnet-session-v2", PREF_KEY = "dtnet-player";
const CARD = {}; DECK.forEach(c => CARD[c.key] = c);
const nB = DECK.filter(c => c.set === "benefit").length, nH = DECK.length - nB;
const zoneOf = (x, y) => {
  if (x < 410 && y >= 880) return "DT Societal Benefits";
  if (x >= 1270 && y >= 880) return "DT Societal Harms";
  if (x >= 640 && x < 1045 && y >= 790) return "Play Card Area";
  if (x < 557) return y < 470 ? "Nice to Have" : "Irrelevant";
  if (x >= 1128) return y < 470 ? "Need to Have" : "Want to Have";
  return "Discussion Space";
};
const IS = 48;                                   // icon size (board units)
const size = it => it.type === "card" ? [CW, CH] : it.type === "icon" ? [IS, IS] : [NS, NS];
// icon stickers (thumbs-up glyph: Material Icons, Apache 2.0)
const ICON_SVG = {
  star: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><path d="M24 3.5l6.1 13.2 14.4 1.6-10.7 9.8 3 14.2L24 35.1 11.2 42.3l3-14.2L3.5 18.3l14.4-1.6z" fill="#ffc83d" stroke="#a86c00" stroke-width="2.5" stroke-linejoin="round"/></svg>`,
  thumb: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><circle cx="24" cy="24" r="22" fill="#2e9e5b" stroke="#fff" stroke-width="2.5"/><g transform="translate(11 11) scale(1.08)"><path fill="#fff" d="M1 21h4V9H1v12zm22-11c0-1.1-.9-2-2-2h-6.31l.95-4.57.03-.32c0-.41-.17-.79-.44-1.06L14.17 1 7.59 7.59C7.22 7.95 7 8.45 7 9v10c0 1.1.9 2 2 2h9c.83 0 1.54-.5 1.84-1.22l3.02-7.05c.09-.23.14-.47.14-.73v-2z"/></g></svg>`,
  question: `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48"><circle cx="24" cy="24" r="22" fill="#2e86ab" stroke="#fff" stroke-width="2.5"/><path d="M17.5 18.5c0-4 3-6.6 6.8-6.6 3.9 0 6.7 2.5 6.7 5.9 0 2.6-1.4 4-3.5 5.3-1.9 1.2-2.6 2-2.6 4v1" fill="none" stroke="#fff" stroke-width="4.2" stroke-linecap="round"/><circle cx="24.8" cy="35" r="2.7" fill="#fff"/></svg>`
};
const ICON_URL = {}; for (const k in ICON_SVG) ICON_URL[k] = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(ICON_SVG[k]);
const ICON_NAME = { star: "Star", thumb: "Thumbs up", question: "Question mark" };
const SIDE_PT = { t: [0.5, 0, 0, -1], r: [1, 0.5, 1, 0], b: [0.5, 1, 0, 1], l: [0, 0.5, -1, 0] };
const NODES_HTML = '<i class="node t" data-s="t"></i><i class="node r" data-s="r"></i><i class="node b" data-s="b"></i><i class="node l" data-s="l"></i>';
// the post-it whose area (plus a margin) contains a board point: dots show as the pointer gets near, and drops count
function noteNear(bx, by, m = 18) {
  const a = B().items;
  for (let i = a.length - 1; i >= 0; i--) { const n = a[i]; if (n.type === "note" && bx >= n.x - m && bx <= n.x + NS + m && by >= n.y - m && by <= n.y + NS + m) return n; }
  return null;
}
let nearId = null;
function markNear(n) {
  const id = n ? n.id : null; if (id === nearId) return;
  const old = nearId && nodes.get(nearId); if (old) old.classList.remove("near");
  nearId = id; const nn = id && nodes.get(id); if (nn) nn.classList.add("near");
}
function sidePoint(n, s) { const p = SIDE_PT[s]; return [n.x + NS * p[0], n.y + NS * p[1], p[2], p[3]]; }
function linkPath(a, b) {        // smooth curve leaving and entering each post-it at right angles
  const k = Math.max(40, Math.hypot(b[0] - a[0], b[1] - a[1]) * 0.35);
  return `M${a[0]} ${a[1]} C${a[0] + a[2] * k} ${a[1] + a[3] * k} ${b[0] + b[2] * k} ${b[1] + b[3] * k} ${b[0]} ${b[1]}`;
}
const front = k => `cards/${k}_front.webp`, reverse = k => `cards/${k}_reverse.webp`;
const store = { get(k) { try { return JSON.parse(localStorage.getItem(k) || "null"); } catch (e) { return null; } }, set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} } };
const throttle = (fn, ms) => { let t = 0, timer = 0, last; return (...a) => { last = a; const now = Date.now(); if (now - t >= ms) { t = now; fn(...a); } else { clearTimeout(timer); timer = setTimeout(() => { t = Date.now(); fn(...last); }, ms - (now - t)); } }; };

// ---------------------------------------------------------------- stage scaling (fixed 1920x1080, letterboxed)
const stage = $("#stage");
let SC = 1;
function fit() { SC = Math.min(innerWidth / 1920, innerHeight / 1080); stage.style.transform = `translate(${(innerWidth - 1920 * SC) / 2}px,${(innerHeight - 1080 * SC) / 2}px) scale(${SC})`; }
addEventListener("resize", fit); fit();
const sp = e => { const r = stage.getBoundingClientRect(); return [(e.clientX - r.left) / SC, (e.clientY - r.top) / SC]; };

// ---------------------------------------------------------------- sounds (Web Audio, subtle, random variation)
const SFX = ["card_pick", "card_place", "card_flip", "card_deal", "note_place"];
let actx = null, soundOn = true; const buf = {};
function audioInit() {
  if (actx) return;
  try { actx = new (window.AudioContext || window.webkitAudioContext)(); } catch (e) { return; }
  for (const n of SFX) for (let v = 1; v <= 3; v++)
    fetch(`sounds/${n}_${v}.mp3`).then(r => r.arrayBuffer()).then(a => actx.decodeAudioData(a)).then(b => (buf[n] ||= []).push(b)).catch(() => {});
}
function sfx(n, g = 1) {
  if (!soundOn || !actx || !buf[n] || !buf[n].length) return;
  try {
    if (actx.state === "suspended") actx.resume();
    const s = actx.createBufferSource(), gn = actx.createGain();
    s.buffer = buf[n][Math.floor(Math.random() * buf[n].length)];
    s.playbackRate.value = 0.94 + Math.random() * 0.12;
    gn.gain.value = 0.45 * g; s.connect(gn).connect(actx.destination); s.start();
  } catch (e) {}
}
addEventListener("pointerdown", audioInit, { once: true });
addEventListener("keydown", audioInit, { once: true });

// ---------------------------------------------------------------- table state
let S = DTOps.newTable(), bid = S.boards[0].id, sel = null, editing = null, selLink = null;
const B = () => S.boards.find(b => b.id === bid) || S.boards[0];
let online = false;          // true once joined to a table on the server
function loadSolo() {
  const d = store.get(SAVE_KEY);
  if (d) S = DTOps.cleanTable(d);
  else {                     // bring over a game saved by the earlier single-player version
    const old = store.get("dtnet-session-v1");
    if (old && Array.isArray(old.boards)) {
      old.boards.forEach(b => (b.items || []).forEach(it => it.id ||= DTOps.newId()));
      S = DTOps.cleanTable(old);
    }
  }
  bid = S.boards[0].id;
}
let soloT = 0;
const saveSolo = () => { if (online) return; clearTimeout(soloT); soloT = setTimeout(() => store.set(SAVE_KEY, S), 300); };
const hasContent = () => S.boards.length > 1 || S.boards.some(b => b.items.length || b.project || b.iteration);

/** Make a change: apply it here at once, then share it (or save it when playing alone). */
function act(op) {
  const done = DTOps.apply(S, op);
  if (!done) return null;
  if (online) net.send({ t: "op", op: done }); else saveSolo();
  return done;
}
// streamed changes (dragging, typing) are applied locally straight away and shared a few times a second
const shareFns = new Map();
function shareItem(it) {
  let f = shareFns.get(it.id);
  if (!f) { f = throttle(x => act({ t: "up", b: bid, it: x }), 70); shareFns.set(it.id, f); }
  f(it);
}
const shareMeta = throttle(p => act({ t: "meta", b: bid, p }), 150);

// ---------------------------------------------------------------- toast
let toastT = 0;
function toast(m) { const t = $("#toast"); t.textContent = m; t.classList.add("on"); clearTimeout(toastT); toastT = setTimeout(() => t.classList.remove("on"), 3800); }

// ---------------------------------------------------------------- network
const net = {
  ws: null, me: null, peers: new Map(), table: "", name: "", code: "", wanted: false, retry: 0, available: false,
  // window.DTNET_SERVER (set by the WordPress plugin) points at a game server on another address
  url() {
    const ext = window.DTNET_SERVER && String(window.DTNET_SERVER).trim();
    if (ext) { const u = new URL(ext.replace(/^http/, "ws")); if (u.pathname === "/" || u.pathname === "") u.pathname = "/ws"; return u.href; }
    return `${location.protocol === "https:" ? "wss" : "ws"}://${location.host}/ws`;
  },
  probe() {                // is there a game server behind this page?
    if (!window.DTNET_SERVER && (window.DTNET_STATIC || !/^https?:$/.test(location.protocol))) return Promise.resolve(false);   // the static build sets DTNET_STATIC
    return new Promise(res => {
      let w; const done = ok => { clearTimeout(t); try { w && w.close(); } catch (e) {} res(ok); };
      const t = setTimeout(() => done(false), 3500);
      try { w = new WebSocket(this.url()); w.onopen = () => done(true); w.onerror = () => done(false); } catch (e) { done(false); }
    });
  },
  connect() {
    this.wanted = true;
    try { this.ws = new WebSocket(this.url()); } catch (e) { return this.lost(); }
    this.ws.onopen = () => this.ws.send(JSON.stringify({ t: "hello", table: this.table, name: this.name, code: this.code }));
    this.ws.onmessage = ev => { let m; try { m = JSON.parse(ev.data); } catch (e) { return; } this.on(m); };
    this.ws.onclose = () => this.lost();
  },
  lost() {
    const wasOnline = online;
    this.ws = null;
    if (!this.wanted) return;
    $("#net").hidden = !wasOnline;
    if (!wasOnline) $("#jerr").textContent = "Can't reach the table yet – trying again…";
    this.peers.clear(); renderPeople(); renderCursors();
    setTimeout(() => { if (this.wanted) this.connect(); }, Math.min(8000, 1000 * ++this.retry));
  },
  leave() { this.wanted = false; online = false; try { this.ws && this.ws.close(); } catch (e) {} this.ws = null; this.peers.clear(); },
  send(m) { if (this.ws && this.ws.readyState === 1) this.ws.send(JSON.stringify(m)); },
  on(m) {
    switch (m.t) {
      case "denied":
        this.wanted = false; try { this.ws.close(); } catch (e) {}
        $("#jcodel").hidden = false; $("#jerr").textContent = this.code ? "That access code isn't right." : "This server needs an access code.";
        $("#jcode").focus(); return;
      case "welcome": {
        const first = !online;
        online = true; this.retry = 0; this.me = { id: m.id, colour: m.colour };
        this.table = m.table; S = DTOps.cleanTable(m.state);
        if (!S.boards.some(b => b.id === bid)) bid = S.boards[0].id;
        this.peers = new Map(m.peers.map(p => [p.id, p]));
        $("#net").hidden = true;
        store.set(PREF_KEY, { name: this.name, table: this.table });
        try { history.replaceState(null, "", "#" + this.table); } catch (e) {}
        if (first) enterBoard(); else { validateRefs(); renderAll(); }
        renderPeople();
        if (!first) toast("Reconnected");
        return;
      }
      case "join": this.peers.set(m.peer.id, m.peer); renderPeople(); toast(`${m.peer.name} joined the table`); return;
      case "leave": { const p = this.peers.get(m.id); this.peers.delete(m.id); renderPeople(); renderCursors(); if (p) toast(`${p.name} left the table`); return; }
      case "cursor": { const p = this.peers.get(m.id); if (p) { p.b = m.b; p.x = m.x; p.y = m.y; renderCursors(); } return; }
      case "sync": S = DTOps.cleanTable(m.state); validateRefs(); renderAll(); return;
      case "op": remoteOp(m.op); return;
    }
  }
};
const sendCursor = throttle((x, y) => { if (online) net.send({ t: "cursor", b: bid, x: Math.round(x), y: Math.round(y) }); }, 50);

function remoteOp(op) {
  DTOps.apply(S, op);
  if (op.t === "reset") bid = S.boards[0].id;
  if (!S.boards.some(b => b.id === bid)) bid = S.boards[0].id;
  validateRefs();
  if (op.t === "up" || op.t === "del" || op.t === "front" || op.t === "clear") {
    if (op.b === bid) renderItems();
    renderDeck();
    if (op.t === "up" && op.b === bid && !dragging(op.it.id)) {
      const it = B().items.find(x => x.id === op.it.id);
      if (it && it.type === "card") sfx("card_place", 0.35);       // a soft tap when someone else moves a card
    }
  } else if (op.t === "meta") { if (op.b === bid) renderFields(); }
  else if (op.t === "link" || op.t === "unlink") { if (op.b === bid) renderLinks(); }
  else renderAll();
}
function validateRefs() {
  const items = B().items;
  if (sel && !items.includes(sel)) sel = null;
  if (editing && !items.includes(editing)) editing = null;
  if (drag && !items.includes(drag.it)) drag = null;
  if (selLink && !B().links.some(l => l.id === selLink)) selLink = null;
}

// ---------------------------------------------------------------- MENU (the Figma "DTNET+ About" section)
let page = 0;
function renderMenu() {
  $("#tabs").innerHTML = PAGES.map((p, i) => `<button class="${i === page ? "pri" : ""}" data-i="${i}">${esc(p.tab)}</button>`).join("");
  const p = PAGES[page], box = $("#page");
  if (p.image) box.innerHTML = `<img src="${p.image}" alt="${esc(p.title)} card">`;
  else {
    box.innerHTML = `<div class="tcard"><i></i><h2 class="head">${esc(p.title)}</h2><p></p></div>`;
    const t = box.querySelector("p"); t.textContent = p.body;
    let fs = 24.5; while (t.offsetTop + t.offsetHeight > 800 - 46 - 26 && fs > 15) { fs -= 0.5; t.style.fontSize = fs + "px"; }
  }
  $("#art").src = p.art;
  $("#teamlink").hidden = !p.link;
  $("#prev").disabled = page === 0; $("#next").disabled = page === PAGES.length - 1;
  $("#bcont").disabled = !hasContent();
  // online: the join panel replaces the solo buttons
  $("#menubtns").hidden = net.available; $("#join").hidden = !net.available;
  if (net.available) {
    $("#jtitle").textContent = online ? `You're at table “${net.table}”` : "Join a table";
    $("#jsub").textContent = online ? "Go back to the table, or join a different one." : "Everyone who joins the same table shares the gameboards live.";
    $("#jgo").textContent = online ? "Switch to this table" : "Join table";
    $("#jback").hidden = !online; $("#jreset").hidden = !online;
    $("#jback").className = "pri";
    joinChanged();
    $("#invite").hidden = !online;
    if (online) { const il = $("#ilink"); il.textContent = il.title = `${window.DTNET_SHARE_URL || location.origin + location.pathname}#${net.table}`; }
  }
}
$("#tabs").addEventListener("click", e => { const b = e.target.closest("button"); if (b) { page = +b.dataset.i; renderMenu(); } });
$("#prev").onclick = () => { page = Math.max(0, page - 1); renderMenu(); };
$("#next").onclick = () => { page = Math.min(PAGES.length - 1, page + 1); renderMenu(); };
// "Back to <site>" button: only when the page sets DTNET_BACK_URL (the WordPress plugin does)
if (window.DTNET_BACK_URL) {
  const bk = $("#backsite");
  bk.textContent = "‹ " + (window.DTNET_BACK_LABEL || "Back to website");
  bk.hidden = false;
  bk.onclick = () => {
    const url = String(window.DTNET_BACK_URL);
    try { (window.top || window).location.href = url; }        // leave the embedding page too, not just the frame
    catch (e) { location.href = url; }
  };
}
$("#teamlink").onclick = () => { const a = el("a"); a.href = "https://www.dtnetplus.ac.uk/"; a.target = "_blank"; a.rel = "noopener"; a.click(); };
$("#bnew").onclick = () => hasContent()
  ? confirmBox("Start a new session? Your current boards will be cleared.", () => { act({ t: "reset", board: { id: DTOps.newId(), name: "Board 1" } }); bid = S.boards[0].id; enterBoard(); })
  : (act({ t: "reset", board: { id: DTOps.newId(), name: "Board 1" } }), bid = S.boards[0].id, enterBoard());
$("#bcont").onclick = () => enterBoard();
$("#bmenu").onclick = () => { stopEdit(); sel = null; $("#game").hidden = true; $("#menu").hidden = false; renderMenu(); };
function enterBoard() { $("#menu").hidden = true; $("#game").hidden = false; sel = null; viewFit(); renderAll(); }

// join form
$("#join").addEventListener("submit", e => {
  e.preventDefault();
  const name = $("#jname").value.trim(), table = $("#jtable").value.trim().toLowerCase().replace(/[^a-z0-9-]+/g, "-").replace(/^-+|-+$/g, "");
  if (!name || !table) { $("#jerr").textContent = "Please enter your name and a table name."; return; }
  $("#jerr").textContent = "";
  if (online && table === net.table && name === net.name) { enterBoard(); return; }
  net.leave(); net.name = name; net.table = table; net.code = $("#jcode").value.trim(); net.connect();
});
$("#jback").onclick = () => enterBoard();
// when already at a table, "Switch" only appears once a different name or table is typed
function joinChanged() {
  if (!online) { $("#jgo").hidden = false; return; }
  const t = $("#jtable").value.trim().toLowerCase().replace(/[^a-z0-9-]+/g, "-").replace(/^-+|-+$/g, "");
  $("#jgo").hidden = t === net.table && $("#jname").value.trim() === net.name;
}
$("#jname").addEventListener("input", joinChanged); $("#jtable").addEventListener("input", joinChanged);
$("#jreset").onclick = () => confirmBox(`Start a new session for table “${net.table}”? This clears every board for everyone at the table.`, () => { act({ t: "reset", board: { id: DTOps.newId(), name: "Board 1" } }); bid = S.boards[0].id; enterBoard(); });
$("#icopy").onclick = async () => { try { await navigator.clipboard.writeText($("#ilink").textContent); toast("Link copied"); } catch (e) { toast("Select the link and copy it"); } };

// ---------------------------------------------------------------- view (zoom + pan)
let vs = 1, vx = 0, vy = 0;
const boardEl = $("#board"), vp = $("#vp");
function applyView() { boardEl.style.transform = `translate(${vx}px,${vy}px) scale(${vs})`; renderCursors(); }
function viewFit() { const aw = VPW - 40, ah = VPH - 100; vs = Math.min(aw / BW, ah / BH); vx = 20 + (aw - BW * vs) / 2; vy = 16 + (ah - BH * vs) / 2; applyView(); }
function zoomAt(px, py, ns) { ns = Math.max(0.35, Math.min(3, ns)); const bx = (px - vx) / vs, by = (py - vy) / vs; vs = ns; vx = px - bx * vs; vy = py - by * vs; applyView(); }
const toBoard = e => { const [x, y] = sp(e); return [(x - vx) / vs, (y - 64 - vy) / vs]; };
vp.addEventListener("wheel", e => { e.preventDefault(); const [x, y] = sp(e); zoomAt(x, y - 64, vs * (e.deltaY < 0 ? 1.12 : 1 / 1.12)); }, { passive: false });
$("#zout").onclick = () => zoomAt(VPW / 2, VPH / 2, vs / 1.2);
$("#zin").onclick = () => zoomAt(VPW / 2, VPH / 2, vs * 1.2);
$("#zfit").onclick = viewFit;

// ---------------------------------------------------------------- rendering
function renderTabs() {
  $("#btabs").innerHTML = S.boards.map(b => `<button class="${b.id === bid ? "pri" : ""}" data-b="${esc(b.id)}">${esc(b.name)}</button>`).join("");
  $("#badd").hidden = S.boards.length >= DTOps.MAX_BOARDS;
  $("#bdel").hidden = S.boards.length < 2;
}
function switchBoard(id) { stopEdit(); bid = id; sel = null; selLink = null; itemsEl.innerHTML = ""; nodes.clear(); renderAll(); }
$("#btabs").addEventListener("click", e => { const b = e.target.closest("button"); if (b) switchBoard(b.dataset.b); });
$("#badd").onclick = () => { const id = DTOps.newId(); if (act({ t: "addB", board: { id, name: "Board " + (S.boards.length + 1) } })) switchBoard(id); };
$("#bclear").onclick = () => confirmBox(`Remove every card and post-it from ${B().name}${online ? " for everyone at the table" : ""}?`, () => { act({ t: "clear", b: bid }); sel = null; editing = null; renderAll(); });
$("#bdel").onclick = () => confirmBox(`Delete ${B().name} and everything on it${online ? " for everyone at the table" : ""}?`, () => { act({ t: "delB", b: bid }); switchBoard(S.boards[0].id); });

function renderFields() {
  const b = B();
  if (document.activeElement !== $("#fproj")) $("#fproj").value = b.project;
  if (document.activeElement !== $("#fiter")) $("#fiter").value = b.iteration;
  $("#tconf").classList.toggle("on", !!b.conflict); $("#tres").classList.toggle("on", !!b.resolution);
  let svg = "";
  for (const [k, d] of Object.entries(DEC)) {
    const on = b.decision === k;
    svg += `<polygon data-d="${k}" points="${d.pts}" style="fill:${on ? d.col : "transparent"};fill-opacity:${on ? .92 : 0}"></polygon>`;
    if (on) svg += `<text x="${d.lab[0]}" y="${d.lab[1]}" fill="${d.ink}">${k}</text>`;
  }
  $("#dec").innerHTML = svg;
}
$("#dec").addEventListener("pointerdown", e => { const p = e.target.closest("polygon"); if (!p) return; e.stopPropagation(); act({ t: "meta", b: bid, p: { decision: B().decision === p.dataset.d ? "" : p.dataset.d } }); renderFields(); });
$("#fproj").addEventListener("input", e => { B().project = e.target.value; shareMeta({ project: e.target.value }); });
$("#fiter").addEventListener("input", e => { B().iteration = e.target.value; shareMeta({ iteration: e.target.value }); });
for (const id of ["#fproj", "#fiter"]) { $(id).addEventListener("pointerdown", e => e.stopPropagation()); $(id).addEventListener("keydown", e => { if (e.key === "Enter" || e.key === "Escape") e.target.blur(); }); }
$("#tconf").addEventListener("pointerdown", e => { e.stopPropagation(); act({ t: "meta", b: bid, p: { conflict: !B().conflict } }); renderFields(); });
$("#tres").addEventListener("pointerdown", e => { e.stopPropagation(); act({ t: "meta", b: bid, p: { resolution: !B().resolution } }); renderFields(); });

// items are kept as DOM nodes keyed by id and updated in place, so live changes don't disturb typing
const itemsEl = $("#items"), nodes = new Map();
function fitText(d, minus) { let f = 22; d.style.fontSize = f + "px"; while (d.scrollHeight > NS - minus && f > 9) { f -= 1; d.style.fontSize = f + "px"; } }
function renderItems() {
  const items = B().items, keep = new Set(items.map(i => i.id));
  for (const [id, n] of nodes) if (!keep.has(id)) { n.remove(); nodes.delete(id); }
  for (const it of items) {
    let n = nodes.get(it.id);
    if (!n || n.dataset.type !== it.type) {
      if (n) n.remove();
      n = el("div", "item " + it.type); n.dataset.type = it.type; n.dataset.id = it.id;
      if (it.type === "card" || it.type === "icon") n.innerHTML = `<img alt="" draggable="false">`; else n.innerHTML = '<div class="nt"></div>' + NODES_HTML;
      nodes.set(it.id, n); itemsEl.append(n);
    }
    n.style.left = it.x + "px"; n.style.top = it.y + "px";
    n.classList.toggle("sel", it === sel);
    if (it.type === "card") {
      const src = it.flipped ? reverse(it.key) : front(it.key), img = n.querySelector("img");
      if (img.getAttribute("src") !== src) { img.src = src; img.alt = CARD[it.key] ? CARD[it.key].title : ""; }
    } else if (it.type === "icon") {
      const img = n.querySelector("img");
      if (img.getAttribute("src") !== ICON_URL[it.kind]) { img.src = ICON_URL[it.kind]; img.alt = ICON_NAME[it.kind]; }
    } else {
      n.style.background = NOTE_COLS[it.col % NOTE_COLS.length];
      if (it !== editing) {
        let t = n.querySelector(".nt");
        if (!t) { n.innerHTML = '<div class="nt"></div>' + NODES_HTML; n.classList.remove("editing"); t = n.querySelector(".nt"); }
        if (t.textContent !== it.text || !t.style.fontSize) { t.textContent = it.text; fitText(t, 24); }
      }
    }
  }
  // stacking order follows the item list (last = on top), with icons always above cards and post-its
  const order = stacked(), cur = itemsEl.children;
  if (cur.length !== order.length || order.some((it, i) => cur[i] !== nodes.get(it.id))) {
    const focused = document.activeElement;
    for (const it of order) itemsEl.append(nodes.get(it.id));
    if (focused && focused.tagName === "TEXTAREA" && itemsEl.contains(focused)) focused.focus();
  }
  renderLinks();
}
const stacked = () => { const a = B().items; return [...a.filter(i => i.type !== "icon"), ...a.filter(i => i.type === "icon")]; };
function renderLinks() {
  const g = $("#lg"); if (!g) return;
  const notes = new Map(B().items.filter(i => i.type === "note").map(i => [i.id, i]));
  let h = "";
  for (const l of B().links) {
    const a = notes.get(l.from), b = notes.get(l.to); if (!a || !b) continue;
    const d = linkPath(sidePoint(a, l.fs), sidePoint(b, l.ts)), on = l.id === selLink;
    h += `<path class="hitp" data-l="${esc(l.id)}" d="${d}"/><path class="ln${on ? " sel" : ""}" d="${d}" marker-end="url(#${on ? "arws" : "arw"})"/>`;
  }
  if (linkDrag) h += `<path class="tmp" d="${linkDrag.d || ""}"/>`;
  g.innerHTML = h;
}
function renderAll() { renderTabs(); renderFields(); renderItems(); renderDeck(); renderCursors(); }
const hit = (bx, by) => { const a = stacked(); for (let i = a.length - 1; i >= 0; i--) { const it = a[i], [w, h] = size(it); if (bx >= it.x && by >= it.y && bx <= it.x + w && by <= it.y + h) return it; } return null; };

// other players: names in the top bar, pointers on the board
function renderPeople() {
  const box = $("#people"); box.hidden = !online;
  if (!online) return;
  const list = [{ name: net.name + " (you)", colour: net.me.colour }, ...net.peers.values()];
  box.innerHTML = list.slice(0, 5).map(p => `<span title="${esc(p.name)}"><i style="background:${p.colour}"></i>${esc(p.name)}</span>`).join("")
    + (list.length > 5 ? `+${list.length - 5}` : "");
}
function renderCursors() {
  const box = $("#cursors"); if (!box) return;
  if (!online) { box.innerHTML = ""; return; }
  const seen = new Set();
  for (const p of net.peers.values()) {
    if (p.b !== bid || p.x == null || p.x < -500) continue;
    seen.add(String(p.id));
    let c = box.querySelector(`[data-p="${p.id}"]`);
    if (!c) {
      c = el("div", "cur"); c.dataset.p = p.id;
      c.innerHTML = `<svg width="22" height="26" viewBox="0 0 22 26"><path d="M2 2 L2 21 L7.5 16 L11 24 L14.5 22.5 L11 15 L18 15 Z" fill="${p.colour}" stroke="#fff" stroke-width="2" stroke-linejoin="round"/></svg><b style="background:${p.colour}"></b>`;
      c.querySelector("b").textContent = p.name; box.append(c);
    }
    c.style.transform = `translate(${p.x}px,${p.y}px) scale(${1 / vs})`;
  }
  for (const c of [...box.children]) if (!seen.has(c.dataset.p)) c.remove();
}

// ---------------------------------------------------------------- post-it editing
function beginEdit(it) {
  if (editing && editing !== it) stopEdit();
  editing = it; sel = it; renderItems();
  const n = nodes.get(it.id); if (!n) return;
  n.classList.add("editing"); n.innerHTML = NODES_HTML;
  const ta = el("textarea"); ta.maxLength = 400; ta.value = it.text; ta.setAttribute("aria-label", "Post-it text");
  n.prepend(ta); fitText(ta, 22);
  ta.addEventListener("input", () => { it.text = ta.value; fitText(ta, 22); shareItem(it); });
  ta.addEventListener("keydown", e => { if (e.key === "Escape") { e.preventDefault(); stopEdit(); } e.stopPropagation(); });
  ta.addEventListener("pointerdown", e => e.stopPropagation());
  ta.focus(); ta.setSelectionRange(ta.value.length, ta.value.length);
}
function stopEdit() {
  if (!editing) return;
  const it = editing; editing = null;
  act({ t: "up", b: bid, it });              // make sure the final text is shared
  const n = nodes.get(it.id); if (n) { n.innerHTML = '<div class="nt"></div>' + NODES_HTML; n.classList.remove("editing"); }
  renderItems();
}

// ---------------------------------------------------------------- placing
function placeCard(key, x, y, snd = "card_place", flipped = false) {
  const done = act({ t: "up", b: bid, it: { id: DTOps.newId(), type: "card", key, x, y, flipped } });
  if (!done) return null;
  sel = B().items.find(i => i.id === done.it.id); if (snd) sfx(snd);
  renderItems(); renderDeck(); return sel;
}
function placeInSlot(key, slot, flipped = false) {
  const [cx, cy] = slot === "benefit" ? [216, 1027] : slot === "harm" ? [1471, 1034] : [842, 938];
  const n = B().items.filter(it => { const [w, h] = size(it); return Math.hypot(it.x + w / 2 - cx, it.y + h / 2 - cy) < 60; }).length;
  return placeCard(key, cx - CW / 2 + n * 16, cy - CH / 2 + n * 10, "card_deal", flipped);
}
function spotFree(x, y, gap, S2 = NS) {
  if (x < 20 || y < 20 || x + S2 > BW - 20 || y + S2 > BH - 20) return false;
  return !B().items.some(it => { const [w, h] = size(it); return x < it.x + w + gap && x + S2 + gap > it.x && y < it.y + h + gap && y + S2 + gap > it.y; });
}
function addNote(col) {
  const gap = 24, step = NS + gap;
  let cx = (VPW / 2 - vx) / vs - NS / 2, cy = (VPH / 2 - vy) / vs - NS / 2;
  cx = Math.max(20, Math.min(BW - NS - 20, cx)); cy = Math.max(20, Math.min(BH - NS - 20, cy));
  let pos = spotFree(cx, cy, gap) ? [cx, cy] : null;
  for (let r = 1; r <= 8 && !pos; r++) for (let gy = -r; gy <= r && !pos; gy++) for (let gx = -r; gx <= r && !pos; gx++) {
    if (Math.max(Math.abs(gx), Math.abs(gy)) !== r) continue;
    if (spotFree(cx + gx * step, cy + gy * step, gap)) pos = [cx + gx * step, cy + gy * step];
  }
  if (!pos) { const n = B().items.length % 10; pos = [Math.min(BW - NS - 20, cx + n * 18), Math.min(BH - NS - 20, cy + n * 18)]; }
  const done = act({ t: "up", b: bid, it: { id: DTOps.newId(), type: "note", x: pos[0], y: pos[1], text: "", col } });
  if (!done) return;
  sfx("note_place"); beginEdit(B().items.find(i => i.id === done.it.id));
}
/** Icons stick to the selected card or post-it (top-right corner); otherwise they go in the middle of the view. */
function addIcon(kind) {
  let x, y;
  if (sel && sel.type !== "icon") {
    const [w] = size(sel), on = B().items.filter(i => i.type === "icon" && insideOf(i, sel)).length;
    x = sel.x + w - IS + 10 - on * (IS - 8); y = sel.y - 14;
  } else {
    const cx = (VPW / 2 - vx) / vs - IS / 2, cy = (VPH / 2 - vy) / vs - IS / 2;
    x = cx; y = cy;
    for (let r = 1; r <= 10 && !spotFree(x, y, 10, IS); r++) { x = cx + (r % 2 ? r : -r) * 30; y = cy + Math.floor(r / 2) * 30; }
  }
  const done = act({ t: "up", b: bid, it: { id: DTOps.newId(), type: "icon", kind, x, y } });
  if (!done) return;
  sfx("note_place", 0.7); renderItems();
}
const insideOf = (ic, it) => { const [w, h] = size(it), cx = ic.x + IS / 2, cy = ic.y + IS / 2; return cx >= it.x - 4 && cx <= it.x + w + 4 && cy >= it.y - 30 && cy <= it.y + h + 4; };
for (const k of DTOps.ICONS) { const b = el("button"); b.title = "Add " + ICON_NAME[k].toLowerCase() + (k === "star" ? "" : "") ; b.setAttribute("aria-label", b.title); b.innerHTML = `<img src="${ICON_URL[k]}" alt="">`; b.onclick = () => addIcon(k); $("#icons").append(b); }
NOTE_COLS.forEach((c, i) => { const b = el("button", "sw"); b.style.background = c; b.title = "Add a post-it"; b.onclick = () => addNote(i); $("#notes").append(b); });
function delLink(id) { act({ t: "unlink", b: bid, id }); if (selLink === id) selLink = null; renderLinks(); }
function del(it) { if (editing === it) editing = null; act({ t: "del", b: bid, id: it.id }); if (sel === it) sel = null; renderItems(); renderDeck(); }
function flip(it) { act({ t: "up", b: bid, it: Object.assign({}, it, { flipped: !it.flipped }) }); sfx("card_flip"); renderItems(); }
function toFront(it) { const a = B().items; if (a[a.length - 1] !== it) act({ t: "front", b: bid, id: it.id }); }

// ---------------------------------------------------------------- board pointer interaction
let drag = null, pan = null, lastT = 0, lastIt = null, linkDrag = null;
const dragging = id => drag && drag.it.id === id;
vp.addEventListener("pointerdown", e => {
  if (e.button === 2) return;
  // start a connector from one of a post-it's side dots
  const nd = e.target.closest(".node");
  if (nd) {
    const n = nd.closest(".note"), from = B().items.find(i => i.id === n.dataset.id);
    if (from) {
      if (editing) stopEdit();
      linkDrag = { from, fs: nd.dataset.s, d: "" }; boardEl.classList.add("linking");
      vp.setPointerCapture(e.pointerId); return;
    }
  }
  // select a connector
  const hp = e.target.closest(".hitp");
  if (hp) { if (editing) stopEdit(); selLink = hp.dataset.l; sel = null; renderItems(); return; }
  if (selLink) { selLink = null; renderLinks(); }
  const [bx, by] = toBoard(e), it = hit(bx, by);
  if (editing && it !== editing) stopEdit();
  if (it) {
    toFront(it); sel = it;
    const dbl = performance.now() - lastT < 380 && lastIt === it; lastT = performance.now(); lastIt = it;
    renderItems();
    if (dbl) { if (it.type === "card") viewer({ key: it.key, item: it }); else beginEdit(it); return; }
    if (editing === it) return;
    // icons stuck on this card / post-it travel with it
    const riders = it.type === "icon" ? [] : B().items.filter(i => i.type === "icon" && insideOf(i, it)).map(i => ({ it: i, dx: i.x - it.x, dy: i.y - it.y }));
    drag = { it, dx: bx - it.x, dy: by - it.y, moved: false, riders };
    if (it.type === "card") sfx("card_pick", 0.7);
  } else {
    sel = null; lastIt = null; renderItems();
    pan = { x: e.clientX, y: e.clientY, vx, vy }; vp.classList.add("panning");
  }
  vp.setPointerCapture(e.pointerId);
});
vp.addEventListener("pointermove", e => {
  const [bx, by] = toBoard(e);
  sendCursor(bx, by);
  if (!drag && !pan) markNear(noteNear(bx, by));
  if (linkDrag) {
    const a = sidePoint(linkDrag.from, linkDrag.fs), k = Math.max(40, Math.hypot(bx - a[0], by - a[1]) * 0.35);
    linkDrag.d = `M${a[0]} ${a[1]} C${a[0] + a[2] * k} ${a[1] + a[3] * k} ${bx} ${by} ${bx} ${by}`;
    const tgt = document.elementFromPoint(e.clientX, e.clientY);
    for (const h of document.querySelectorAll(".node.hot")) h.classList.remove("hot");
    if (tgt && tgt.classList.contains("node")) tgt.classList.add("hot");
    renderLinks(); return;
  }
  if (drag) {
    const [w, h] = size(drag.it);
    const nx = Math.max(-w / 2, Math.min(BW - w / 2, bx - drag.dx)), ny = Math.max(-h / 2, Math.min(BH - h / 2, by - drag.dy));
    if (nx !== drag.it.x || ny !== drag.it.y) {
      drag.it.x = nx; drag.it.y = ny; drag.moved = true;
      const n = nodes.get(drag.it.id); if (n) { n.style.left = nx + "px"; n.style.top = ny + "px"; }
      shareItem(drag.it);
      for (const r of drag.riders) {
        r.it.x = nx + r.dx; r.it.y = ny + r.dy;
        const rn = nodes.get(r.it.id); if (rn) { rn.style.left = r.it.x + "px"; rn.style.top = r.it.y + "px"; }
        shareItem(r.it);
      }
      if (drag.it.type === "note") renderLinks();
    }
  } else if (pan) { vx = pan.vx + (e.clientX - pan.x) / SC; vy = pan.vy + (e.clientY - pan.y) / SC; applyView(); }
});
vp.addEventListener("pointerleave", () => { if (online) net.send({ t: "cursor", b: bid, x: -9999, y: -9999 }); });
const endPtr = e => {
  if (linkDrag) {
    // finish on a dot, or anywhere on a post-it (the nearest side is used)
    const tgt = e && document.elementFromPoint(e.clientX, e.clientY), from = linkDrag.from, fs = linkDrag.fs;
    linkDrag = null; boardEl.classList.remove("linking");
    for (const h of document.querySelectorAll(".node.hot")) h.classList.remove("hot");
    const nEl = tgt && tgt.closest(".note"), [ex, ey] = toBoard(e);
    const to = (nEl && B().items.find(i => i.id === nEl.dataset.id)) || noteNear(ex, ey, 24);
    if (to && to !== from) {
      let ts = tgt && tgt.classList.contains("node") && tgt.closest(".note") === nodes.get(to.id) ? tgt.dataset.s : null;
      if (!ts) { const [bx, by] = toBoard(e); ts = Object.keys(SIDE_PT).reduce((best, s) => { const p = sidePoint(to, s); const d = Math.hypot(p[0] - bx, p[1] - by); return d < best[1] ? [s, d] : best; }, ["t", 1e9])[0]; }
      if (act({ t: "link", b: bid, l: { id: DTOps.newId(), from: from.id, fs, to: to.id, ts } })) sfx("note_place", 0.6);
      else toast("Those post-its are already connected");
    }
    renderLinks(); return;
  }
  if (drag) {
    if (drag.moved) {
      act({ t: "up", b: bid, it: drag.it });
      for (const r of drag.riders) act({ t: "up", b: bid, it: r.it });
      sfx(drag.it.type === "card" ? "card_place" : "note_place", drag.it.type === "card" ? 1 : drag.it.type === "icon" ? 0.5 : 0.8);
    }
    drag = null;
  }
  if (pan) { pan = null; vp.classList.remove("panning"); }
};
vp.addEventListener("pointerup", endPtr); vp.addEventListener("pointercancel", endPtr);
vp.addEventListener("contextmenu", e => {
  e.preventDefault();
  const hp = e.target.closest(".hitp");
  if (hp) { selLink = hp.dataset.l; renderLinks(); const [x, y] = sp(e); ctxMenu(x, y, [["Delete connector", () => delLink(hp.dataset.l), "d"]]); return; }
  const [bx, by] = toBoard(e), it = hit(bx, by); if (!it) return;
  stopEdit(); toFront(it); sel = it; renderItems();
  const [x, y] = sp(e);
  if (it.type === "icon") { ctxMenu(x, y, [["Delete icon", () => del(it), "d"]]); return; }
  ctxMenu(x, y, it.type === "card"
    ? [["Inspect card", () => viewer({ key: it.key, item: it })], ["Flip card", () => flip(it)], ["Delete", () => del(it), "d"]]
    : [["Edit text", () => beginEdit(it)], ["Change colour", () => { act({ t: "up", b: bid, it: Object.assign({}, it, { col: (it.col + 1) % NOTE_COLS.length }) }); renderItems(); }], ["Delete", () => del(it), "d"]]);
});
addEventListener("keydown", e => {
  if (e.target.matches("input,textarea")) return;
  if (e.key === "Escape" && !$("#ov").hidden) { closeOv(); return; }
  if ($("#game").hidden || !$("#ov").hidden) return;
  if (e.key === "Delete" && selLink) { delLink(selLink); e.preventDefault(); }
  else if (e.key === "Delete" && sel) { del(sel); e.preventDefault(); }
  else if ((e.key === "f" || e.key === "F") && sel && sel.type === "card") flip(sel);
  else if (e.key === "m" || e.key === "M") { soundOn = !soundOn; toast(soundOn ? "Sound on" : "Sound off (press M to turn it back on)"); }
});

// ---------------------------------------------------------------- deck panel
let tab = "benefit";
function renderDeck() {
  $("#tben").className = tab === "benefit" ? "pri" : ""; $("#tharm").className = tab === "harm" ? "pri" : "";
  $("#tben").textContent = `Benefits (${nB})`; $("#tharm").textContent = `Harms (${nH})`;
  $("#draw").textContent = `Draw a random ${tab} card`;
  const used = new Set(B().items.filter(i => i.type === "card").map(i => i.key));
  const list = $("#list"), top = list.scrollTop;
  list.innerHTML = DECK.filter(c => c.set === tab).map(c =>
    `<div class="th${used.has(c.key) ? " used" : ""}" data-k="${c.key}"><img src="${front(c.key)}" alt="" loading="lazy">${used.has(c.key) ? '<span class="badge">On board</span>' : ""}<div class="tt"><i style="background:${c.colour}"></i><span>${esc(c.title.length > 52 ? c.title.slice(0, 51).trim() + "…" : c.title)}</span></div></div>`).join("");
  list.scrollTop = top;
}
$("#tben").onclick = () => { tab = "benefit"; renderDeck(); $("#list").scrollTop = 0; };
$("#tharm").onclick = () => { tab = "harm"; renderDeck(); $("#list").scrollTop = 0; };
$("#draw").onclick = () => {
  const used = new Set(B().items.filter(i => i.type === "card").map(i => i.key));
  const all = DECK.filter(c => c.set === tab).map(c => c.key), pool = all.filter(k => !used.has(k));
  const list = pool.length ? pool : all, key = list[Math.floor(Math.random() * list.length)];
  const it = placeInSlot(key, tab); if (it) viewer({ key, item: it, drawn: true });
};
const ghost = $("#ghost"); let dnew = null;
$("#list").addEventListener("pointerdown", e => {
  const t = e.target.closest(".th"); if (!t || e.button !== 0) return;
  e.preventDefault(); const [x, y] = sp(e);
  dnew = { key: t.dataset.k, x, y, moved: false }; sfx("card_pick", 0.6);
  ghost.src = front(dnew.key); ghost.style.width = CW * vs + "px"; ghost.style.height = CH * vs + "px";
  document.addEventListener("pointermove", dmove); document.addEventListener("pointerup", dup, { once: true });
});
function dmove(e) {
  const [x, y] = sp(e); if (Math.hypot(x - dnew.x, y - dnew.y) > 8) dnew.moved = true;
  if (dnew.moved) { ghost.style.display = "block"; ghost.style.left = x - CW * vs / 2 + "px"; ghost.style.top = y - CH * vs / 2 + "px"; }
}
function dup(e) {
  document.removeEventListener("pointermove", dmove); ghost.style.display = "none";
  const [x, y] = sp(e);
  if (dnew.moved && x < VPW && y > 64) { const [bx, by] = toBoard(e); placeCard(dnew.key, bx - CW / 2, by - CH / 2); }
  else if (!dnew.moved) viewer({ key: dnew.key, fromPanel: true });
  dnew = null;
}

// ---------------------------------------------------------------- overlays
const ov = $("#ov");
function openOv(html, cls, closeOnBack = true) {
  ov.innerHTML = `<div class="back"></div><div class="panel ${cls}">${html}</div>`; ov.hidden = false;
  if (closeOnBack) ov.querySelector(".back").addEventListener("pointerdown", closeOv);
  return ov.querySelector(".panel");
}
function closeOv() { ov.hidden = true; ov.innerHTML = ""; }
function confirmBox(text, yes) {
  const p = openOv(`<h3 class="head">Are you sure?</h3><p></p><div class="acts"><button id="cno">Cancel</button><button class="dan" id="cyes">Yes</button></div>`, "confirm");
  p.querySelector("p").textContent = text;
  p.querySelector("#cno").onclick = closeOv; p.querySelector("#cyes").onclick = () => { closeOv(); yes(); };
}
function ctxMenu(x, y, opts) {
  const p = openOv("", "ctx"); ov.querySelector(".back").style.background = "transparent";
  p.style.left = Math.min(x, 1920 - 220) + "px"; p.style.top = Math.min(y, 1080 - opts.length * 42 - 20) + "px";
  opts.forEach(([label, fn, c]) => { const b = el("button", c || ""); b.textContent = label; b.onclick = () => { closeOv(); fn(); }; p.append(b); });
}
function viewer(o) {
  const c = CARD[o.key]; let up = o.item ? !!o.item.flipped : false;
  const p = openOv(`<span class="side" style="left:40px"></span><span class="side" style="left:436px"></span>
    <img style="left:40px" src="${front(o.key)}" alt="Front of the card"><img style="left:436px" src="${reverse(o.key)}" alt="Reverse of the card">
    <div class="info">${o.drawn ? '<p class="kind" style="color:var(--muted);font-size:20px">You drew…</p>' : ""}
      <p class="kind">${c.set === "benefit" ? "SOCIETAL BENEFIT" : "SOCIETAL HARM"}</p>
      <span class="chip" style="background:${c.colour}">${esc(c.category)}</span><h3 class="head">${esc(c.title)}</h3><p>${esc(c.text)}</p></div>
    <div class="acts"><button id="vflip"></button>${o.fromPanel ? '<button class="pri" id="vplace" style="width:260px">Place in Area</button>' : ""}<button class="close ${o.fromPanel ? "" : "pri"}" id="vclose">Close</button></div>`, "viewer");
  const sides = p.querySelectorAll(".side");
  const draw = () => {
    if (o.item) up = !!o.item.flipped;
    const tag = o.item ? "  (face up on board)" : "  (face up when placed)";
    sides[0].textContent = "Front" + (!up ? tag : ""); sides[1].textContent = "Reverse" + (up ? tag : "");
    p.querySelector("#vflip").textContent = up ? "Front up" : "Reverse up";
  };
  draw();
  p.querySelector("#vflip").onclick = () => { if (o.item) flip(o.item); else { up = !up; sfx("card_flip"); } draw(); };
  p.querySelector("#vclose").onclick = closeOv;
  if (o.fromPanel) p.querySelector("#vplace").onclick = () => { closeOv(); placeInSlot(o.key, "play", up); };
}

// ---------------------------------------------------------------- PDF export (each player can export the shared table)
let downloads = null;
try { if (window.claude && claude.use) claude.use("downloads").then(d => { downloads = d; }).catch(() => {}); } catch (e) {}
const imgCache = {};
const getImg = src => imgCache[src] ||= new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = rej; i.src = src; });
function wrapLines(ctx, text, maxw) {
  const out = [];
  for (const para of String(text).split("\n")) {
    let line = "";
    for (const w of para.split(" ")) { const t = line ? line + " " + w : w; if (ctx.measureText(t).width > maxw && line) { out.push(line); line = w; } else line = t; }
    out.push(line);
  }
  return out;
}
async function renderBoardCanvas(b) {
  const K = 2380 / BW, cv = document.createElement("canvas"); cv.width = 2380; cv.height = 1680;
  const g = cv.getContext("2d"); g.scale(K, K); g.fillStyle = "#fff"; g.fillRect(0, 0, BW, BH);
  g.drawImage(await getImg("ui/gameboard.webp"), 0, 0, BW, BH);
  g.textBaseline = "middle"; g.fillStyle = "#1c262b"; g.font = '700 19px "Source Sans 3"';
  if (b.project) g.fillText(b.project, 482, 1062, 150);
  if (b.iteration) { g.textAlign = "center"; g.fillText(b.iteration, 463, 1108, 90); g.textAlign = "left"; }
  if (b.decision && DEC[b.decision]) {
    const d = DEC[b.decision], p = d.pts.split(" ").map(s => s.split(",").map(Number));
    g.globalAlpha = 0.92; g.fillStyle = d.col; g.beginPath(); p.forEach(([x, y], i) => i ? g.lineTo(x, y) : g.moveTo(x, y)); g.fill(); g.globalAlpha = 1;
    g.fillStyle = d.ink; g.font = '700 17px "Source Sans 3"'; g.textAlign = "center"; g.fillText(b.decision, d.lab[0], d.lab[1]); g.textAlign = "left";
  }
  g.fillStyle = "rgba(122,236,123,.55)";
  if (b.conflict) g.fillRect(1184, 1079, 80, 24);
  if (b.resolution) g.fillRect(1184, 1113, 103, 24);
  // connectors (under the post-its, with an arrowhead at the far end)
  const notesById = new Map(b.items.filter(i => i.type === "note").map(i => [i.id, i]));
  g.strokeStyle = "#204e5b"; g.fillStyle = "#204e5b"; g.lineWidth = 3;
  for (const l of b.links || []) {
    const na = notesById.get(l.from), nb = notesById.get(l.to); if (!na || !nb) continue;
    const a = sidePoint(na, l.fs), c = sidePoint(nb, l.ts), k = Math.max(40, Math.hypot(c[0] - a[0], c[1] - a[1]) * 0.35);
    const c2 = [c[0] + c[2] * k, c[1] + c[3] * k];
    g.beginPath(); g.moveTo(a[0], a[1]); g.bezierCurveTo(a[0] + a[2] * k, a[1] + a[3] * k, c2[0], c2[1], c[0], c[1]); g.stroke();
    const ang = Math.atan2(c[1] - c2[1], c[0] - c2[0]);
    g.beginPath(); g.moveTo(c[0], c[1]); g.lineTo(c[0] - 14 * Math.cos(ang - 0.45), c[1] - 14 * Math.sin(ang - 0.45)); g.lineTo(c[0] - 14 * Math.cos(ang + 0.45), c[1] - 14 * Math.sin(ang + 0.45)); g.closePath(); g.fill();
  }
  const ordered = [...b.items.filter(i => i.type !== "icon"), ...b.items.filter(i => i.type === "icon")];
  for (const it of ordered) {
    const [w, h] = size(it);
    if (it.type === "icon") { g.save(); g.shadowColor = "rgba(0,0,0,.25)"; g.shadowBlur = 4; g.shadowOffsetX = 2; g.shadowOffsetY = 3; g.drawImage(await getImg(ICON_URL[it.kind]), it.x, it.y, w, h); g.restore(); continue; }
    g.save(); g.shadowColor = "rgba(0,0,0,.18)"; g.shadowBlur = 10; g.shadowOffsetX = 3; g.shadowOffsetY = 6;
    if (it.type === "card") g.drawImage(await getImg(it.flipped ? reverse(it.key) : front(it.key)), it.x, it.y, w, h);
    else { g.fillStyle = NOTE_COLS[it.col % NOTE_COLS.length]; g.fillRect(it.x, it.y, w, h); }
    g.restore();
    if (it.type === "note") {
      g.fillStyle = "rgba(0,0,0,.08)"; g.fillRect(it.x, it.y, w, 12);
      let f = 22, lines; g.textBaseline = "top";
      do { g.font = `400 ${f}px "Source Sans 3"`; lines = wrapLines(g, it.text, w - 20); f--; } while (lines.length * (f + 1) * 1.2 > h - 24 && f >= 9);
      f++; g.fillStyle = "#1c262b"; lines.forEach((l, i) => g.fillText(l, it.x + 10, it.y + 18 + i * f * 1.2));
      g.textBaseline = "middle";
    }
  }
  return cv;
}
const pdfSafe = s => String(s).replace(/[‘’]/g, "'").replace(/[“”]/g, '"').replace(/[–—]/g, "-").replace(/…/g, "...").replace(/•/g, "-").replace(/[^\x20-\xff\n]/g, "?");
async function exportPdf() {
  stopEdit(); $("#busy").style.display = "block";
  try {
    await document.fonts.load('400 22px "Source Sans 3"'); await document.fonts.load('700 19px "Source Sans 3"');
    const { jsPDF } = window.jspdf;
    const doc = new jsPDF({ orientation: "landscape", unit: "pt", format: "a3", compress: true });
    const stamp = new Date().toLocaleString("en-GB");
    for (let i = 0; i < S.boards.length; i++) {
      const b = S.boards[i];
      if (i > 0) doc.addPage("a3", "landscape");
      doc.addImage((await renderBoardCanvas(b)).toDataURL("image/jpeg", 0.92), "JPEG", 0, 0, 1190.55, 841.89);
      doc.addPage("a4", "portrait");
      let y = 60; const W = 595.28, M = 50;
      const line = (t, sz, bold, rgb, ind = 0, after = 0) => {
        doc.setFont("helvetica", bold ? "bold" : "normal"); doc.setFontSize(sz); doc.setTextColor(...rgb);
        for (const l of doc.splitTextToSize(pdfSafe(t), W - 2 * M - ind)) {
          if (y > 800) { doc.addPage("a4", "portrait"); y = 60; doc.setFontSize(10); doc.setTextColor(104, 114, 120); doc.text(pdfSafe(b.name + " (continued)"), M, 40); doc.setFont("helvetica", bold ? "bold" : "normal"); doc.setFontSize(sz); doc.setTextColor(...rgb); }
          doc.text(l, M + ind, y); y += sz * 1.32;
        }
        y += after;
      };
      const teal = [32, 78, 91], ink = [28, 38, 43], mut = [104, 114, 120];
      line("DTNET+ Societal Impacts of Digital Twins - session results", 18, 1, teal, 0, 4);
      line(`${b.name}${online ? "   |   table " + net.table : ""}   |   exported ${stamp}`, 11, 0, mut, 0, online ? 2 : 14);
      if (online) line("Players: " + [net.name, ...[...net.peers.values()].map(p => p.name)].join(", "), 11, 0, mut, 0, 14);
      line("Project: " + (b.project || "-"), 12, 0, ink); line("Iteration: " + (b.iteration || "-"), 12, 0, ink);
      line("Review decision: " + (b.decision || "not set"), 12, 0, ink);
      line(`Conflict: ${b.conflict ? "yes" : "no"}      Resolution: ${b.resolution ? "yes" : "no"}`, 12, 0, ink, 0, 6);
      const cards = b.items.filter(t => t.type === "card"), nb = cards.filter(t => CARD[t.key] && CARD[t.key].set === "benefit").length;
      const icons = b.items.filter(t => t.type === "icon"), notesN = b.items.filter(t => t.type === "note").length;
      line(`On the board: ${nb} benefit cards, ${cards.length - nb} harm cards, ${notesN} post-its, ${(b.links || []).length} connectors, ${icons.length} icons`, 12, 1, ink, 0, 16);
      // which icons are stuck to which card or post-it
      const marks = new Map(), loose = [];
      for (const ic of icons) {
        const under = b.items.filter(t => t.type !== "icon" && insideOf(ic, t)).pop();
        if (under) (marks.get(under) || marks.set(under, []).get(under)).push(ICON_NAME[ic.kind].toLowerCase()); else loose.push(ic);
      }
      const tag = t => marks.has(t) ? "  [" + marks.get(t).join(", ") + "]" : "";
      if (!b.items.length) line("Nothing has been placed on this board yet.", 12, 0, mut);
      for (const z of ZONES) {
        const list = b.items.filter(t => { const [w, h] = size(t); return zoneOf(t.x + w / 2, t.y + h / 2) === z && (t.type === "card" ? !!CARD[t.key] : t.type === "icon" ? loose.includes(t) : (t.text.trim() || marks.has(t))); })
          .sort((a, c) => a.y - c.y || a.x - c.x);
        if (!list.length) continue;
        line(z, 14, 1, teal, 0, 4);
        for (const t of list) {
          if (t.type === "card") { const c = CARD[t.key]; line(`- [${c.set === "benefit" ? "Benefit" : "Harm"}] ${c.category}: ${c.title}${t.flipped ? " (reverse up)" : ""}${tag(t)}`, 11, 1, ink, 10, 1); line(c.text, 10, 0, mut, 22, 6); }
          else if (t.type === "icon") line(`- ${ICON_NAME[t.kind]} icon`, 11, 0, ink, 10, 6);
          else line("- Post-it: " + (t.text.trim().replace(/\n/g, " / ") || "(blank)") + tag(t), 11, 0, ink, 10, 6);
        }
        y += 8;
      }
      const noteTxt = nid => { const n = b.items.find(t => t.id === nid); return n ? "\"" + (n.text.trim().replace(/\n/g, " / ") || "blank post-it") + "\"" : "?"; };
      if ((b.links || []).length) {
        line("Connections", 14, 1, teal, 0, 4);
        for (const l of b.links) line(`- ${noteTxt(l.from)}  ->  ${noteTxt(l.to)}`, 11, 0, ink, 10, 4);
      }
    }
    const blob = doc.output("blob");
    const name = "DTNET_results" + (online ? "_" + net.table : "") + (B().project ? "_" + B().project.replace(/[^\w-]+/g, "_") : "") + ".pdf";
    if (downloads) {
      try { const r = await downloads.save({ filename: name, data: blob }); if (r && r.status === "saved") toast("PDF saved: " + name); }
      catch (err) { toast(err && err.code === "declined" ? "PDF not saved" : "This view can't save files. Open the game in a browser to export."); }
    } else {
      const a = el("a"); a.href = URL.createObjectURL(blob); a.download = name; document.body.append(a); a.click(); a.remove();
      setTimeout(() => URL.revokeObjectURL(a.href), 4000); toast("PDF saved: " + name);
    }
  } catch (err) { console.error(err); toast("Could not create the PDF"); }
  $("#busy").style.display = "none";
}
$("#bpdf").onclick = exportPdf;
window.__dtnet = { get S() { return S; }, renderAll, get online() { return online; }, get peers() { return net.peers; }, exportPdf };   // used by automated checks

// ---------------------------------------------------------------- start
loadSolo();
const pref = store.get(PREF_KEY) || {};
$("#jname").value = pref.name || "";
$("#jtable").value = decodeURIComponent(location.hash.slice(1)) || pref.table || "";
renderMenu();
Promise.all([document.fonts.ready, getImg("ui/cover.webp").catch(() => {})]).then(() => { const l = $("#loading"); if (l) l.remove(); renderMenu(); });
setTimeout(() => { const l = $("#loading"); if (l) l.remove(); }, 4000);
net.probe().then(ok => {
  net.available = ok;
  if (ok) { S = DTOps.newTable(); bid = S.boards[0].id; }      // tables live on the server
  renderMenu();
  if (ok) (($("#jname").value ? $("#jtable") : $("#jname"))).focus();
});
}
