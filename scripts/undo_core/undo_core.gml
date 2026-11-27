/// @description 撤销 / 重做。一次用户操作 = 一个事务，事务里只存被改动的部分：
///              音符存被改动字段的旧值，BPM / SC 存被改动的段（含增删与下标）。
///              "新建"和"删除"写成同一套字段回填（墓碑 = nid -1 / kind 0），
///              所以撤销永远是在原结构体上原地写回 —— 不替换数组元素，
///              onpu 实例、小节桶、oya_ref 持有的引用都不会失效。
///              派生数据（ms / dms / up_arr / oya_ref / 小节桶）不存，撤销后统一重算。

#macro UNDO_STACK_MAX 200

/// @description 初始化撤销栈（maker/Create_0 调用）。深度是变量，以后做设置项时改这里。
function undo_init() {
	global.undo = {
		depth : UNDO_STACK_MAX,
		txn   : undefined,
		stack : [],
		redo  : [],
		serial : 0,
	};
}

/// @description 开一个事务；同一帧内的多次调用只补标签（同一个手势合成一步），
///              跨帧说明上一笔已经结束 —— 先收口再开新的。
///              正常由 maker_controller/Begin Step 收口，这里只是兜底：
///              提交点万一没跑到，也不会把好几次操作攒成一个事务。
/// @param _force 忽略"同帧合并"，无条件先收口再开新事务（脚本批量逐条记一步时用）
function undo_begin(_label = "", _force = false) {
	var _u = global.undo;
	if (!is_struct(_u) || !instance_exists(maker)) return;
	if (is_struct(_u.txn))
	{
		if (!_force && _u.txn.frame == current_time)
		{
			if (_label != "" && _u.txn.label == "") _u.txn.label = _label;
			return;
		}
		undo_commit();
	}
	_u.serial += 1;
	_u.txn = {
		serial : _u.serial,
		label  : _label,
		frame  : current_time,
		nhit   : [],
		nold   : [],
		nnew   : [],
		top    : [],
		tnew   : [],
		offset : maker.OFFSET,
		beat   : maker.BEAT,
		oya    : maker.current_oya,
		oya_ref: maker.current_oya_ref,
		offset_new   : undefined,
		beat_new     : undefined,
		oya_new      : undefined,
		oya_ref_new  : undefined,
	};
}

/// @description 取当前事务；没有（或已经跨帧）就开一个。所有记录函数都走这里，
///              万一某个改动点漏了 undo_begin，也不会丢掉这一笔记录。
function undo_scope() {
	var _u = global.undo;
	if (!is_struct(_u)) return undefined;
	if (!is_struct(_u.txn) || _u.txn.frame != current_time) undo_begin("Edit");
	return _u.txn;
}

/// @description 记录音符被改动前的字段（首次触碰时记一次）
function undo_touch(_n) {
	undo_touch_ex(_n, false);
}

/// @description 记录"新建了音符 _n"：撤销 = 把它打回墓碑
function undo_touch_new(_n) {
	undo_touch_ex(_n, true);
}

