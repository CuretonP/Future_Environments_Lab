// =====================================================================
//  Screens: About menu, board screen (top bar, deck panel) and overlays
// =====================================================================

function screen_bg() {
    draw_rectangle_colour(0, 0, GUI_W, GUI_H, C_BG, C_BG, C_BG, C_BG, false);
}

function draw_logo(_x, _y, _size, _col) {
    txt(_x, _y, "DTNet", _size, false, _col, fa_left, fa_middle);
    txt(_x + txt_w("DTNet", _size, false) + 2, _y - _size * 0.42, "+", _size * 0.55, true, C_GREEN, fa_left, fa_middle);
}

// ---------------------------------------------------------------- MENU (About section)

function menu_draw() {
    screen_bg();
    rrect(40, 36, GUI_W - 40, GUI_H - 36, 18, c_white);
    rrect(40, 36, GUI_W - 40, GUI_H - 36, 18, C_LINE, true);
    draw_logo(92, 92, 34, C_INK);

    // Left: cover card, title and actions
    var _cx = 100, _cy = 150;
    if (sprite_exists(global.spr_cover)) draw_sprite_stretched(global.spr_cover, 0, _cx, _cy, 359 * 1.75, 257 * 1.75);
    var _by = 650;
    if (ui_button(_cx, _by, 300, 60, "Start new session", 0)) {
        if (session_has_content()) overlay = { kind: "confirm", action: "new_session", text: "Start a new session? Your current boards will be cleared." };
        else { session = session_new(); board_index = 0; enter_board(); }
    }
    if (ui_button(_cx + 316, _by, 280, 60, "Continue session", 1, session_has_content())) enter_board();
    if (ui_button(_cx, _by + 76, 180, 48, "Quit", 4)) {
        if (dirty) session_save();
        game_end();
    }

    // Right: About / Instructions cards (the Figma "About" section)
    var _pages = global.about_pages;
    var _tx = 900, _ty = 120;
    for (var i = 0; i < array_length(_pages); i++) {
        var _w = txt_w(_pages[i].tab, 18, true) + 36;
        if (ui_button(_tx, _ty, _w, 42, _pages[i].tab, (i == menu_page) ? 0 : 1)) menu_page = i;
        _tx += _w + 8;
    }

    var _p = _pages[menu_page];
    var _x1 = 900, _y1 = 190, _y2 = 990;
    var _card = (_p.img >= 0) ? global.spr_pages[_p.img] : -1;

    if (sprite_exists(_card)) {
        // The actual card from the Figma "DTNET+ About" section
        var _ch = _y2 - _y1;
        var _cw = _ch * sprite_get_width(_card) / sprite_get_height(_card);
        draw_sprite_stretched(_card, 0, _x1, _y1, _cw, _ch);
    } else {
        // Pages without a card image (How to play) are drawn as a card in the same style
        menu_text_card(_p, _x1, _y1, _y2 - _y1);
    }
    if (_p.link != "") {
        if (ui_button(1500, 720, 308, 50, "Visit dtnetplus.ac.uk", 2)) url_open(_p.link);
    }

    // Illustration card + paging
    var _art = global.spr_instr[_p.art];
    if (sprite_exists(_art)) draw_sprite_stretched(_art, 0, 1500, 250, 257 * 1.2, 359 * 1.2);
    if (ui_button(1500, 990 - 52, 140, 52, "‹ Previous", 1, menu_page > 0)) menu_page--;
    if (ui_button(1648, 990 - 52, 160, 52, "Next ›", 0, menu_page < array_length(_pages) - 1)) menu_page++;
}

