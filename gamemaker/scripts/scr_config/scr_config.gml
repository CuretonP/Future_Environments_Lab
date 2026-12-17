// =====================================================================
//  DTNET+ Societal Impacts card game - configuration & constants
// =====================================================================

#macro GUI_W 1920
#macro GUI_H 1080
#macro TOPBAR_H 64
#macro PANEL_W 430

#macro CARD_W 257
#macro CARD_H 359
#macro CARD_SCALE 0.6          // size of a card on the gameboard (board units)
#macro NOTE_SIZE 150           // post-it size (board units)

#macro BOARD_W 1684            // gameboard artwork size (Figma "Gameboard - A3")
#macro BOARD_H 1190

#macro FONT_BASE 32            // fonts are loaded at 32px as SDF and scaled
#macro SAVE_FILE "dtnet_session.json"
#macro MAX_BOARDS 6

// Palette (sampled from the Figma file)
#macro C_TEAL make_colour_rgb(32, 78, 91)
#macro C_TEAL_DARK make_colour_rgb(21, 55, 65)
#macro C_GREEN make_colour_rgb(122, 236, 123)
#macro C_GREEN_SOFT make_colour_rgb(214, 247, 214)
#macro C_BG make_colour_rgb(245, 245, 245)
#macro C_INK make_colour_rgb(28, 38, 43)
#macro C_MUTED make_colour_rgb(104, 114, 120)
#macro C_LINE make_colour_rgb(221, 225, 228)
#macro C_DANGER make_colour_rgb(184, 52, 52)

function config_init() {
    global.note_colours = [
        make_colour_rgb(255, 232, 115),   // yellow
        make_colour_rgb(255, 186, 210),   // pink
        make_colour_rgb(184, 240, 176),   // green
        make_colour_rgb(168, 216, 255),   // blue
        make_colour_rgb(255, 205, 150)    // orange
    ];

    // Zones on the gameboard, in the order they are reported in the PDF
    global.zone_order = [
        "Discussion Space", "Need to Have", "Want to Have", "Nice to Have", "Irrelevant",
        "Play Card Area", "DT Societal Benefits", "DT Societal Harms"
    ];
}

/// Which labelled area of the gameboard a point (board units) falls in
function board_zone_of(_cx, _cy) {
    if (_cx < 410 && _cy >= 880) return "DT Societal Benefits";
    if (_cx >= 1270 && _cy >= 880) return "DT Societal Harms";
    if (_cx >= 640 && _cx < 1045 && _cy >= 790) return "Play Card Area";
    if (_cx < 557) return (_cy < 470) ? "Nice to Have" : "Irrelevant";
    if (_cx >= 1128) return (_cy < 470) ? "Need to Have" : "Want to Have";
    return "Discussion Space";
}
