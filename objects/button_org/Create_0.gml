event_inherited();
btn_w = 128;
btn_h = 64;
btn_trigger = function() {
	return ui_release(mb_any);
}
btn_activate = function() {
	question_box_open({
		text: "This is a very dangerous option . I will save the data at BACKUP folder and do it . Are you sure ?",
		on_yes: method(self, function() {
			with (maker) {
				kakidashi(BACKUP_SAVE);
				kakidashi(SONGS_SAVE);
			}
			show_message("Saved!");
			room_goto(room2);
		})
	});
}
