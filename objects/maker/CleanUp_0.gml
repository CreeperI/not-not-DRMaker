if (!is_undefined(musicID)) audio_stop_sound(musicID);
if (musicAsset >= 0) audio_destroy_stream(musicAsset);