/// Draws a menu page as a card matching the Figma About/Instructions cards:
/// 257 x 359 card, teal fill, 2 px green inner border, Gilroy/Figtree title at 20 px,
/// Source Sans 3 body at 11 px - all scaled to the menu card height. Body text shrinks to fit.
function menu_text_card(_p, _x, _y, _h) {
    var _d = _h / 359;                         // card units -> screen pixels
    var _w = 257 * _d;
    rrect(_x, _y, _x + _w, _y + _h, 10 * _d, C_TEAL);
    var _ix1 = _x + 17 * _d, _iy1 = _y + 20.5 * _d, _ix2 = _x + _w - 17 * _d, _iy2 = _y + _h - 20.5 * _d;
    for (var k = 0; k < 2 * _d; k++) {
        rrect(_ix1 + k, _iy1 + k, _ix2 - k, _iy2 - k, 10 * _d - k, C_GREEN, true);
    }

    var _tx = _x + 27 * _d, _tw = _w - 54 * _d;
    txt(_tx, _y + 32 * _d, _p.title, 20 * _d, 2, c_white);

    // Body at the cards' 11 pt Source Sans with their 1.45 line spacing; shrinks only if it would overflow
    var _lh = 1.45;
    var _top = _y + 63 * _d, _bottom = _iy2 - 12 * _d;
    var _size = 11 * _d;
    var _cats = [];
    if (_p.cats != "") {
        var _seen = {};
        for (var j = 0; j < array_length(global.deck); j++) {
            var _c = global.deck[j];
            if (_c.set != _p.cats || variable_struct_exists(_seen, _c.category)) continue;
            _seen[$ _c.category] = true;
            array_push(_cats, _c);
        }
    }
    var _gap;
    repeat (60) {
        _gap = _size * 0.9;
        var _total = txt_h(_p.body, _size, false, _tw, _lh);
        if (array_length(_cats) > 0) _total += _gap + array_length(_cats) * _size * _lh;
        if (_p.after != "") _total += _gap + txt_h(_p.after, _size, false, _tw, _lh);
        if (_total <= _bottom - _top || _size <= 9) break;
        _size -= 0.5;
    }

    var _py = _top;
    txt(_tx, _py, _p.body, _size, false, c_white, fa_left, fa_top, _tw, 1, _lh);
    _py += txt_h(_p.body, _size, false, _tw, _lh);
    if (array_length(_cats) > 0) {
        _py += _gap;
        for (var j = 0; j < array_length(_cats); j++) {
            txt(_tx + _size * 0.6, _py, "•  " + _cats[j].category, _size, false, c_white);
            rrect(_ix2 - 14 * _d - _size, _py + _size * 0.15, _ix2 - 14 * _d, _py + _size * 1.05, 3, _cats[j].colour);
            _py += _size * _lh;
        }
    }
    if (_p.after != "") {
        _py += _gap;
        txt(_tx, _py, _p.after, _size, false, c_white, fa_left, fa_top, _tw, 1, _lh);
    }
}

function session_has_content() {
    for (var i = 0; i < array_length(session.boards); i++) {
        var _b = session.boards[i];
        if (array_length(_b.items) > 0 || _b.project != "" || _b.iteration != "") return true;
    }
    return array_length(session.boards) > 1;
}

function enter_board() {
    state = "board";
    selected = undefined;
    editing = undefined;
    view_fit();
}

function leave_board() {
    if (editing != undefined) edit_end();
    selected = undefined;
    session_save();
    state = "menu";
}

// ---------------------------------------------------------------- BOARD SCREEN

function board_screen_draw() {
    screen_bg();
    board_draw(current_board(), view_ox, view_oy, view_s, true);

    // help lines: two lines, sized to the measured text and shrunk if the board area is narrower
    var _hints = [
        "Drag cards onto the board  ·  Double-click a card to see front & reverse  ·  F flips a card",
        "Double-click a post-it to write  ·  Right-click for options  ·  Scroll to zoom  ·  Drag empty space to pan"
    ];
    var _maxw = GUI_W - PANEL_W - 40 - 40;
    var _hs = 16, _hw = 0;
    repeat (20) {
        _hw = 0;
        for (var i = 0; i < array_length(_hints); i++) _hw = max(_hw, txt_w(_hints[i], _hs, false));
        if (_hw <= _maxw || _hs <= 11) break;
        _hs -= 0.5;
    }
    var _lhp = _hs * 1.45;
    var _ph = array_length(_hints) * _lhp + 14;
    rrect(20, GUI_H - 12 - _ph, 20 + _hw + 40, GUI_H - 12, 14, c_white, false, 0.94);
    for (var i = 0; i < array_length(_hints); i++) {
        txt(40, GUI_H - 12 - _ph + 7 + i * _lhp, _hints[i], _hs, false, C_MUTED, fa_left, fa_top);
    }

    panel_draw();
    topbar_draw();

    // ghost of a card being dragged from the deck
    if (drag_new != undefined && point_distance(global.mx, global.my, drag_new_sx, drag_new_sy) > 8) {
        var _c = global.card_map[$ drag_new];
        var _w = CARD_W * CARD_SCALE * view_s, _h = CARD_H * CARD_SCALE * view_s;
        if (_c != undefined && sprite_exists(_c.spr_front)) {
            draw_sprite_stretched_ext(_c.spr_front, 0, global.mx - _w / 2, global.my - _h / 2, _w, _h, c_white, 0.85);
        }
    }
}

