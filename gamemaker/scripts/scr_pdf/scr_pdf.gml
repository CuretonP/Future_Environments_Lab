// =====================================================================
//  PDF export (no extensions needed)
//  For every board: an A3 landscape page with the board as an image,
//  followed by an A4 results page listing cards and post-its per zone.
// =====================================================================

#macro PDF_A3_W 1190.55
#macro PDF_A3_H 841.89
#macro PDF_A4_W 595.28
#macro PDF_A4_H 841.89
#macro PDF_MARGIN 50

/// Main entry. Must run inside a Draw event (it renders boards to surfaces).
function pdf_export_session(_path) {
    var _bgra = pdf_surface_is_bgra();
    var _ctx = { pages: [], content: "", y: 0, title: "" };

    for (var i = 0; i < array_length(session.boards); i++) {
        var _b = session.boards[i];
        var _cap = pdf_capture_board(_b, _bgra);
        array_push(_ctx.pages, {
            w: PDF_A3_W, h: PDF_A3_H,
            content: "q " + string(PDF_A3_W) + " 0 0 " + string(PDF_A3_H) + " 0 0 cm /Im0 Do Q\n",
            img: _cap.buf, iw: _cap.w, ih: _cap.h
        });
        pdf_summary(_ctx, _b);
    }

    var _ok = pdf_write_file(_path, _ctx.pages);
    for (var p = 0; p < array_length(_ctx.pages); p++) {
        if (_ctx.pages[p].img != undefined) buffer_delete(_ctx.pages[p].img);
    }
    return _ok;
}

/// Surfaces are read back as BGRA on some platforms and RGBA on others - test it.
function pdf_surface_is_bgra() {
    var _s = surface_create(4, 4);
    surface_set_target(_s);
    draw_clear(c_red);
    surface_reset_target();
    var _b = buffer_create(64, buffer_fixed, 1);
    buffer_get_surface(_b, _s, 0);
    var _first = buffer_peek(_b, 0, buffer_u8);
    buffer_delete(_b);
    surface_free(_s);
    return _first < 128;
}

/// Render a board at full artwork resolution and return zlib-compressed RGB pixels
function pdf_capture_board(_b, _bgra) {
    // Render at the board artwork's native resolution (A2 export) for a sharp PDF
    var _k = sprite_exists(global.spr_board) ? sprite_get_width(global.spr_board) / BOARD_W : 1;
    var _w = round(BOARD_W * _k), _h = round(BOARD_H * _k), _n = _w * _h;
    var _surf = surface_create(_w, _h);
    surface_set_target(_surf);
    draw_clear(c_white);
    board_draw(_b, 0, 0, _k, false);
    surface_reset_target();

    var _raw = buffer_create(_n * 4, buffer_fixed, 1);
    buffer_get_surface(_raw, _surf, 0);
    surface_free(_surf);

    var _rgb = buffer_create(_n * 3, buffer_fixed, 1);
    buffer_seek(_raw, buffer_seek_start, 0);
    if (_bgra) {
        repeat (_n) {
            var _c0 = buffer_read(_raw, buffer_u8);
            var _c1 = buffer_read(_raw, buffer_u8);
            var _c2 = buffer_read(_raw, buffer_u8);
            buffer_read(_raw, buffer_u8);
            buffer_write(_rgb, buffer_u8, _c2);
            buffer_write(_rgb, buffer_u8, _c1);
            buffer_write(_rgb, buffer_u8, _c0);
        }
    } else {
        repeat (_n) {
            var _r = buffer_read(_raw, buffer_u8);
            var _g = buffer_read(_raw, buffer_u8);
            var _bl = buffer_read(_raw, buffer_u8);
            buffer_read(_raw, buffer_u8);
            buffer_write(_rgb, buffer_u8, _r);
            buffer_write(_rgb, buffer_u8, _g);
            buffer_write(_rgb, buffer_u8, _bl);
        }
    }
    var _z = buffer_compress(_rgb, 0, _n * 3);   // zlib stream == PDF /FlateDecode
    buffer_delete(_raw);
    buffer_delete(_rgb);
    return { buf: _z, w: _w, h: _h };
}

