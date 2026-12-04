/// @description 撤销与重做：每次操作只记录被修改的音符字段和 BPM/SC 段；
///              新建与删除统一通过写回字段（已删除为 nid=-1、kind=0）实现，不增删或重排 note_list 元素。

#macro UNDO_STACK_MAX 200

function undo_init() {
	global.undo = {
		depth : UNDO_STACK_MAX,
		txn   : undefined,
		stack : [],
		redo  : [],
		serial : 0,
		frame : 0,
	};
}

/// @description 开始一条新的撤销记录；同一帧内的多次调用默认合并为一步
/// @param _force 为 true 时不合并同帧记录，先把上一条提交再新建（供脚本逐条记录使用）
function undo_begin(_label = "", _force = false) {
	var _u = global.undo;
	if (!is_struct(_u) || !instance_exists(maker)) return;
	if (is_struct(_u.txn))
	{
		if (!_force && _u.txn.frame == _u.frame)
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
		frame  : _u.frame,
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

/// @description 每帧末尾推进帧号并收口本帧的撤销记录（由 maker_controller 的 Step 调用）
function undo_tick() {
	var _u = global.undo;
	if (!is_struct(_u)) return;
	_u.frame += 1;
	if (instance_exists(maker) && !is_struct(maker.drag_note)) undo_commit();
}

function undo_scope() {
	var _u = global.undo;
	if (!is_struct(_u)) return undefined;
	if (!is_struct(_u.txn) || _u.txn.frame != _u.frame) undo_begin("Edit");
	return _u.txn;
}

/// @description 记录音符修改前的旧值（单步内同一音符只记一次）
function undo_touch(_n) {
	undo_touch_ex(_n, false);
}

/// @description 记录新创建的音符（撤销时标记为已删除）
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

/// @param _tbl 0 为 bpm_list，1 为 sc_list
function undo_tbl_set(_tbl, _ref) {
	if (!is_struct(_ref)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	array_push(_t.top, {k : 0, t : _tbl, ref : _ref, a : _ref.time, b : _ref.val});
}

function undo_tbl_add(_tbl, _ref) {
	if (!is_struct(_ref)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	array_push(_t.top, {k : 1, t : _tbl, ref : _ref});
}

function undo_tbl_del(_tbl, _ref, _idx) {
	if (!is_struct(_ref)) return;
	var _t = undo_scope();
	if (!is_struct(_t)) return;
	array_push(_t.top, {k : 2, t : _tbl, ref : _ref, idx : _idx});
}

/// @description 提交当前未完成的撤销记录（没有实际改动时直接丢弃）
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

/// @description 丢弃当前未提交的记录并还原它已做的修改（脚本出错回滚时使用）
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

function undo_refresh(_t) {
	chart_refresh(undo_txn_timing(_t));
}

/// @description 更新谱面缓存（撤销/重做与脚本执行结束后共用）
/// @param _timing 为 true 时一并重算时间相关缓存（BPM / SC / OFFSET / BEAT / ichi 变化时传 true）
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
