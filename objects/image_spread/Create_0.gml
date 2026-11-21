alp=1;
h=sprite_get_height(image)*0.5
w=sprite_get_height(image)*0.5
easyTween.createTween(self,"h",h,h+random_range(-200,300),1.5,easeOutElastic)
easyTween.createTween(self,"w",w,w+random_range(-200,300),1.5,easeOutElastic)
easyTween.createTween(self,"alp",1,0,3,easeOutExpo)

