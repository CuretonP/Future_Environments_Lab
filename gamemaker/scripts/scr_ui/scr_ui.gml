// =====================================================================
//  Immediate-mode UI helpers (all drawing happens in Draw GUI, 1920x1080)
// =====================================================================

function ui_init() {
    var _dir = working_directory + "fonts/";
    global.fnt_reg  = font_add(_dir + "SourceSans3-Regular.ttf", FONT_BASE, false, false, 32, 255);
    global.fnt_bold = font_add(_dir + "SourceSans3-Bold.ttf", FONT_BASE, false, false, 32, 255);
    if (font_exists(global.fnt_reg))  font_enable_sdf(global.fnt_reg, true);  else global.fnt_reg = -1;
    if (font_exists(global.fnt_bold)) font_enable_sdf(global.fnt_bold, true); else global.fnt_bold = global.fnt_reg;

    // Headings use Gilroy SemiBold (the card design font) if its file has been added to
    // Included Files > fonts. Gilroy is a commercial font, so it is not bundled.
    // Figtree SemiBold (free, bundled) is the stand-in when Gilroy isn't present.
    global.fnt_head = global.fnt_bold;
    var _fig = font_add(_dir + "Figtree-SemiBold.ttf", FONT_BASE, false, false, 32, 255);
    if (font_exists(_fig)) { font_enable_sdf(_fig, true); global.fnt_head = _fig; }
    var _gil = ["Gilroy-SemiBold.ttf", "Gilroy-SemiBold.otf", "Gilroy SemiBold.ttf", "Gilroy-Semibold.ttf", "Gilroy-Semibold.otf"];
    for (var i = 0; i < array_length(_gil); i++) {
        if (file_exists(_dir + _gil[i])) {
            var _f = font_add(_dir + _gil[i], FONT_BASE, false, false, 32, 255);
            if (font_exists(_f)) {
                font_enable_sdf(_f, true);
                if (font_exists(_fig)) font_delete(_fig);
                global.fnt_head = _f;
            }
            break;
        }
    }

    var _ui = working_directory + "ui/";
    global.spr_board  = sprite_add(_ui + "gameboard.png", 1, false, false, 0, 0);
    global.spr_cover  = sprite_add(_ui + "cover.png", 1, false, false, 0, 0);
    global.spr_instr  = [
        sprite_add(_ui + "instructions_1.png", 1, false, false, 0, 0),
        sprite_add(_ui + "instructions_2.png", 1, false, false, 0, 0),
        sprite_add(_ui + "instructions_3.png", 1, false, false, 0, 0)
    ];
    // The About / Instructions cards themselves, shown in the menu
    global.spr_pages = [
        sprite_add(_ui + "about_1.png", 1, false, false, 0, 0),
        sprite_add(_ui + "about_2.png", 1, false, false, 0, 0),
        sprite_add(_ui + "instructions_text_1.png", 1, false, false, 0, 0),
        sprite_add(_ui + "instructions_text_2.png", 1, false, false, 0, 0),
        sprite_add(_ui + "instructions_text_3.png", 1, false, false, 0, 0)
    ];

    global.mx = 0;
    global.my = 0;
    global.ui_active = true;     // false while an overlay sits on top of the base UI
    global.click_used = false;   // a click is consumed by the first widget that takes it
}

/// Font for a style: 0/false = regular, 1/true = bold, 2 = heading (Gilroy if available)
function ui_font(_style) {
    if (_style == 2) return global.fnt_head;
    return _style ? global.fnt_bold : global.fnt_reg;
}

