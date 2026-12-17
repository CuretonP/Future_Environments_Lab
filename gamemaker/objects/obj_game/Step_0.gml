global.mx = device_mouse_x_to_gui(0);
global.my = device_mouse_y_to_gui(0);

if (keyboard_check_pressed(vk_f11)) window_set_fullscreen(!window_get_fullscreen());
if (keyboard_check_pressed(ord("M")) && editing == undefined) audio_toggle();

// Export: ask for a file name here (modal dialog), render in Draw GUI next frames
if (export_request) {
    export_request = false;
    if (editing != undefined) edit_end();
    var _name = "DTNET_results";
    var _p = current_board().project;
    if (_p != "") _name += "_" + string_replace_all(_p, " ", "_");
    var _path = get_save_filename("PDF document|*.pdf", _name + ".pdf");
    if (_path != "") {
        if (string_lower(filename_ext(_path)) != ".pdf") _path += ".pdf";
        export_path = _path;
        export_stage = 1;
    }
}

if (state == "board" && export_stage == 0) board_step();

// Autosave every few seconds while there are changes
if (dirty) {
    autosave_timer += delta_time / 1000000;
    if (autosave_timer > 4) session_save();
}
