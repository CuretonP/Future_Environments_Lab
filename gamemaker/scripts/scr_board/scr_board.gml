// =====================================================================
//  Gameboard: drawing, hit-testing, camera and mouse interaction
// =====================================================================

// Printed fields on the Figma gameboard (board units)
#macro FIELD_PROJECT_X1 413
#macro FIELD_PROJECT_Y1 1044
#macro FIELD_PROJECT_X2 639
#macro FIELD_PROJECT_Y2 1080
#macro FIELD_ITER_X1 413
#macro FIELD_ITER_Y1 1090
#macro FIELD_ITER_X2 513
#macro FIELD_ITER_Y2 1126

function view_fit() {
    var _aw = GUI_W - PANEL_W - 40;
    var _ah = GUI_H - TOPBAR_H - 100;   // leaves room for the two-line help text
    view_s = min(_aw / BOARD_W, _ah / BOARD_H);
    view_ox = 20 + (_aw - BOARD_W * view_s) / 2;
    view_oy = TOPBAR_H + 16 + (_ah - BOARD_H * view_s) / 2;
}

function view_zoom_at(_mx, _my, _ns) {
    _ns = clamp(_ns, 0.35, 3);
    var _bx = (_mx - view_ox) / view_s;
    var _by = (_my - view_oy) / view_s;
    view_s = _ns;
    view_ox = _mx - _bx * view_s;
    view_oy = _my - _by * view_s;
}

function board_hit_item(_b, _bx, _by) {
    for (var i = array_length(_b.items) - 1; i >= 0; i--) {
        var _it = _b.items[i];
        var _sz = item_size(_it);
        if (point_in_rectangle(_bx, _by, _it.x, _it.y, _it.x + _sz[0], _it.y + _sz[1])) return _it;
    }
    return undefined;
}

/// Clicks on the printed parts of the board (project, iteration, review decision, conflict)
function board_field_click(_b, _bx, _by) {
    if (point_in_rectangle(_bx, _by, FIELD_PROJECT_X1, FIELD_PROJECT_Y1, FIELD_PROJECT_X2, FIELD_PROJECT_Y2)) {
        edit_begin(_b, "project", 60, false); return true;
    }
    if (point_in_rectangle(_bx, _by, FIELD_ITER_X1, FIELD_ITER_Y1, 639, FIELD_ITER_Y2)) {
        edit_begin(_b, "iteration", 14, false); return true;
    }
    var _d = "";
    if (point_in_triangle(_bx, _by, 1125, 928, 1201, 1003, 1125, 1003)) _d = "Yes";
    else if (point_in_triangle(_bx, _by, 1125, 1003, 1201, 1003, 1125, 1079)) _d = "No";
    else if (point_in_triangle(_bx, _by, 1049, 1003, 1125, 928, 1125, 1079)) _d = "Maybe";
    if (_d != "") {
        _b.decision = (_b.decision == _d) ? "" : _d;
        mark_dirty(); return true;
    }
    if (point_in_rectangle(_bx, _by, 1118, 1078, 1290, 1105)) { _b.conflict = !_b.conflict; mark_dirty(); return true; }
    if (point_in_rectangle(_bx, _by, 1118, 1110, 1290, 1140)) { _b.resolution = !_b.resolution; mark_dirty(); return true; }
    return false;
}

