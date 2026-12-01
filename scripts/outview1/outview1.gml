#macro VIEW_BAND_TOP -50
#macro VIEW_BAND_BOTTOM 950

// 长条四边形的最大绘制跨度（避免极高流速下单个四边形铺满整屏）
#macro QUAD_MAX_SPAN 8000

function outview1(posy) {
    return (posy > VIEW_BAND_BOTTOM||posy < VIEW_BAND_TOP)
}

function span_in_band(y1, y2) {
    return !((max(y1,y2) < VIEW_BAND_TOP)||(min(y1,y2) > VIEW_BAND_BOTTOM))
}

function quad_visible(y1, y2) {
    if(abs(y2-y1) > QUAD_MAX_SPAN) return false;
    return span_in_band(y1, y2);
}