function undo_touch_ex(_n, _created) {
	if (!is_struct(_n)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	if (_n.utouch == _t.serial) return;
	_n.utouch = _t.serial;
	array_push(_t.nhit, _n);
	if (_created) {
		array_push(_t.nold, [-1, 0, 0, 0, 0, "", 0, ""]);
	} else {
		array_push(_t.nold, undo_note_read(_n));
	}
}

/// @description 记录一段 BPM / SC 的旧值（_tbl：0 = bpm_list，1 = sc_list）
function undo_tbl_set(_tbl, _ref) {
	if (!is_struct(_ref)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	array_push(_t.top, {k : 0, t : _tbl, ref : _ref, a : _ref.time, b : _ref.val});
}

/// @description 记录"新增了一段"，撤销 = 按引用从表里摘掉
function undo_tbl_add(_tbl, _ref) {
	if (!is_struct(_ref)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	array_push(_t.top, {k : 1, t : _tbl, ref : _ref});
}

/// @description 记录"删掉了下标 _idx 的段"，撤销 = 插回原下标
function undo_tbl_del(_tbl, _ref, _idx) {
	if (!is_struct(_ref)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	array_push(_t.top, {k : 2, t : _tbl, ref : _ref, idx : _idx});
}

/// @description 收口当前事务。什么都没改的空事务直接丢掉。由每帧的 Begin Step 调用。
function undo_commit() {
	var _u = global.undo;
	if (!is_struct(_u) || !is_struct(_u.txn)) return false;
	var _t = _u.txn;
	_u.txn = undefined;
	if (!undo_txn_changed(_t)) return false;
	array_push(_u.stack, _t);
	while (array_length(_u.stack) > _u.depth) array_delete(_u.stack, 0, 1);
	_u.redo = [];
	maker.chart_dirty = true;
	return true;
}

/// @description 丢弃当前打开的事务，并把它已经做过的改动撤回。空事务直接丢掉。
///              脚本批次执行出错时用，用户手动撤销不经过这里。
/// @returns {bool} 是否真的回滚了东西
function undo_rollback() {
	var _u = global.undo;
	if (!is_struct(_u) || !is_struct(_u.txn)) return false;
	var _t = _u.txn;
	_u.txn = undefined;
	if (!undo_txn_changed(_t)) return false;
	undo_apply(_t, false);
	maker.chart_dirty = true;
	return true;
}

function undo_txn_changed(_t) {
	var i;
	for (i = 0; i < array_length(_t.nhit); i += 1)
	{
		var _n = _t.nhit[i];
		if (!is_struct(_n)) continue;
		if (!undo_note_equal(undo_note_read(_n), _t.nold[i])) return true;
	}
	for (i = 0; i < array_length(_t.top); i += 1)
	{
		var _op = _t.top[i];
		if (_op.k != 0) return true;
		if (_op.ref.time != _op.a || _op.ref.val != _op.b) return true;
	}
	if (maker.OFFSET != _t.offset) return true;
	if (maker.BEAT != _t.beat) return true;
	return (maker.current_oya != _t.oya);
}

function undo_note_equal(_f1, _f2) {
	for (var i = 0; i < 8; i += 1)
	{
		if (_f1[i] != _f2[i]) return false;
	}
	return true;
}

/// @description 撤销一步。播放中与拖拽中不响应，没有任何可撤销的也不响应。
/// @returns {bool} 是否真的撤销了一步
function undo_back() {
	var _u = global.undo;
	if (!is_struct(_u) || !instance_exists(maker)) return false;
	if (maker.play) return false;
	if (is_struct(maker.drag_note)) return false;
	undo_commit();
	var _n = array_length(_u.stack);
	if (_n <= 0) return false;
	var _t = _u.stack[_n - 1];
	array_delete(_u.stack, _n - 1, 1);
	undo_apply(_t, false);
	array_push(_u.redo, _t);
	maker.chart_dirty = true;
	return true;
}

/// @description 重做一步
/// @returns {bool} 是否真的重做了一步
function undo_forward() {
	var _u = global.undo;
	if (!is_struct(_u) || !instance_exists(maker)) return false;
	if (maker.play) return false;
	if (is_struct(maker.drag_note)) return false;
	undo_commit();
	var _n = array_length(_u.redo);
	if (_n <= 0) return false;
	var _t = _u.redo[_n - 1];
	array_delete(_u.redo, _n - 1, 1);
	undo_apply(_t, true);
	array_push(_u.stack, _t);
	maker.chart_dirty = true;
	return true;
}

/// @description 写盘后清掉"未保存"标记（只认写 SONGS_SAVE 的那次）
function undo_mark_saved() {
	if (instance_exists(maker)) maker.chart_dirty = false;
}

function undo_apply(_t, _forward) {
	var _i, _n;
	with (maker)
	{
		if (array_length(_t.top) > 0)
		{
			if (_forward)
			{
				for (_i = 0; _i < array_length(_t.top); _i += 1) undo_op_forward(_t, _i);
			}
			else
			{
				for (_i = array_length(_t.top) - 1; _i >= 0; _i -= 1) undo_op_backward(_t, _i);
			}
			bpm_narabi();
			sc_narabi();
		}

		for (_i = 0; _i < array_length(_t.nhit); _i += 1)
		{
			_n = _t.nhit[_i];
			if (!is_struct(_n)) continue;
			if (_forward)
			{
				undo_note_write(_n, _t.nnew[_i]);
			}
			else
			{
				_t.nnew[_i] = undo_note_read(_n);
				undo_note_write(_n, _t.nold[_i]);
			}
		}

		if (_forward)
		{
			OFFSET = _t.offset_new;
			BEAT = _t.beat_new;
			current_oya = _t.oya_new;
			current_oya_ref = _t.oya_ref_new;
		}
		else
		{
			_t.offset_new = OFFSET;
			_t.beat_new = BEAT;
			_t.oya_new = current_oya;
			_t.oya_ref_new = current_oya_ref;
			OFFSET = _t.offset;
			BEAT = _t.beat;
			current_oya = _t.oya;
			current_oya_ref = _t.oya_ref;
		}

		undo_refresh(_t);
	}
}

/// @description 这一笔改动是否影响时间映射（表 / OFFSET / BEAT / ichi）。
///              只有它会触发整谱的 ms / dms 重算 —— 成本与"改一次 BPM/SC"相同，
///              改其它字段（kind / pos / width / up）时不该顺手把整谱算一遍。
function undo_txn_timing(_t) {
	if (array_length(_t.top) > 0) return true;
	if (_t.offset != _t.offset_new) return true;
	if (_t.beat != _t.beat_new) return true;
	for (var i = 0; i < array_length(_t.nhit); i += 1)
	{
		if (!is_struct(_t.nhit[i])) continue;
		if (_t.nold[i][2] != _t.nnew[i][2]) return true;
	}
	return false;
}

/// @description 撤销 / 重做之后把派生数据重算一遍
///              （与 maker/Step_0 里 bpm_dirty / sc_dirty 的两段等价，只是立即执行，
///              不依赖事件顺序，撤销当帧就能看到正确位置）
function undo_refresh(_t) {
	chart_refresh(undo_txn_timing(_t));
}

/// @description 重算派生数据（撤销/重做、脚本批量执行完共用这一份）
/// @param _timing 是否重算时间映射相关缓存（BPM / SC / OFFSET / BEAT / ichi 变了才需要）
function chart_refresh(_timing) {
	with (maker)
	{
		if (_timing)
		{
			beat_to_realtime();
			scr_get_scr();
			note_refresh_cache(note_list);
			if (variable_struct_names_count(note_dms_bins) > 0) note_dms_bins_build(note_dms_bins, note_list);
			bpm_dirty = false;
			sc_dirty = false;
		}
		note_bins_build(note_bins, note_list);
		note_link_parents(note_list);
		drag_note = undefined;
		drag_origin = undefined;
		alarm[2] = 1;
	}
}

function undo_op_backward(_t, _i) {
	var _op = _t.top[_i];
	if (_op.k == 0)
	{
		_t.tnew[_i] = [_op.ref.time, _op.ref.val];
		_op.ref.time = _op.a;
		_op.ref.val = _op.b;
	}
	else if (_op.k == 1)
	{
		undo_tbl_remove(_op.t, _op.ref);
	}
	else
	{
		undo_tbl_insert(_op.t, _op.ref, _op.idx);
	}
}

function undo_op_forward(_t, _i) {
	var _op = _t.top[_i];
	if (_op.k == 0)
	{
		_op.ref.time = _t.tnew[_i][0];
		_op.ref.val = _t.tnew[_i][1];
	}
	else if (_op.k == 1)
	{
		undo_tbl_append(_op.t, _op.ref);
	}
	else
	{
		undo_tbl_remove(_op.t, _op.ref);
	}
}

function undo_tbl_list(_tbl) {
	if (_tbl == 0) return maker.bpm_list;
	return maker.sc_list;
}

function undo_tbl_store(_tbl, _list) {
	if (_tbl == 0) maker.bpm_list = _list;
	else maker.sc_list = _list;
}

function undo_tbl_remove(_tbl, _ref) {
	var _list = undo_tbl_list(_tbl);
	for (var i = 0; i < array_length(_list); i += 1)
	{
		if (_list[i] == _ref)
		{
			array_delete(_list, i, 1);
			break;
		}
	}
	undo_tbl_store(_tbl, _list);
}

function undo_tbl_insert(_tbl, _ref, _idx) {
	var _list = undo_tbl_list(_tbl);
	array_insert(_list, clamp(_idx, 0, array_length(_list)), _ref);
	undo_tbl_store(_tbl, _list);
}

function undo_tbl_append(_tbl, _ref) {
	var _list = undo_tbl_list(_tbl);
	array_push(_list, _ref);
	undo_tbl_store(_tbl, _list);
}

function undo_note_read(_n) {
	return [_n.nid, _n.kind, _n.ichi, _n.pos, _n.width, _n.up, _n.oya, _n.dndir];
}

function undo_note_write(_n, _f) {
	_n.nid   = _f[0];
	_n.kind  = _f[1];
	_n.ichi  = _f[2];
	_n.pos   = _f[3];
	_n.width = _f[4];
	_n.up    = _f[5];
	_n.oya   = _f[6];
	_n.dndir = _f[7];
	if (_n.nid >= 0 && _n.kind >= 1) _n.up_arr = nsc_parser(_n.up);
}
