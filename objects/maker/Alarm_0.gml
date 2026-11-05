alarm[0]=fps*SAVE_DURATION;
if (!AUTOSAVE) exit;
var save_date=string("-{0}-{1}-{2}_{3}-{4}-{5}",
    current_year, current_month, current_day, current_hour, current_minute, current_second);
var AUTOSAVE_PATH=global.AUTOSAVE_PATH+global.projectname+"."+string(global.HARD)+save_date+".txt"
kakidashi(AUTOSAVE_PATH);
