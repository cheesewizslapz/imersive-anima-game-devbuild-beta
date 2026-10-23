extends SceneTree
## build-1-40 smoke job: every script under scripts/, life/, tests/, tools/ loads and can be instantiated.
## Prints COMPILE RESULT PASS|FAIL. Run through tests/run_suite.py (job "compile").
func _initialize() -> void:_run.call_deferred()
func _scripts_under(dir: String) -> PackedStringArray:
	var out := PackedStringArray()
	var d := DirAccess.open(dir)
	if d == null:return out
	for f: String in d.get_files():
		if f.ends_with(".gd"):out.append(dir.path_join(f))
	for sub: String in d.get_directories():
		if sub.begins_with("."):continue
		out.append_array(_scripts_under(dir.path_join(sub)))
	return out
func _run() -> void:
	var fails := PackedStringArray()
	var n := 0
	for d: String in ["res://scripts", "res://life", "res://tests", "res://tools"]:
		for path: String in _scripts_under(d):
			n += 1
			var s: Script = load(path)
			if s == null or not s.can_instantiate():fails.append(path)
	print("COMPILE scripts=", n, " failed=", fails.size(), " ", fails)
	print("COMPILE RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
