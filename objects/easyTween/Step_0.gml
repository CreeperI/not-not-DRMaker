timePassed+=delta_time/1_000_000;
array_foreach(tweens,tweenUpdate);
array_resize(tweens,array_filter_ext(tweens,tweenCheck));
