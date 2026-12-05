event_inherited();
if (ui_key_press(vk_escape)) {
	question_box_open({
		text: "Are you sure to EXIT ?",
		on_yes: method(self, function() {
			game_end();
		})
	});
}
