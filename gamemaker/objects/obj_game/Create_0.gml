/// obj_game - single controller for the whole game (menu, boards, export)

display_set_gui_size(GUI_W, GUI_H);
if (os_type == os_windows || os_type == os_macosx || os_type == os_linux) {
    window_set_size(1600, 900);
    call_later(2, time_source_units_frames, function() { window_center(); });
}
randomize();

config_init();
ui_init();
deck_define();
deck_load_sprites();
about_define();
audio_init();

// --- screen state
state = "menu";            // "menu" (About section) | "board"
menu_page = 0;

// --- session data (boards, cards, post-its)
session = session_new();
board_index = 0;
dirty = false;
autosave_timer = 0;
has_save = file_exists(SAVE_FILE);
if (has_save) session_load();

// --- board camera
view_s = 1;
view_ox = 0;
view_oy = 0;
view_fit();

// --- interaction
selected = undefined;
drag_item = undefined;
drag_dx = 0;
drag_dy = 0;
drag_moved = false;
panning = false;
pan_mx = 0; pan_my = 0; pan_ox = 0; pan_oy = 0;
drag_new = undefined;          // card key being dragged out of the deck panel
drag_new_sx = 0;
drag_new_sy = 0;
editing = undefined;           // { target, field, maxlen, multi }
overlay = undefined;           // card viewer, context menu or confirm dialog
overlay_last = undefined;
last_click_time = 0;
last_click_item = undefined;

// --- deck panel
panel_tab = "benefit";
panel_scroll = 0;
panel_surf = -1;

// --- export + messages
export_request = false;
export_stage = 0;
export_path = "";
toast_text = "";
toast_time = 0;