function topbar_draw() {
    draw_rectangle_colour(0, 0, GUI_W, TOPBAR_H, c_white, c_white, c_white, c_white, false);
    draw_line_colour(0, TOPBAR_H, GUI_W, TOPBAR_H, C_LINE, C_LINE);
    draw_logo(24, TOPBAR_H / 2, 28, C_INK);

    var _x = 128;
    if (ui_button(_x, 12, 92, 40, "Menu", 1)) leave_board();
    _x += 108;

    // board tabs
    var _n = array_length(session.boards);
    for (var i = 0; i < _n; i++) {
        var _name = session.boards[i].name;
        var _w = max(100, txt_w(_name, 18, true) + 32);
        if (ui_button(_x, 12, _w, 40, _name, (i == board_index) ? 0 : 1)) {
            if (editing != undefined) edit_end();
            board_index = i;
            selected = undefined;
        }
        _x += _w + 6;
    }
    if (_n < MAX_BOARDS && ui_button(_x, 12, 44, 40, "+", 2)) {
        if (editing != undefined) edit_end();
        array_push(session.boards, board_new("Board " + string(_n + 1)));
        board_index = _n;
        selected = undefined;
        mark_dirty();
    }
    _x += 52;
    if (ui_button(_x, 12, 80, 40, "Clear", 3)) {
        overlay = { kind: "confirm", action: "clear_board", text: "Remove every card and post-it from " + current_board().name + "?" };
    }
    _x += 88;
    if (_n > 1 && ui_button(_x, 12, 120, 40, "Delete board", 3)) {
        overlay = { kind: "confirm", action: "delete_board", text: "Delete " + current_board().name + " and everything on it?" };
    }

    // post-it palette
    var _px = 980;
    txt(_px, TOPBAR_H / 2, "Add post-it", 18, true, C_INK, fa_left, fa_middle);
    _px += 112;
    for (var k = 0; k < array_length(global.note_colours); k++) {
        var _cx = _px + 18 + k * 48, _cy = TOPBAR_H / 2;
        var _hot = global.ui_active && point_distance(global.mx, global.my, _cx, _cy) < 17;
        var _r = _hot ? 17 : 15;
        draw_set_colour(global.note_colours[k]);
        draw_rectangle(_cx - _r, _cy - _r, _cx + _r, _cy + _r, false);
        draw_set_colour(merge_colour(global.note_colours[k], c_black, 0.25));
        draw_rectangle(_cx - _r, _cy - _r, _cx + _r, _cy + _r, true);
        if (ui_clicked(_hot)) note_add(k);
    }

    // zoom + export
    var _rx = GUI_W - 520;
    if (ui_button(_rx, 12, 40, 40, "−", 1)) view_zoom_at((GUI_W - PANEL_W) / 2, GUI_H / 2, view_s / 1.2);
    if (ui_button(_rx + 46, 12, 56, 40, "Fit", 1)) view_fit();
    if (ui_button(_rx + 108, 12, 40, 40, "+", 1)) view_zoom_at((GUI_W - PANEL_W) / 2, GUI_H / 2, view_s * 1.2);
    if (ui_button(GUI_W - 316, 12, 296, 40, "Export results as PDF", 0)) export_request = true;
}