// ---------------------------------------------------------------- results page(s)

function pdf_summary(_ctx, _b) {
    _ctx.title = _b.name;
    pdf_page_begin(_ctx, false);

    var _teal = [0.125, 0.306, 0.357], _ink = [0.11, 0.15, 0.17], _muted = [0.41, 0.45, 0.47];

    pdf_line(_ctx, "DTNET+ Societal Impacts of Digital Twins - session results", 18, true, _teal, 0, 4);
    pdf_line(_ctx, _b.name + "   |   exported " + date_datetime_string(date_current_datetime()), 11, false, _muted, 0, 14);

    pdf_line(_ctx, "Project: " + ((_b.project == "") ? "-" : _b.project), 12, false, _ink, 0, 0);
    pdf_line(_ctx, "Iteration: " + ((_b.iteration == "") ? "-" : _b.iteration), 12, false, _ink, 0, 0);
    pdf_line(_ctx, "Review decision: " + ((_b.decision == "") ? "not set" : _b.decision), 12, false, _ink, 0, 0);
    pdf_line(_ctx, "Conflict: " + (_b.conflict ? "yes" : "no") + "      Resolution: " + (_b.resolution ? "yes" : "no"), 12, false, _ink, 0, 6);

    var _nb = 0, _nh = 0, _nn = 0;
    for (var i = 0; i < array_length(_b.items); i++) {
        var _it = _b.items[i];
        if (_it.type == "note") _nn++;
        else if (global.card_map[$ _it.key].set == "benefit") _nb++;
        else _nh++;
    }
    pdf_line(_ctx, "On the board: " + string(_nb) + " benefit cards, " + string(_nh) + " harm cards, " + string(_nn) + " post-its", 12, true, _ink, 0, 16);

    if (array_length(_b.items) == 0) {
        pdf_line(_ctx, "Nothing has been placed on this board yet.", 12, false, _muted, 0, 0);
    }

    for (var z = 0; z < array_length(global.zone_order); z++) {
        var _zone = global.zone_order[z];
        var _list = [];
        for (var k = 0; k < array_length(_b.items); k++) {
            var _zi = _b.items[k];
            var _zsz = item_size(_zi);
            if (board_zone_of(_zi.x + _zsz[0] / 2, _zi.y + _zsz[1] / 2) == _zone) {
                if (_zi.type == "note" && string_trim(_zi.text) == "") continue;
                array_push(_list, _zi);
            }
        }
        if (array_length(_list) == 0) continue;
        array_sort(_list, function(_a, _bb) { return (_a.y - _bb.y) != 0 ? (_a.y - _bb.y) : (_a.x - _bb.x); });

        pdf_line(_ctx, _zone, 14, true, _teal, 0, 4);
        for (var j = 0; j < array_length(_list); j++) {
            var _li = _list[j];
            if (_li.type == "card") {
                var _c = global.card_map[$ _li.key];
                var _kind = (_c.set == "benefit") ? "Benefit" : "Harm";
                pdf_line(_ctx, "• [" + _kind + "] " + _c.category + ": " + _c.title, 11, true, _ink, 10, 1);
                pdf_line(_ctx, _c.text, 10, false, _muted, 22, 6);
            } else {
                var _t = string_replace_all(string_trim(_li.text), "\n", " / ");
                pdf_line(_ctx, "• Post-it: " + _t, 11, false, _ink, 10, 6);
            }
        }
        _ctx.y -= 8;
    }
    pdf_page_end(_ctx);
}

