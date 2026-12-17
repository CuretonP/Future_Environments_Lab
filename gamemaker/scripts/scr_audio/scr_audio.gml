// =====================================================================
//  Subtle card sounds. OGG files in Included Files > sounds are streamed
//  at runtime; each sound has a few variations and a slight random pitch
//  so repeated actions don't sound mechanical. Press M to mute.
// =====================================================================

#macro SFX_VOLUME 0.45

function audio_init() {
    global.sound_on = true;
    global.snd = {};
    var _dir = working_directory + "sounds/";
    var _names = ["card_pick", "card_place", "card_flip", "card_deal", "note_place"];
    for (var i = 0; i < array_length(_names); i++) {
        var _list = [];
        for (var v = 1; v <= 3; v++) {
            var _f = _dir + _names[i] + "_" + string(v) + ".ogg";
            if (file_exists(_f)) {
                var _s = audio_create_stream(_f);
                if (_s != -1) array_push(_list, _s);
            }
        }
        global.snd[$ _names[i]] = _list;
    }
}

/// Play one of the variations of a sound, quietly and with a little pitch variation
function sfx(_name, _gain = 1) {
    if (!global.sound_on) return;
    var _list = global.snd[$ _name];
    if (!is_array(_list) || array_length(_list) == 0) return;
    var _s = _list[irandom(array_length(_list) - 1)];
    audio_play_sound(_s, 1, false, SFX_VOLUME * _gain, 0, random_range(0.94, 1.06));
}

function audio_toggle() {
    global.sound_on = !global.sound_on;
    if (!global.sound_on) audio_stop_all();
    ui_toast(global.sound_on ? "Sound on" : "Sound off  (press M to turn it back on)");
}

function audio_free() {
    var _names = variable_struct_get_names(global.snd);
    for (var i = 0; i < array_length(_names); i++) {
        var _list = global.snd[$ _names[i]];
        for (var j = 0; j < array_length(_list); j++) audio_destroy_stream(_list[j]);
    }
}