/// Draw text at any pixel size using the SDF fonts
function txt(_x, _y, _s, _size, _bold, _col, _ha = fa_left, _va = fa_top, _w = -1, _alpha = 1, _lh = -1) {
    draw_set_font(ui_font(_bold));
    draw_set_halign(_ha);
    draw_set_valign(_va);
    draw_set_colour(_col);
    draw_set_alpha(_alpha);
    var _sc = _size / FONT_BASE;
    var _sep = (_lh > 0) ? FONT_BASE * _lh : -1;   // _lh = line height as a multiple of the size
    if (_w > 0) draw_text_ext_transformed(_x, _y, _s, _sep, _w / _sc, _sc, _sc, 0);
    else draw_text_transformed(_x, _y, _s, _sc, _sc, 0);
    draw_set_alpha(1);
}

function txt_h(_s, _size, _bold, _w = -1, _lh = -1) {
    draw_set_font(ui_font(_bold));
    var _sc = _size / FONT_BASE;
    if (_w > 0) return string_height_ext(_s, (_lh > 0) ? FONT_BASE * _lh : -1, _w / _sc) * _sc;
    return string_height(_s) * _sc;
}

function txt_w(_s, _size, _bold) {
    draw_set_font(ui_font(_bold));
    return string_width(_s) * (_size / FONT_BASE);
}

/// Shorten a single line of text so it fits a width
function txt_fit(_s, _size, _bold, _maxw) {
    if (txt_w(_s, _size, _bold) <= _maxw) return _s;
    var _t = _s;
    while (string_length(_t) > 1 && txt_w(_t + "…", _size, _bold) > _maxw) {
        _t = string_copy(_t, 1, string_length(_t) - 1);
    }
    return _t + "…";
}

/// Shorten a string to a number of characters
function str_clip(_s, _n) {
    if (string_length(_s) <= _n) return _s;
    return string_trim(string_copy(_s, 1, _n - 1)) + "…";
}

function ui_hot(_x, _y, _w, _h) {
    return global.ui_active && point_in_rectangle(global.mx, global.my, _x, _y, _x + _w, _y + _h);
}

function ui_clicked(_hot) {
    if (_hot && !global.click_used && mouse_check_button_pressed(mb_left)) {
        global.click_used = true;
        return true;
    }
    return false;
}

function rrect(_x1, _y1, _x2, _y2, _r, _col, _outline = false, _alpha = 1) {
    draw_set_alpha(_alpha);
    draw_roundrect_colour_ext(_x1, _y1, _x2, _y2, _r, _r, _col, _col, _outline);
    draw_set_alpha(1);
}

/// Button. Styles: 0 primary, 1 secondary, 2 accent (green), 3 danger, 4 quiet
function ui_button(_x, _y, _w, _h, _label, _style = 0, _enabled = true) {
    var _hot = _enabled && ui_hot(_x, _y, _w, _h);
    var _bg, _fg, _br;
    switch (_style) {
        case 0:  _bg = _hot ? C_TEAL_DARK : C_TEAL; _fg = c_white; _br = _bg; break;
        case 1:  _bg = _hot ? make_colour_rgb(236, 248, 238) : c_white; _fg = C_TEAL; _br = C_LINE; break;
        case 2:  _bg = _hot ? C_GREEN : C_GREEN_SOFT; _fg = C_TEAL_DARK; _br = _bg; break;
        case 3:  _bg = _hot ? make_colour_rgb(255, 232, 232) : c_white; _fg = C_DANGER; _br = C_LINE; break;
        default: _bg = _hot ? make_colour_rgb(235, 238, 240) : C_BG; _fg = C_INK; _br = _bg; break;
    }
    if (!_enabled) { _bg = make_colour_rgb(236, 236, 236); _fg = make_colour_rgb(165, 165, 165); _br = _bg; }
    rrect(_x, _y, _x + _w, _y + _h, 12, _bg);
    rrect(_x, _y, _x + _w, _y + _h, 12, _br, true);
    txt(_x + _w / 2, _y + _h / 2 - 1, _label, min(20, _h * 0.48), true, _fg, fa_center, fa_middle);
    return _enabled && ui_clicked(_hot);
}

function ui_toast(_msg) {
    toast_text = _msg;
    toast_time = current_time;
}