function pdf_page_begin(_ctx, _continued) {
    _ctx.content = "";
    _ctx.y = PDF_A4_H - 60;
    if (_continued) {
        _ctx.content += "0.41 0.45 0.47 rg BT /F1 10 Tf 1 0 0 1 " + string(PDF_MARGIN) + " " + string(PDF_A4_H - 40) + " Tm (" + pdf_str(_ctx.title + " (continued)") + ") Tj ET\n";
    }
}

function pdf_page_end(_ctx) {
    array_push(_ctx.pages, { w: PDF_A4_W, h: PDF_A4_H, content: _ctx.content, img: undefined, iw: 0, ih: 0 });
    _ctx.content = "";
}

function pdf_line(_ctx, _text, _size, _bold, _rgb, _indent, _gap_after) {
    var _lines = pdf_wrap(_text, _size, PDF_A4_W - PDF_MARGIN * 2 - _indent);
    for (var i = 0; i < array_length(_lines); i++) {
        if (_ctx.y < 60) {
            pdf_page_end(_ctx);
            pdf_page_begin(_ctx, true);
        }
        _ctx.content += string(_rgb[0]) + " " + string(_rgb[1]) + " " + string(_rgb[2]) + " rg BT /"
            + (_bold ? "F2" : "F1") + " " + string(_size) + " Tf 1 0 0 1 "
            + string(PDF_MARGIN + _indent) + " " + string(_ctx.y) + " Tm (" + pdf_str(_lines[i]) + ") Tj ET\n";
        _ctx.y -= _size * 1.32;
    }
    _ctx.y -= _gap_after;
}

/// Word-wrap using an average Helvetica character width
function pdf_wrap(_s, _size, _maxw) {
    var _maxc = max(12, floor(_maxw / (_size * 0.52)));
    var _words = string_split(_s, " ", true);
    var _out = [], _line = "";
    for (var i = 0; i < array_length(_words); i++) {
        var _w = _words[i];
        var _cand = (_line == "") ? _w : (_line + " " + _w);
        if (string_length(_cand) > _maxc && _line != "") {
            array_push(_out, _line);
            _line = _w;
        } else {
            _line = _cand;
        }
    }
    if (_line != "" || array_length(_out) == 0) array_push(_out, _line);
    return _out;
}

/// Convert a UTF-8 string into an escaped PDF literal using WinAnsi encoding
function pdf_str(_s) {
    var _out = "";
    var _n = string_length(_s);
    for (var i = 1; i <= _n; i++) {
        var _ch = string_char_at(_s, i);
        var _o = ord(_ch);
        if (_o == 40 || _o == 41 || _o == 92) _out += "\\" + _ch;
        else if (_o >= 32 && _o < 127) _out += _ch;
        else if (_o == 8216 || _o == 8217) _out += "'";
        else if (_o == 8220 || _o == 8221) _out += "\"";
        else if (_o == 8211) _out += "\\226";
        else if (_o == 8212) _out += "\\227";
        else if (_o == 8226) _out += "\\225";
        else if (_o == 8230) _out += "\\205";
        else if (_o >= 160 && _o <= 255) _out += "\\" + pdf_octal(_o);
        else if (_o == 9 || _o == 10 || _o == 13) _out += " ";
        else _out += "?";
    }
    return _out;
}

function pdf_octal(_n) {
    var _s = "";
    repeat (3) { _s = string(_n mod 8) + _s; _n = _n div 8; }
    return _s;
}

function pdf_pad10(_n) {
    var _s = string(_n);
    return string_repeat("0", 10 - string_length(_s)) + _s;
}

function pdf_text(_buf, _s) {
    buffer_write(_buf, buffer_text, _s);
}

// ---------------------------------------------------------------- file writer

