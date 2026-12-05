event_inherited();
btn_w = 64;
btn_h = 64;
btn_down = function() {
	return ui_hold(mb_any);
}
btn_activate = function() {
	question_box_open({
		text: "Are you sure to EXIT ?",
		on_yes: method(self, function() {
			game_end();
		})
	});
}
