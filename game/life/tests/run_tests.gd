extends SceneTree
## Headless test runner for the life systems (Claude, Oct 11, 2026).
##   godot --headless --path <project> --script res://life/tests/run_tests.gd
##   (add --debug to also catch GDScript warnings such as untyped declarations; add -- --quick to skip slow tests)
## Order: 1) start catching every engine error and warning, 2) compile every script under res://life,
## 3) run the tests in life_tests.gd, 4) print a summary and exit with 0 (all passed) or 1.
## This file only uses built-in classes on purpose, so the error catcher is running before any life script
## is compiled. If class names are not found, run `godot --headless --path <project> --import` once first.

const SUITE := "res://life/tests/life_tests.gd"


class Catcher extends Logger:
	var problems: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var kind := "WARNING" if error_type == ERROR_TYPE_WARNING else ("SCRIPT ERROR" if error_type == ERROR_TYPE_SCRIPT else "ERROR")
		var where := "%s:%d" % [file, line]
		var text := "%s %s %s %s" % [kind, where, code, rationale]
		# only our own code counts: engine noise from other folders is reported but does not fail the run
		if file.begins_with("res://life/") or code.contains("res://life/") or rationale.contains("res://life/") or error_type == ERROR_TYPE_SCRIPT:
			problems.append(text)

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var started := Time.get_ticks_msec()
	var scripts := _scripts_under("res://life")
	var compile_fail := PackedStringArray()
	for path: String in scripts:
		var s: Script = load(path)
		if s == null or not s.can_instantiate() and not path.ends_with("run_tests.gd"):
			compile_fail.append(path)
	print("LIFE compiled %d scripts, %d failed %s" % [scripts.size(), compile_fail.size(), compile_fail])
	var suite_script: GDScript = load(SUITE)
	if suite_script == null or not suite_script.can_instantiate():
		print("LIFE the test suite did not compile; RESULT FAIL")
		for p: String in catcher.problems:
			print("LIFE   ", p)
		quit(1)
		return
	var suite: Node = suite_script.new()
	suite.name = "LifeTests"
	root.add_child(suite)
	suite.set("quick", "--quick" in OS.get_cmdline_user_args())
	await suite.call("run_all")
	var results: Array = suite.get("results")
	var passed := 0
	print("")
	print("LIFE ---- results ----")
	for r: Dictionary in results:
		var ok: bool = r["ok"]
		if ok:
			passed += 1
		print("LIFE %s  %s  %s" % ["PASS" if ok else "FAIL", r["name"], r["note"]])
	var problems := catcher.problems
	print("LIFE script errors/warnings from res://life: %d" % problems.size())
	for p: String in problems:
		print("LIFE   ", p)
	var all_ok := passed == results.size() and problems.is_empty() and compile_fail.is_empty() and results.size() > 0
	print("LIFE %d/%d tests passed in %.1f s; scripts clean: %s; RESULT %s" % [passed, results.size(), (Time.get_ticks_msec() - started) / 1000.0, problems.is_empty(), "PASS" if all_ok else "FAIL"])
	suite.queue_free()
	await process_frame
	quit(0 if all_ok else 1)


func _scripts_under(dir_path: String) -> PackedStringArray:
	var out := PackedStringArray()
	var d := DirAccess.open(dir_path)
	if d == null:
		return out
	for f: String in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir_path.path_join(f))
	for sub: String in d.get_directories():
		out.append_array(_scripts_under(dir_path.path_join(sub)))
	return out