function pdf_write_file(_path, _pages) {
    var _buf = buffer_create(1024 * 1024, buffer_grow, 1);
    var _offs = [];

    pdf_text(_buf, "%PDF-1.4\n");
    buffer_write(_buf, buffer_u8, 37);   // binary marker comment
    buffer_write(_buf, buffer_u8, 226);
    buffer_write(_buf, buffer_u8, 227);
    buffer_write(_buf, buffer_u8, 207);
    buffer_write(_buf, buffer_u8, 211);
    buffer_write(_buf, buffer_u8, 10);

    // object numbers: 1 catalog, 2 pages, 3-4 fonts, then page/content/image per page
    var _np = array_length(_pages);
    var _next = 5;
    var _page_id = [], _cont_id = [], _img_id = [];
    for (var p = 0; p < _np; p++) {
        _page_id[p] = _next++;
        _cont_id[p] = _next++;
        _img_id[p] = (_pages[p].img != undefined) ? _next++ : -1;
    }
    var _count = _next - 1;

    _offs[1] = buffer_tell(_buf);
    pdf_text(_buf, "1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");

    var _kids = "";
    for (var p = 0; p < _np; p++) _kids += string(_page_id[p]) + " 0 R ";
    _offs[2] = buffer_tell(_buf);
    pdf_text(_buf, "2 0 obj\n<< /Type /Pages /Kids [" + _kids + "] /Count " + string(_np) + " >>\nendobj\n");

    _offs[3] = buffer_tell(_buf);
    pdf_text(_buf, "3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>\nendobj\n");
    _offs[4] = buffer_tell(_buf);
    pdf_text(_buf, "4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>\nendobj\n");

    for (var p = 0; p < _np; p++) {
        var _pg = _pages[p];
        var _res = "<< /Font << /F1 3 0 R /F2 4 0 R >>";
        if (_img_id[p] > 0) _res += " /XObject << /Im0 " + string(_img_id[p]) + " 0 R >>";
        _res += " >>";

        _offs[_page_id[p]] = buffer_tell(_buf);
        pdf_text(_buf, string(_page_id[p]) + " 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 "
            + string(_pg.w) + " " + string(_pg.h) + "] /Resources " + _res
            + " /Contents " + string(_cont_id[p]) + " 0 R >>\nendobj\n");

        _offs[_cont_id[p]] = buffer_tell(_buf);
        pdf_text(_buf, string(_cont_id[p]) + " 0 obj\n<< /Length " + string(string_byte_length(_pg.content)) + " >>\nstream\n");
        pdf_text(_buf, _pg.content);
        pdf_text(_buf, "\nendstream\nendobj\n");

        if (_img_id[p] > 0) {
            var _len = buffer_get_size(_pg.img);
            _offs[_img_id[p]] = buffer_tell(_buf);
            pdf_text(_buf, string(_img_id[p]) + " 0 obj\n<< /Type /XObject /Subtype /Image /Width " + string(_pg.iw)
                + " /Height " + string(_pg.ih) + " /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /FlateDecode /Length "
                + string(_len) + " >>\nstream\n");
            var _pos = buffer_tell(_buf);
            if (buffer_get_size(_buf) < _pos + _len + 64) buffer_resize(_buf, _pos + _len + 65536);
            buffer_copy(_pg.img, 0, _len, _buf, _pos);
            buffer_seek(_buf, buffer_seek_start, _pos + _len);
            pdf_text(_buf, "\nendstream\nendobj\n");
        }
    }

    var _xref = buffer_tell(_buf);
    pdf_text(_buf, "xref\n0 " + string(_count + 1) + "\n0000000000 65535 f \n");
    for (var i = 1; i <= _count; i++) pdf_text(_buf, pdf_pad10(_offs[i]) + " 00000 n \n");
    pdf_text(_buf, "trailer\n<< /Size " + string(_count + 1) + " /Root 1 0 R >>\nstartxref\n" + string(_xref) + "\n%%EOF\n");

    var _size = buffer_tell(_buf);
    buffer_save_ext(_buf, _path, 0, _size);
    buffer_delete(_buf);
    return file_exists(_path);
}
