// =====================================================================
//  Session data: boards, cards and post-its. Saved as JSON (autosave).
// =====================================================================

function board_new(_name) {
    return {
        name: _name,
        items: [],          // cards and post-its, drawn in array order (last = on top)
        project: "",
        iteration: "",
        decision: "",       // "Yes" | "No" | "Maybe" | ""
        conflict: false,
        resolution: false
    };
}

function session_new() {
    return { boards: [ board_new("Board 1") ] };
}

function mark_dirty() {
    dirty = true;
}

function session_save() {
    var _s = json_stringify(session);
    var _b = buffer_create(string_byte_length(_s) + 1, buffer_fixed, 1);
    buffer_write(_b, buffer_string, _s);
    buffer_save(_b, SAVE_FILE);
    buffer_delete(_b);
    dirty = false;
    autosave_timer = 0;
    has_save = true;
}

function session_load() {
    if (!file_exists(SAVE_FILE)) return false;
    var _b = buffer_load(SAVE_FILE);
    if (!buffer_exists(_b)) return false;
    var _s = buffer_read(_b, buffer_string);
    buffer_delete(_b);

    var _data;
    try { _data = json_parse(_s); } catch (_e) { return false; }
    if (!is_struct(_data) || !is_array(_data[$ "boards"]) || array_length(_data.boards) == 0) return false;

    // Repair anything missing so older / edited saves still load
    for (var i = 0; i < array_length(_data.boards); i++) {
        var _src = _data.boards[i];
        var _bd = board_new("Board " + string(i + 1));
        if (is_struct(_src)) {
            var _keys = variable_struct_get_names(_bd);
            for (var k = 0; k < array_length(_keys); k++) {
                if (variable_struct_exists(_src, _keys[k])) _bd[$ _keys[k]] = _src[$ _keys[k]];
            }
        }
        var _clean = [];
        if (is_array(_bd.items)) {
            for (var j = 0; j < array_length(_bd.items); j++) {
                var _it = _bd.items[j];
                if (!is_struct(_it) || !variable_struct_exists(_it, "type")) continue;
                if (_it.type == "card" && variable_struct_exists(global.card_map, _it[$ "key"] ?? "")) {
                    _it.flipped = _it[$ "flipped"] ?? false;
                    array_push(_clean, _it);
                } else if (_it.type == "note") {
                    _it.text = string(_it[$ "text"] ?? "");
                    _it.col = real(_it[$ "col"] ?? 0);
                    array_push(_clean, _it);
                }
            }
        }
        _bd.items = _clean;
        _data.boards[i] = _bd;
    }
    session = _data;
    board_index = 0;
    return true;
}

function current_board() {
    return session.boards[board_index];
}

function board_has_card(_b, _key) {
    for (var i = 0; i < array_length(_b.items); i++) {
        var _it = _b.items[i];
        if (_it.type == "card" && _it.key == _key) return true;
    }
    return false;
}

function item_size(_it) {
    if (_it.type == "card") return [CARD_W * CARD_SCALE, CARD_H * CARD_SCALE];
    return [NOTE_SIZE, NOTE_SIZE];
}

function item_to_front(_b, _it) {
    for (var i = 0; i < array_length(_b.items); i++) {
        if (_b.items[i] == _it) {
            array_delete(_b.items, i, 1);
            array_push(_b.items, _it);
            return;
        }
    }
}

function item_delete(_it) {
    var _items = current_board().items;
    for (var i = array_length(_items) - 1; i >= 0; i--) {
        if (_items[i] == _it) { array_delete(_items, i, 1); break; }
    }
    if (selected == _it) selected = undefined;
    if (editing != undefined && editing.target == _it) edit_end();
    mark_dirty();
}

/// Place a card on the current board (board units = top-left corner)
function card_place(_key, _x, _y, _sound = "card_place") {
    var _it = { type: "card", key: _key, x: _x, y: _y, flipped: false };
    if (_sound != "") sfx(_sound);
    array_push(current_board().items, _it);
    selected = _it;
    mark_dirty();
    return _it;
}

/// Put a card into one of the printed slots, fanning out if several land there
function card_place_in_slot(_key, _slot) {
    var _cx, _cy;
    switch (_slot) {
        case "benefit": _cx = 216;  _cy = 1027; break;   // "DT Societal Benefits" slot
        case "harm":    _cx = 1471; _cy = 1034; break;   // "DT Societal Harms" slot
        default:        _cx = 842;  _cy = 938;  break;   // "Play Card Area"
    }
    var _w = CARD_W * CARD_SCALE, _h = CARD_H * CARD_SCALE;
    var _n = 0, _b = current_board();
    for (var i = 0; i < array_length(_b.items); i++) {
        var _it = _b.items[i];
        var _sz = item_size(_it);
        if (point_distance(_it.x + _sz[0] / 2, _it.y + _sz[1] / 2, _cx, _cy) < 60) _n++;
    }
    return card_place(_key, _cx - _w / 2 + _n * 16, _cy - _h / 2 + _n * 10, "card_deal");
}

