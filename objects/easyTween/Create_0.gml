timePassed=0;
tweens=[];
createTween = function(instance,attribute,start_val,end_val,duration,easing,delay=0){
    var t={}
    t.inst=instance;
    t.attr=attribute;
    t.st=start_val;
    t.ed=end_val;
    t.dur=duration;
    t.stime=timePassed+delay;
    t.ease=easing
    array_push(tweens,t);
}
tweenUpdate= function(tween,idx){
    if (timePassed < tween.stime) exit;
    var prog =(tween.dur<=0) ? 1 : clamp((timePassed-tween.stime)/tween.dur,0,1);
    var changed=tween.ed-tween.st;
    var val = tween.st + changed * tween.ease(prog);
    if (is_struct(tween.inst)){
        struct_set(tween.inst,tween.attr,val);
    }
    else{
        if (!instance_exists(tween.inst)) exit;
        variable_instance_set(tween.inst,tween.attr,val);
    }
    
}
tweenCheck = function(tween,idx){
    if (!is_struct(tween.inst) && !instance_exists(tween.inst)) return false;
    return (timePassed-tween.stime) <= tween.dur;
}