
function dbg_struct() {
    var q = new LuaState();
    q.addCode(@'
    function d_get(t, k) return t[k] end
    function d_set(t, k, v) t[k] = v end
    function d_call(f, ...) return f(...) end
    ');
    var s = { num: 3 };
    show_debug_message("GML> push struct + index");
    show_debug_message("GML> read = " + string(q.call("d_get", s, "num")));
    show_debug_message("GML> newindex");
    q.call("d_set", s, "num", 5);
    show_debug_message("GML> s.num = " + string(s.num));
    var fn = function(_n) { return "wow" + string(_n); };
    show_debug_message("GML> invoke gml method from lua");
    show_debug_message("GML> result = " + string(q.call("d_call", fn, 5)));
    show_debug_message("GML> all done");
}