/// Draw a whole board. Used on screen (interactive) and for the PDF (not interactive).
function board_draw(_b, _ox, _oy, _s, _interactive) {
    // Board artwork
    if (sprite_exists(global.spr_board)) {
        // artwork may be higher resolution than the board units (A2 export = 2380 px wide)
        var _ks = _s * BOARD_W / sprite_get_width(global.spr_board);
        draw_sprite_ext(global.spr_board, 0, _ox, _oy, _ks, _ks, 0, c_white, 1);
    } else {
        draw_rectangle_colour(_ox, _oy, _ox + BOARD_W * _s, _oy + BOARD_H * _s, c_white, c_white, c_white, c_white, false);
    }

    var _caret = ((current_time div 500) mod 2 == 0) ? "|" : "";
    var _bmx = (global.mx - _ox) / _s, _bmy = (global.my - _oy) / _s;

    // Project field
    var _ed = _interactive && is_editing(_b, "project");
    var _pt = _b.project;
    if (_ed) rrect(_ox + 411 * _s, _oy + 1042 * _s, _ox + 641 * _s, _oy + 1082 * _s, 8 * _s, C_TEAL, true);
    if (_pt != "" || _ed) txt(_ox + 482 * _s, _oy + 1062 * _s, txt_fit(_pt, 19, true, 150) + (_ed ? _caret : ""), 19 * _s, true, C_INK, fa_left, fa_middle);
    else if (_interactive && point_in_rectangle(_bmx, _bmy, FIELD_PROJECT_X1, FIELD_PROJECT_Y1, FIELD_PROJECT_X2, FIELD_PROJECT_Y2))
        txt(_ox + 482 * _s, _oy + 1062 * _s, "click to type", 16 * _s, false, C_MUTED, fa_left, fa_middle);

    // Iteration field (blank box next to "Iteration:")
    _ed = _interactive && is_editing(_b, "iteration");
    var _itx = _b.iteration;
    if (_ed) rrect(_ox + 411 * _s, _oy + 1088 * _s, _ox + 641 * _s, _oy + 1128 * _s, 8 * _s, C_TEAL, true);
    if (_itx != "" || _ed) txt(_ox + 463 * _s, _oy + 1108 * _s, txt_fit(_itx, 19, true, 90) + (_ed ? _caret : ""), 19 * _s, true, C_INK, fa_center, fa_middle);
    else if (_interactive && point_in_rectangle(_bmx, _bmy, FIELD_ITER_X1, FIELD_ITER_Y1, 639, FIELD_ITER_Y2))
        txt(_ox + 463 * _s, _oy + 1108 * _s, "type", 16 * _s, false, C_MUTED, fa_center, fa_middle);

    // Review decision diamond
    if (_b.decision != "") {
        draw_set_alpha(0.92);
        // Review decision colours: Maybe = orange, Yes = red, No = green
        var _c = C_GREEN;
        if (_b.decision == "Maybe") _c = make_colour_rgb(255, 165, 50);
        else if (_b.decision == "Yes") _c = make_colour_rgb(228, 64, 64);
        switch (_b.decision) {
            case "Yes":   draw_triangle_colour(_ox + 1125 * _s, _oy + 928 * _s, _ox + 1201 * _s, _oy + 1003 * _s, _ox + 1125 * _s, _oy + 1003 * _s, _c, _c, _c, false); break;
            case "No":    draw_triangle_colour(_ox + 1125 * _s, _oy + 1003 * _s, _ox + 1201 * _s, _oy + 1003 * _s, _ox + 1125 * _s, _oy + 1079 * _s, _c, _c, _c, false); break;
            case "Maybe": draw_triangle_colour(_ox + 1049 * _s, _oy + 1003 * _s, _ox + 1125 * _s, _oy + 928 * _s, _ox + 1125 * _s, _oy + 1079 * _s, _c, _c, _c, false); break;
        }
        draw_set_alpha(1);
        // label sits exactly over the word printed on the board
        var _lx = (_b.decision == "Maybe") ? 1100 : 1158;
        var _ly = (_b.decision == "Yes") ? 983 : ((_b.decision == "No") ? 1015 : 1000);
        txt(_ox + _lx * _s, _oy + _ly * _s, _b.decision, 17 * _s, true, (_b.decision == "Yes") ? c_white : C_TEAL_DARK, fa_center, fa_middle);
    }
    if (_b.conflict)   rrect(_ox + 1184 * _s, _oy + 1079 * _s, _ox + 1264 * _s, _oy + 1103 * _s, 8 * _s, C_GREEN, false, 0.55);
    if (_b.resolution) rrect(_ox + 1184 * _s, _oy + 1113 * _s, _ox + 1287 * _s, _oy + 1137 * _s, 8 * _s, C_GREEN, false, 0.55);

    // Cards and post-its
    for (var i = 0; i < array_length(_b.items); i++) {
        board_draw_item(_b.items[i], _ox, _oy, _s, _interactive);
    }
}

