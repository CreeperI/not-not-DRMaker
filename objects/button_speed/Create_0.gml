event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	maker.PLAYSPEED = real(get_string("Change the OFFSET to :", string(maker.PLAYSPEED)));
	if (maker.PLAYSPEED < 0.1) {
		maker.PLAYSPEED = 0.1;
		show_message("Min 0.1 !");
	}
	if (maker.play) audio_sound_pitch(maker.musicID, maker.PLAYSPEED);
}
