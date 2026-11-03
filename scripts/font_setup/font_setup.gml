/// ============================================================================
/// 字体初始化 —— 替代已停更的 FoxWriting（fw_*）GM8 DLL 扩展
/// ----------------------------------------------------------------------------
/// 原工程在 RoomCreationCode 里用
///     fw_add_font_from_file("font.ttf", 字号, 粗体, 斜体, 0)
/// 在运行时从游戏目录加载 TTF，并在整个 selecter / maker 里用 fw_draw_text 绘制。
/// FoxWriting 是 GM8 专用 DLL（Noisyfox/FoxWriting，2016 年最后更新），它的作用
/// 就是让 GM8 能正常绘制中文；**GM8 的 DLL 在 GMS2 下无法加载**，所以移植之后
/// 这些调用一直是未定义符号。
///
/// 绘制部分已全部换成原生函数（draw_text / draw_text_transformed / string_width /
/// draw_set_font / draw_set_halign / draw_set_valign），是逐一的直接对应。
/// 只有"创建字体"这一步没有原生等价物：**GMS2 不能从文件加载 TTF**。
///
/// 原生只有两条路：
///   A. 在 IDE 里建立 Font 资源 —— 可以随工程分发字体文件，正式发布推荐用这个
///   B. font_add(系统字体名, 字号, 粗体, 斜体, 起始字符, 结束字符) —— 运行时创建
/// 这里用 B：工程不依赖任何外部文件即可编译运行；
/// 代价是字体必须是**本机已安装**的系统字体，不能自带 TTF。
///
/// ⚠️⚠️ 上机前请务必看这一段 ⚠️⚠️
/// font_add 会把 [FONT_FIRST, FONT_LAST] 范围内的字形**一次性全部烘焙**成纹理页：
/// 范围越大，启动越慢、显存占用越大。默认范围覆盖到 CJK 统一汉字区末尾，
/// 这样中/日文曲名与歌词都能显示（这是原 FoxWriting 的能力，也是本工程的实际需要：
/// selecter 画的是 global.SONG_PATH 下 *.ogg 的文件名，maker 画的是歌词）。
///   ・FONT / FONT_M 是 10 号字，全 CJK 范围通常只占两三张纹理页，可以接受。
///   ・FONT_L 是 **48 号字**，全 CJK 范围会非常吃显存与启动时间。
///     若启动过慢或显存吃紧，把 FONT_LAST_L 改成 0x30FF（只保留拉丁 + 假名 +
///     CJK 标点，代价是歌词大字里的汉字会画不出来），或者（推荐）改走方案 A：
///     在 IDE 里为 48 号字建一个 Font 资源，然后让 FONT_L 直接引用它。
/// 这两个宏就是全部的调节点，改一行即可。
/// ============================================================================

#macro FONT_FAMILY   "Consolas"   // 必须是本机已安装的字体
#macro FONT_FIRST    32                  // 起始字符（空格）

//FONT / FONT_M（10 号字）的字模范围上限：覆盖到 CJK 统一汉字区末尾
#macro FONT_LAST_S   0x9FFF

//FONT_L（48 号字）的字模范围上限。
//若启动太慢/显存吃紧，改成 0x30FF（只留拉丁 + 假名 + CJK 标点）。
#macro FONT_LAST_L   0x9FFF

#macro FONT_SIZE_S   10                  // 对应原代码里的 10
#macro FONT_SIZE_L   48                  // 对应原代码里的 48

/// @description 用原生 font_add 建立一个字体；失败时回退到 font0，保证工程仍可运行
/// @param _size   GMS2 字号
/// @param _bold   是否粗体
/// @param _italic 是否斜体
/// @param _last   字模范围上限（起始字符固定为 FONT_FIRST）
function font_setup_add(_size, _bold, _italic, _last) {
    var _fnt;
    _fnt = font_add(FONT_FAMILY, _size, _bold, _italic, FONT_FIRST, _last);
    if (!font_exists(_fnt)) {
        show_debug_message("font_setup: 创建字体 \"" + FONT_FAMILY
                         + "\"（字号 " + string(_size) + "，范围 "
                         + string(FONT_FIRST) + ".." + string(_last) + "）失败，回退到 font0。"
                         + "请确认该字体已安装，或改用 Font 资源。");
        return font0;
    }
    return _fnt;
}
