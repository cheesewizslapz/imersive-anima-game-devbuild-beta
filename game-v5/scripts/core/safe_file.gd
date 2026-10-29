extends RefCounted
## Safe text files under user:// (menus_v1, Oct 11, 2026). Used by the settings registry (settings.cfg) and the
## save manager (saves/*.json). All static: preload the script and call it.
##  - write_atomic(): writes <path>.tmp, reads it back to check it, moves the old file to <path>.bak, then renames
##    the .tmp into place. A rename on one drive either fully happens or not at all, so a crash or a full disk
##    mid-write never leaves a half-written file, and the last good file is always kept as the .bak.
##    No rename ever lands on an existing file (the old .bak is removed first), so it behaves the same on Windows.
##  - read_text(): the main file if it passes the caller's check, else the .bak (the automatic fallback).
##  - parse_json(): JSON through a JSON instance (no error spam, no objects: only plain values come back).


## Writes text safely. Returns OK or the first error.
static func write_atomic(path: String, text: String) -> Error:
	var dir := path.get_base_dir()
	if dir != "" and not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(text)
	f.flush()
	f.close()
	# read it back before the good file is touched (a full disk shows up here)
	if FileAccess.get_file_as_string(tmp) != text:
		DirAccess.remove_absolute(tmp)
		return ERR_FILE_CORRUPT
	var bak := path + ".bak"
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		var e := DirAccess.rename_absolute(path, bak)
		if e != OK:
			DirAccess.remove_absolute(tmp)
			return e
	return DirAccess.rename_absolute(tmp, path)


## {"text": String, "from": "main" | "bak" | ""}. `check` gets the text and returns true when it is usable.
static func read_text(path: String, check: Callable = Callable()) -> Dictionary:
	for p: String in [path, path + ".bak"]:
		if not FileAccess.file_exists(p):
			continue
		var t := FileAccess.get_file_as_string(p)
		if check.is_valid() and not bool(check.call(t)):
			continue
		return {"text": t, "from": "main" if p == path else "bak"}
	return {"text": "", "from": ""}


## Parsed JSON, or null when the text is not valid JSON.
static func parse_json(text: String) -> Variant:
	var j := JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data


## Removes a file and its .bak / .tmp companions.
static func remove_all(path: String) -> void:
	for p: String in [path, path + ".bak", path + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