function board_draw_item(_it, _ox, _oy, _s, _interactive) {
    var _sz = item_size(_it);
    var _x1 = _ox + _it.x * _s, _y1 = _oy + _it.y * _s;
    var _w = _sz[0] * _s, _h = _sz[1] * _s;
    var _sel = _interactive && (_it == selected);

    // shadow
    rrect(_x1 + 3 * _s, _y1 + 6 * _s, _x1 + _w + 3 * _s, _y1 + _h + 6 * _s, 10 * _s, c_black, false, _sel ? 0.28 : 0.16);

    if (_it.type == "card") {
        var _c = global.card_map[$ _it.key];
        if (_c == undefined) return;
        var _spr = _it.flipped ? _c.spr_reverse : _c.spr_front;   // flipped = reverse side up
        if (sprite_exists(_spr)) {
            draw_sprite_stretched(_spr, 0, _x1, _y1, _w, _h);
        } else {
            rrect(_x1, _y1, _x1 + _w, _y1 + _h, 10 * _s, _c.colour);
            txt(_x1 + 10 * _s, _y1 + 10 * _s, _c.title, 16 * _s, true, C_INK, fa_left, fa_top, _w - 20 * _s);
        }
    } else {
        var _col = global.note_colours[_it.col mod array_length(global.note_colours)];
        draw_rectangle_colour(_x1, _y1, _x1 + _w, _y1 + _h, _col, _col, _col, _col, false);
        var _top = merge_colour(_col, c_black, 0.08);
        draw_rectangle_colour(_x1, _y1, _x1 + _w, _y1 + 12 * _s, _top, _top, _top, _top, false);

        var _editing = _interactive && is_editing(_it, "text");
        var _t = _it.text;
        if (_editing && (current_time div 500) mod 2 == 0) _t += "|";
        if (_t == "" && _interactive) {
            txt(_x1 + _w / 2, _y1 + _h / 2, "Double-click\nto write", 17 * _s, false, merge_colour(_col, c_black, 0.45), fa_center, fa_middle, _w - 20 * _s);
        } else {
            var _size = 22;
            var _iw = NOTE_SIZE - 20, _ih = NOTE_SIZE - 30;
            while (_size > 9 && txt_h(_t, _size, false, _iw) > _ih) _size -= 1;
            txt(_x1 + 10 * _s, _y1 + 18 * _s, _t, _size * _s, false, C_INK, fa_left, fa_top, _iw * _s);
        }
        if (_editing) {
            draw_set_colour(C_TEAL);
            draw_rectangle(_x1 - 2, _y1 - 2, _x1 + _w + 2, _y1 + _h + 2, true);
        }
    }

    if (_sel) {
        draw_set_colour(C_TEAL);
        for (var k = 1; k <= 3; k++) draw_rectangle(_x1 - k - 1, _y1 - k - 1, _x1 + _w + k, _y1 + _h + k, true);
    }
}

// ---------------------------------------------------------------- input

