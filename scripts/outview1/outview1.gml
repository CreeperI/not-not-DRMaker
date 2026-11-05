/// @description 绘制带（屏幕上下各留一点余量）的上下边界
#macro VIEW_BAND_TOP -50
#macro VIEW_BAND_BOTTOM 950

/// @description 一条长条四边形最多跨多少像素还画。SC 极大（3000 倍流速之类）时相邻 center 的屏幕
///              间距能被拉到几十万像素，整块屏幕都落在四边形内部，画出来就是把屏幕糊住。
#macro QUAD_MAX_SPAN 8000

function outview1(posy) {
    return (posy > VIEW_BAND_BOTTOM||posy < VIEW_BAND_TOP)
}

/// @description 竖直区间 [y1,y2] 是否与绘制带相交。两端都在带外、但中间穿过带时也算相交：
///              长条两端距离很大时（center 间距大）四边形两端都已经在屏幕外，可见的那一段仍然要画，
///              超出的部分交给硬件裁剪。
function span_in_band(y1, y2) {
    return !((max(y1,y2) < VIEW_BAND_TOP)||(min(y1,y2) > VIEW_BAND_BOTTOM))
}

/// @description 一条四边形值不值得画：跨度不能大到整块屏幕都落在它内部，并且要跨过绘制带。
/// @param y1 音符那一端的屏幕 y
/// @param y2 父音符那一端的屏幕 y
function quad_visible(y1, y2) {
    if(abs(y2-y1) > QUAD_MAX_SPAN) return false;
    return span_in_band(y1, y2);
}
