function UiPromise() constructor {
	state = 0;
	value = undefined;
	error = undefined;
	reactions = [];

	Then = function(_ok=undefined, _err=undefined) {
		var _next = new UiPromise();
		array_push(reactions, { ok: _ok, err: _err, next: _next });
		if (state != 0) flush();
		return _next;
	};

	Catch = function(_err) {
		return Then(undefined, _err);
	};

	resolve = function(_v) {
		if (state != 0) return;
		if (is_struct(_v) && variable_struct_exists(_v, "Then") && is_callable(_v.Then)) {
			_v.Then(resolve, reject);
			return;
		}
		state = 1;
		value = _v;
		flush();
	};

	reject = function(_e) {
		if (state != 0) return;
		state = -1;
		error = _e;
		flush();
	};

	flush = function() {
		var _rs = reactions;
		reactions = [];
		for (var i = 0; i < array_length(_rs); i += 1) {
			var _r = _rs[i];
			var _fn = (state == 1) ? _r.ok : _r.err;
			if (!is_callable(_fn)) {
				if (state == 1) _r.next.resolve(value);
				else _r.next.reject(error);
				continue;
			}
			try {
				_r.next.resolve(_fn(state == 1 ? value : error));
			} catch (_e) {
				_r.next.reject(_e);
			}
		}
	};
}

function ui_promise_reject(_e) {
	var _p = new UiPromise();
	_p.reject(_e);
	return _p;
}
