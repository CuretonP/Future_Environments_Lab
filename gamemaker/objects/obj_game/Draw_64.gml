global.click_used = false;
global.ui_active = (overlay == undefined) && (export_stage == 0);
gpu_set_texfilter(true);

if (state == "menu") menu_draw();
else board_screen_draw();

overlay_draw();
toast_draw();

// PDF export runs inside a Draw event because it renders boards to surfaces
if (export_stage > 0) {
    draw_set_alpha(0.55);
    draw_rectangle_colour(0, 0, GUI_W, GUI_H, c_black, c_black, c_black, c_black, false);
    draw_set_alpha(1);
    rrect(GUI_W / 2 - 260, GUI_H / 2 - 60, GUI_W / 2 + 260, GUI_H / 2 + 60, 18, c_white);
    txt(GUI_W / 2, GUI_H / 2, "Exporting PDF…", 28, 2, C_INK, fa_center, fa_middle);

    if (export_stage == 2) {
        var _ok = pdf_export_session(export_path);
        export_stage = 0;
        ui_toast(_ok ? ("PDF saved: " + filename_name(export_path)) : "Could not save the PDF - try another folder");
    } else {
        export_stage = 2;   // let the "Exporting" message appear first
    }
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