function panel_draw() {
    var _x0 = GUI_W - PANEL_W, _y0 = TOPBAR_H;
    draw_rectangle_colour(_x0, _y0, GUI_W, GUI_H, c_white, c_white, c_white, c_white, false);
    draw_line_colour(_x0, _y0, _x0, GUI_H, C_LINE, C_LINE);

    txt(_x0 + 24, _y0 + 18, "Card deck", 26, 2, C_INK);
    var _tw = (PANEL_W - 48 - 10) / 2;
    if (ui_button(_x0 + 24, _y0 + 62, _tw, 40, "Benefits (" + string(global.n_benefit) + ")", (panel_tab == "benefit") ? 0 : 1)) { panel_tab = "benefit"; panel_scroll = 0; }
    if (ui_button(_x0 + 34 + _tw, _y0 + 62, _tw, 40, "Harms (" + string(global.n_harm) + ")", (panel_tab == "harm") ? 0 : 1)) { panel_tab = "harm"; panel_scroll = 0; }
    if (ui_button(_x0 + 24, _y0 + 112, PANEL_W - 48, 40, "Draw a random " + panel_tab + " card", 2)) draw_random_card(panel_tab);

    // scrolling list of cards, rendered on its own surface so it clips cleanly
    var _ly = _y0 + 166, _lh = GUI_H - _ly;
    var _keys = [];
    for (var i = 0; i < array_length(global.deck); i++) if (global.deck[i].set == panel_tab) array_push(_keys, global.deck[i].key);

    var _tw2 = 175, _th = _tw2 * CARD_H / CARD_W, _row = _th + 62, _gap = 22;
    var _content = ceil(array_length(_keys) / 2) * _row + 20;
    var _max_scroll = max(0, _content - _lh);
    var _over_list = global.ui_active && point_in_rectangle(global.mx, global.my, _x0, _ly, GUI_W, GUI_H);
    if (_over_list) panel_scroll -= (mouse_wheel_up() - mouse_wheel_down()) * 90;
    panel_scroll = clamp(panel_scroll, 0, _max_scroll);

    if (!surface_exists(panel_surf)) panel_surf = surface_create(PANEL_W, _lh);
    surface_set_target(panel_surf);
    draw_clear_alpha(c_white, 1);
    var _b = current_board();
    for (var i = 0; i < array_length(_keys); i++) {
        var _c = global.card_map[$ _keys[i]];
        var _cx = 24 + (i mod 2) * (_tw2 + _gap);
        var _cy = 10 + (i div 2) * _row - panel_scroll;
        if (_cy > _lh || _cy + _row < 0) continue;

        var _used = board_has_card(_b, _c.key);
        var _hot = _over_list && drag_new == undefined && point_in_rectangle(global.mx, global.my, _x0 + _cx, _ly + _cy, _x0 + _cx + _tw2, _ly + _cy + _th);
        rrect(_cx + 2, _cy + 4, _cx + _tw2 + 2, _cy + _th + 4, 10, c_black, false, _hot ? 0.25 : 0.12);
        if (sprite_exists(_c.spr_front)) draw_sprite_stretched_ext(_c.spr_front, 0, _cx, _cy, _tw2, _th, c_white, _used ? 0.5 : 1);
        if (_hot) {
            draw_set_colour(C_TEAL);
            draw_rectangle(_cx - 2, _cy - 2, _cx + _tw2 + 2, _cy + _th + 2, true);
            draw_rectangle(_cx - 3, _cy - 3, _cx + _tw2 + 3, _cy + _th + 3, true);
        }
        if (_used) {
            rrect(_cx + 8, _cy + _th - 34, _cx + 100, _cy + _th - 8, 12, C_TEAL);
            txt(_cx + 54, _cy + _th - 21, "On board", 14, true, c_white, fa_center, fa_middle);
        }
        rrect(_cx, _cy + _th + 10, _cx + 12, _cy + _th + 22, 3, _c.colour);
        txt(_cx + 18, _cy + _th + 6, str_clip(_c.title, 52), 15, true, C_INK, fa_left, fa_top, _tw2 - 18);

        if (ui_clicked(_hot)) {
            sfx("card_pick", 0.6);
            drag_new = _c.key;
            drag_new_sx = global.mx;
            drag_new_sy = global.my;
        }
    }
    surface_reset_target();
    draw_surface(panel_surf, _x0, _ly);

    // scrollbar
    if (_max_scroll > 0) {
        var _bar_h = max(40, _lh * _lh / _content);
        var _bar_y = _ly + (_lh - _bar_h) * (panel_scroll / _max_scroll);
        rrect(GUI_W - 10, _bar_y + 4, GUI_W - 4, _bar_y + _bar_h - 4, 3, C_LINE);
    }
}

// ---------------------------------------------------------------- OVERLAYS