/// Is a rectangle (board units) clear of every card and post-it, with a gap around it?
function board_spot_free(_b, _x, _y, _w, _h, _gap) {
    if (_x < 20 || _y < 20 || _x + _w > BOARD_W - 20 || _y + _h > BOARD_H - 20) return false;
    for (var i = 0; i < array_length(_b.items); i++) {
        var _it = _b.items[i];
        var _sz = item_size(_it);
        if (_x < _it.x + _sz[0] + _gap && _x + _w + _gap > _it.x
         && _y < _it.y + _sz[1] + _gap && _y + _h + _gap > _it.y) return false;
    }
    return true;
}

function note_add(_col) {
    var _b = current_board();
    var _gap = 24;                                   // space left between post-its
    var _step = NOTE_SIZE + _gap;
    // start from the middle of what is on screen
    var _cx = ((GUI_W - PANEL_W) / 2 - view_ox) / view_s - NOTE_SIZE / 2;
    var _cy = ((GUI_H + TOPBAR_H) / 2 - view_oy) / view_s - NOTE_SIZE / 2;
    _cx = clamp(_cx, 20, BOARD_W - NOTE_SIZE - 20);
    _cy = clamp(_cy, 20, BOARD_H - NOTE_SIZE - 20);

    // search outward in rings for the nearest free spot
    var _nx = _cx, _ny = _cy, _found = board_spot_free(_b, _cx, _cy, NOTE_SIZE, NOTE_SIZE, _gap);
    for (var r = 1; r <= 8 && !_found; r++) {
        for (var gy = -r; gy <= r && !_found; gy++) {
            for (var gx = -r; gx <= r && !_found; gx++) {
                if (max(abs(gx), abs(gy)) != r) continue;   // ring only
                var _tx = _cx + gx * _step, _ty = _cy + gy * _step;
                if (board_spot_free(_b, _tx, _ty, NOTE_SIZE, NOTE_SIZE, _gap)) { _nx = _tx; _ny = _ty; _found = true; }
            }
        }
    }
    if (!_found) {   // board is full: cascade so notes stay readable
        var _n = array_length(_b.items) mod 10;
        _nx = clamp(_cx + _n * 18, 20, BOARD_W - NOTE_SIZE - 20);
        _ny = clamp(_cy + _n * 18, 20, BOARD_H - NOTE_SIZE - 20);
    }

    var _it = { type: "note", x: _nx, y: _ny, text: "", col: _col };
    array_push(_b.items, _it);
    sfx("note_place");
    selected = _it;
    edit_begin(_it, "text", 400, true);
    mark_dirty();
}

function draw_random_card(_set) {
    var _pool = [], _all = [], _b = current_board();
    for (var i = 0; i < array_length(global.deck); i++) {
        var _c = global.deck[i];
        if (_c.set != _set) continue;
        array_push(_all, _c.key);
        if (!board_has_card(_b, _c.key)) array_push(_pool, _c.key);
    }
    if (array_length(_pool) == 0) _pool = _all;
    if (array_length(_pool) == 0) return;
    var _key = _pool[irandom(array_length(_pool) - 1)];
    var _it = card_place_in_slot(_key, _set);
    overlay = { kind: "card", key: _key, item: _it, from_panel: false, flipped: false, drawn: true };
}

// ---------------------------------------------------------------- text editing

function edit_begin(_target, _field, _max, _multi) {
    if (editing != undefined) edit_end();
    editing = { target: _target, field: _field, maxlen: _max, multi: _multi };
    keyboard_string = string(_target[$ _field]);
}

function edit_end() {
    editing = undefined;
    keyboard_string = "";
}

function edit_step() {
    var _e = editing;
    var _prev = string(_e.target[$ _e.field]);

    if (keyboard_check_pressed(vk_escape)) { edit_end(); return; }
    if (keyboard_check_pressed(vk_enter)) {
        if (_e.multi && !keyboard_check(vk_control)) keyboard_string = _prev + "\n";
        else { edit_end(); return; }
    }
    if (keyboard_check(vk_control) && keyboard_check_pressed(ord("V")) && clipboard_has_text()) {
        keyboard_string = _prev + clipboard_get_text();
    }
    var _s = string_replace_all(keyboard_string, "\r", "");
    if (!_e.multi) _s = string_replace_all(_s, "\n", " ");
    if (string_length(_s) > _e.maxlen) _s = string_copy(_s, 1, _e.maxlen);
    if (_s != keyboard_string) keyboard_string = _s;
    if (_s != _prev) {
        _e.target[$ _e.field] = _s;
        mark_dirty();
    }
}

function is_editing(_target, _field) {
    return editing != undefined && editing.target == _target && editing.field == _field;
}
