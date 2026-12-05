event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_press(mb_any);
}
btn_activate = function() {
	input_box_open({
		title: "Change the PLAYSPEED to :",
		value: string(maker.PLAYSPEED),
		on_confirm: method(self, function(_s) {
			maker.PLAYSPEED = real(_s);
			if (maker.PLAYSPEED < 0.1) {
				maker.PLAYSPEED = 0.1;
				show_message("Min 0.1 !");
			}
			if (maker.play) audio_sound_pitch(maker.musicID, maker.PLAYSPEED);
		})
	});
}