function overlay_draw() {
    if (overlay == undefined) return;
    global.ui_active = true;
    var _o = overlay;

    // The click that opened an overlay must not also act inside it
    if (overlay_last != _o) {
        overlay_last = _o;
        global.click_used = true;
    }

    if (keyboard_check_pressed(vk_escape)) { overlay = undefined; return; }

    switch (_o.kind) {
        case "ctx":     overlay_ctx(_o); break;
        case "card":    overlay_card(_o); break;
        case "confirm": overlay_confirm(_o); break;
    }
}

function overlay_backdrop() {
    draw_set_alpha(0.55);
    draw_rectangle_colour(0, 0, GUI_W, GUI_H, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
}

function overlay_ctx(_o) {
    var _w = 210, _rh = 42, _n = array_length(_o.options);
    var _x = min(_o.x, GUI_W - _w - 10), _y = min(_o.y, GUI_H - _n * _rh - 20);
    rrect(_x + 3, _y + 5, _x + _w + 3, _y + _n * _rh + 17, 12, c_black, false, 0.2);
    rrect(_x, _y, _x + _w, _y + _n * _rh + 12, 12, c_white);
    rrect(_x, _y, _x + _w, _y + _n * _rh + 12, 12, C_LINE, true);
    for (var i = 0; i < _n; i++) {
        var _ry = _y + 6 + i * _rh;
        var _hot = ui_hot(_x + 6, _ry, _w - 12, _rh);
        if (_hot) rrect(_x + 6, _ry, _x + _w - 6, _ry + _rh, 8, C_GREEN_SOFT);
        txt(_x + 20, _ry + _rh / 2, _o.options[i], 19, false, (_o.options[i] == "Delete") ? C_DANGER : C_INK, fa_left, fa_middle);
        if (ui_clicked(_hot)) { ctx_action(_o, _o.options[i]); return; }
    }
    if (!global.click_used && (mouse_check_button_pressed(mb_left) || mouse_check_button_pressed(mb_right))) {
        if (!point_in_rectangle(global.mx, global.my, _x, _y, _x + _w, _y + _n * _rh + 12)) {
            overlay = undefined;
            global.click_used = true;
        }
    }
}

function ctx_action(_o, _opt) {
    var _it = _o.item;
    overlay = undefined;
    switch (_opt) {
        case "Inspect card":  overlay = { kind: "card", key: _it.key, item: _it, from_panel: false, flipped: _it.flipped, drawn: false }; break;
        case "Flip card":     _it.flipped = !_it.flipped; sfx("card_flip"); mark_dirty(); break;
        case "Delete":        item_delete(_it); break;
        case "Edit text":     edit_begin(_it, "text", 400, true); break;
        case "Change colour": _it.col = (_it.col + 1) mod array_length(global.note_colours); mark_dirty(); break;
    }
}

function overlay_card(_o) {
    overlay_backdrop();
    var _c = global.card_map[$ _o.key];
    if (_c == undefined) { overlay = undefined; return; }
    var _w = 1400, _h = 760;
    var _x = (GUI_W - _w) / 2, _y = (GUI_H - _h) / 2;
    rrect(_x, _y, _x + _w, _y + _h, 20, c_white);

    // Front and reverse side by side
    var _sc = 1.45, _cw = CARD_W * _sc, _ch = CARD_H * _sc;
    var _ix = _x + 40, _iy = _y + 64;
    // Which side is (or will be) face up: the board card's side, or the choice made before placing
    var _up = (_o.item != undefined) ? (_o.item.flipped ? "reverse" : "front") : (_o.flipped ? "reverse" : "front");
    var _tag = (_o.item != undefined) ? "  (face up on board)" : "  (face up when placed)";
    txt(_ix, _y + 30, "Front" + ((_up == "front") ? _tag : ""), 18, true, C_MUTED);
    txt(_ix + _cw + 24, _y + 30, "Reverse" + ((_up == "reverse") ? _tag : ""), 18, true, C_MUTED);
    if (sprite_exists(_c.spr_front))   draw_sprite_stretched(_c.spr_front, 0, _ix, _iy, _cw, _ch);
    if (sprite_exists(_c.spr_reverse)) draw_sprite_stretched(_c.spr_reverse, 0, _ix + _cw + 24, _iy, _cw, _ch);

    // Reverse text, readable
    var _tx = _ix + _cw * 2 + 24 + 48, _tw = _x + _w - 48 - _tx, _ty = _y + 56;
    if (_o.drawn) { txt(_tx, _ty, "You drew…", 20, true, C_MUTED); _ty += 34; }
    txt(_tx, _ty, (_c.set == "benefit") ? "SOCIETAL BENEFIT" : "SOCIETAL HARM", 16, true, C_TEAL);
    _ty += 30;
    var _cat = txt_fit(_c.category, 17, true, _tw - 28);
    rrect(_tx, _ty, _tx + txt_w(_cat, 17, true) + 28, _ty + 34, 17, _c.colour);
    txt(_tx + 14, _ty + 17, _cat, 17, true, C_INK, fa_left, fa_middle);
    _ty += 54;
    txt(_tx, _ty, _c.title, 30, 2, C_INK, fa_left, fa_top, _tw);
    _ty += txt_h(_c.title, 30, 2, _tw) + 18;
    txt(_tx, _ty, _c.text, 22, false, C_INK, fa_left, fa_top, _tw);

    // actions
    var _by = _y + _h - 80;
    var _bx = _ix;
    if (_o.item != undefined) {
        if (ui_button(_bx, _by, 180, 50, _o.item.flipped ? "Front up" : "Reverse up", 1)) {
            _o.item.flipped = !_o.item.flipped;
            sfx("card_flip");
            mark_dirty();
        }
        _bx += 192;
    }
    if (_o.from_panel) {
        // choose the side before placing
        if (ui_button(_bx, _by, 180, 50, _o.flipped ? "Front up" : "Reverse up", 1)) {
            _o.flipped = !_o.flipped;
            sfx("card_flip");
        }
        _bx += 192;
        if (ui_button(_bx, _by, 260, 50, "Place in Area", 0)) {
            var _placed = card_place_in_slot(_o.key, "play");
            _placed.flipped = _o.flipped;
            overlay = undefined;
            return;
        }
    }
    if (ui_button(_x + _w - 48 - 130, _by, 130, 50, "Close", (_o.from_panel ? 1 : 0))) { overlay = undefined; return; }

    if (mouse_check_button_pressed(mb_left) && !global.click_used && !point_in_rectangle(global.mx, global.my, _x, _y, _x + _w, _y + _h)) {
        overlay = undefined;
        global.click_used = true;
    }
}

function overlay_confirm(_o) {
    overlay_backdrop();
    var _w = 640, _h = 250;
    var _x = (GUI_W - _w) / 2, _y = (GUI_H - _h) / 2;
    rrect(_x, _y, _x + _w, _y + _h, 18, c_white);
    txt(_x + 40, _y + 40, "Are you sure?", 30, 2, C_INK);
    txt(_x + 40, _y + 92, _o.text, 21, false, C_MUTED, fa_left, fa_top, _w - 80);
    if (ui_button(_x + _w - 40 - 150, _y + _h - 80, 150, 50, "Yes", 3)) { confirm_action(_o.action); overlay = undefined; return; }
    if (ui_button(_x + _w - 40 - 150 - 12 - 150, _y + _h - 80, 150, 50, "Cancel", 1)) { overlay = undefined; return; }
}

function confirm_action(_a) {
    switch (_a) {
        case "new_session":
            session = session_new();
            board_index = 0;
            mark_dirty();
            enter_board();
            break;
        case "clear_board":
            if (editing != undefined) edit_end();
            current_board().items = [];
            selected = undefined;
            mark_dirty();
            break;
        case "delete_board":
            if (editing != undefined) edit_end();
            array_delete(session.boards, board_index, 1);
            board_index = clamp(board_index - 1, 0, array_length(session.boards) - 1);
            selected = undefined;
            mark_dirty();
            break;
    }
}

function toast_draw() {
    if (toast_text == "") return;
    var _age = current_time - toast_time;
    if (_age > 4500) { toast_text = ""; return; }
    var _a = (_age > 3800) ? (4500 - _age) / 700 : 1;
    var _w = txt_w(toast_text, 19, false) + 48;
    var _x = (GUI_W - PANEL_W - _w) / 2;
    rrect(_x, GUI_H - 110, _x + _w, GUI_H - 62, 24, C_TEAL, false, _a);
    txt(_x + _w / 2, GUI_H - 86, toast_text, 19, false, c_white, fa_center, fa_middle, -1, _a);
}