function board_step() {
    var _b = current_board();
    var _mx = global.mx, _my = global.my;
    var _in_board = (overlay == undefined) && point_in_rectangle(_mx, _my, 0, TOPBAR_H, GUI_W - PANEL_W, GUI_H);
    var _bx = (_mx - view_ox) / view_s;
    var _by = (_my - view_oy) / view_s;

    if (editing != undefined && overlay == undefined) edit_step();

    // A card being dragged out of the deck panel
    if (drag_new != undefined) {
        if (!mouse_check_button(mb_left)) {
            var _moved = point_distance(_mx, _my, drag_new_sx, drag_new_sy) > 8;
            if (_moved && _in_board) {
                card_place(drag_new, _bx - CARD_W * CARD_SCALE / 2, _by - CARD_H * CARD_SCALE / 2);
            } else if (!_moved) {
                overlay = { kind: "card", key: drag_new, item: undefined, from_panel: true, flipped: false, drawn: false };
            }
            drag_new = undefined;
        }
        return;
    }

    if (overlay != undefined) { drag_item = undefined; panning = false; return; }

    // Keyboard shortcuts on the selected item
    if (editing == undefined && selected != undefined) {
        if (keyboard_check_pressed(vk_delete)) {
            item_delete(selected);
        } else if (keyboard_check_pressed(ord("F")) && selected.type == "card") {
            selected.flipped = !selected.flipped;
            sfx("card_flip");
            mark_dirty();
        }
    }

    if (_in_board) {
        var _wheel = mouse_wheel_up() - mouse_wheel_down();
        if (_wheel != 0) view_zoom_at(_mx, _my, view_s * ((_wheel > 0) ? 1.12 : 1 / 1.12));

        if (mouse_check_button_pressed(mb_left)) {
            var _hit = board_hit_item(_b, _bx, _by);
            if (editing != undefined && (_hit == undefined || editing.target != _hit)) edit_end();

            if (_hit != undefined) {
                item_to_front(_b, _hit);
                selected = _hit;
                var _dbl = (current_time - last_click_time < 380) && (last_click_item == _hit);
                last_click_time = current_time;
                last_click_item = _hit;
                if (_dbl) {
                    if (_hit.type == "card") overlay = { kind: "card", key: _hit.key, item: _hit, from_panel: false, flipped: _hit.flipped, drawn: false };
                    else edit_begin(_hit, "text", 400, true);
                } else if (editing == undefined) {
                    drag_item = _hit;
                    drag_moved = false;
                    drag_dx = _bx - _hit.x;
                    drag_dy = _by - _hit.y;
                    if (_hit.type == "card") sfx("card_pick", 0.7);
                }
            } else {
                selected = undefined;
                last_click_item = undefined;
                if (!board_field_click(_b, _bx, _by)) {
                    panning = true;
                    pan_mx = _mx; pan_my = _my;
                    pan_ox = view_ox; pan_oy = view_oy;
                }
            }
        }

        if (mouse_check_button_pressed(mb_right)) {
            var _hit2 = board_hit_item(_b, _bx, _by);
            if (_hit2 != undefined) {
                if (editing != undefined) edit_end();
                selected = _hit2;
                item_to_front(_b, _hit2);
                var _opts = (_hit2.type == "card") ? ["Inspect card", "Flip card", "Delete"] : ["Edit text", "Change colour", "Delete"];
                overlay = { kind: "ctx", item: _hit2, x: _mx, y: _my, options: _opts };
            }
        }
    }

    if (drag_item != undefined) {
        if (mouse_check_button(mb_left)) {
            var _sz = item_size(drag_item);
            var _nx = clamp(_bx - drag_dx, -_sz[0] / 2, BOARD_W - _sz[0] / 2);
            var _ny = clamp(_by - drag_dy, -_sz[1] / 2, BOARD_H - _sz[1] / 2);
            if (_nx != drag_item.x || _ny != drag_item.y) {
                drag_item.x = _nx;
                drag_item.y = _ny;
                drag_moved = true;
                mark_dirty();
            }
        } else {
            // set down: a soft tap for cards, a paper pat for post-its
            if (drag_moved) sfx(drag_item.type == "card" ? "card_place" : "note_place", drag_item.type == "card" ? 1 : 0.8);
            drag_item = undefined;
        }
    }

    if (panning) {
        if (mouse_check_button(mb_left)) {
            view_ox = pan_ox + _mx - pan_mx;
            view_oy = pan_oy + _my - pan_my;
        } else {
            panning = false;
        }
    }
}
