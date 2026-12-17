if (dirty) session_save();
if (surface_exists(panel_surf)) surface_free(panel_surf);
deck_free_sprites();
audio_free();
if (sprite_exists(global.spr_board)) sprite_delete(global.spr_board);
if (sprite_exists(global.spr_cover)) sprite_delete(global.spr_cover);
for (var i = 0; i < array_length(global.spr_instr); i++) {
    if (sprite_exists(global.spr_instr[i])) sprite_delete(global.spr_instr[i]);
}
for (var i = 0; i < array_length(global.spr_pages); i++) {
    if (sprite_exists(global.spr_pages[i])) sprite_delete(global.spr_pages[i]);
}
if (global.fnt_head != global.fnt_bold && global.fnt_head != -1) font_delete(global.fnt_head);
if (global.fnt_reg != -1) font_delete(global.fnt_reg);
if (global.fnt_bold != -1 && global.fnt_bold != global.fnt_reg) font_delete(global.fnt_bold);
