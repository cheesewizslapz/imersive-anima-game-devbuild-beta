extends Node
## The save mirror (savemirror, Oct 12, 2026). Autoload "SaveMirror": after every save that reached the disk it copies
## the same files to a second folder that other tools can watch (Mother Sentinel never reads AppData). One way only:
## the game never reads from the mirror, user:// stays the single source of truth.
##  - SaveManager.slot_written(slot, path): copies <slot>.json and <slot>.png (the same relative place under the mirror).
##  - CharacterRoster.roster_written(path): copies characters/roster.json.
##  - Inventory.file_written(path): copies characters/inventory.json (v4.0).
##  - SaveManager.slot_deleting(slot, path): a deleted slot's mirror copy goes too, but only when it is still the
##    game's own copy (same bytes as the real file); a copy someone changed in the mirror is left alone (v4.0).
##  - .bak and .tmp files, settings and keybinds are never copied.
## The folder: the "mirror_folder" value of the [creator] section of settings.cfg, else C:/LocalStudio/GameSaves/ when
## C:/LocalStudio exists on Windows; with neither the mirror is off. The "save_mirror" setting (Settings > Interface,
## on by default) turns it off. The folder, its characters/ sub-folder and a README.txt (once) are made on first use.
## Copies go through the same safe write as the real files (temp file, read back, rename). A failed copy warns once
## per session and never blocks or fails the real save.

const STUDIO_DIR := "C:/LocalStudio/GameSaves/"
const README := "A copy of the game's saves for watching and backup. The game does not load from here.\n" \
	+ "Restoring by hand means copying a file back into the game's save folder (Settings > Interface > Open save folder shows where).\n" \
	+ "Slots (slot_1..slot_5, auto_1..auto_3, quick) are here as .json with their .png picture; characters/roster.json is the roster.\n"

signal mirrored(from_path: String, to_path: String)

## Tests point the mirror at a scratch folder with this.
var folder_override: String = ""
## build-1-40 A2: "profiles/<name>/" while the Campaign autoload's paths point at an adventure profile (its
## paths_profile), else "". The profile's saves, roster and inventory then never overwrite the mirror copies of the main
## ones (the mirror flattens by file name). Read-only: the mirror works it out itself, nothing sets it.
var subfolder: String:
	get:
		var c := get_node_or_null(^"/root/Campaign")
		var p := str(c.get("paths_profile")) if c and c.get("paths_profile") != null else ""
		return "profiles/%s/" % p if p != "" else ""
## A failed copy is reported once per session (warned); warnings_logged counts what was reported (tests read it).
var warned: bool = false
var warnings_logged: int = 0
## How many files were copied this session, and the last error text ("" = none).
var copies: int = 0
var last_error: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var sm := get_node_or_null(^"/root/SaveManager")
	if sm and sm.has_signal("slot_written"):
		sm.connect("slot_written", _on_slot_written)
	if sm and sm.has_signal("slot_deleting"):
		sm.connect("slot_deleting", _on_slot_deleting)
	var ros := get_node_or_null(^"/root/CharacterRoster")
	if ros and ros.has_signal("roster_written"):
		ros.connect("roster_written", _on_roster_written)
	var inv := get_node_or_null(^"/root/Inventory")
	if inv and inv.has_signal("file_written"):
		inv.connect("file_written", _on_roster_written)   # the same place: characters/<file>
	sync_all.call_deferred()   # at start: whatever the mirror lacks or holds an older copy of (e.g. files the id migration rewrote)


# --- where ----------------------------------------------------------------------------------------------------------

## The mirror folder with a trailing slash, "" when the mirror is off or has nowhere to go.
func mirror_dir() -> String:
	if not enabled():
		return ""
	var d := folder_override
	if d == "":
		var reg := get_node_or_null(^"/root/SettingsRegistry")
		if reg:
			d = str((reg.call("get_section", "creator") as Dictionary).get("mirror_folder", ""))
	if d == "":
		d = STUDIO_DIR if OS.get_name() == "Windows" and DirAccess.dir_exists_absolute("C:/LocalStudio") else ""
	if d != "" and not d.ends_with("/") and not d.ends_with("\\"):
		d += "/"
	if d != "" and subfolder != "":
		d = d.path_join(subfolder)   # build-1-40 A2: an adventure profile mirrors into its own subfolder
		if not d.ends_with("/"):
			d += "/"
	return d


func enabled() -> bool:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return reg == null or not bool(reg.call("has_setting", "save_mirror")) or bool(reg.call("get_value", "save_mirror"))


## The game's own save folder as a path the OS can open (Settings button).
func save_folder_os() -> String:
	var sm := get_node_or_null(^"/root/SaveManager")
	var d := str(sm.get("save_dir")) if sm else "user://saves/"
	return ProjectSettings.globalize_path(d)


func open_save_folder() -> void:
	var d := save_folder_os()
	DirAccess.make_dir_recursive_absolute(d)
	OS.shell_open(d)


## Opens the mirror folder (made first if it is on). Returns "" or why not.
func open_mirror_folder() -> String:
	var d := mirror_dir()
	if d == "":
		return "The save mirror is off: no folder (C:/LocalStudio is not here and no mirror folder is set)."
	_ensure_folder(d)
	OS.shell_open(ProjectSettings.globalize_path(d))
	return ""


# --- copying ------------------------------------------------------------------------------------------------------

## Copies the slots (.json and .png) and the roster that the mirror lacks or holds a different copy of. Returns how many
## files were copied. Runs once at start; a no-op when the mirror is off.
func sync_all() -> int:
	var d := mirror_dir()
	if d == "" or not _ensure_folder(d):
		return 0
	var before := copies
	var sm := get_node_or_null(^"/root/SaveManager")
	var dir := str(sm.get("save_dir")) if sm else ""
	if dir != "" and DirAccess.dir_exists_absolute(dir):
		for f: String in DirAccess.get_files_at(dir):
			if f.ends_with(".json") or f.ends_with(".png"):
				_copy_if_different(dir.path_join(f), d.path_join(f))
	for an: String in ["CharacterRoster", "Inventory"]:
		var n := get_node_or_null(NodePath("/root/" + an))
		if n and str(n.get("path")) != "" and FileAccess.file_exists(str(n.get("path"))):
			var rp := str(n.get("path"))
			_copy_if_different(rp, d.path_join("characters").path_join(rp.get_file()))
	return copies - before


func _copy_if_different(from: String, to: String) -> void:
	if FileAccess.file_exists(to) and FileAccess.get_file_as_bytes(to) == FileAccess.get_file_as_bytes(from):
		return
	copy_file(from, to)


func _on_slot_written(_slot: String, path: String) -> void:
	var d := mirror_dir()
	if d == "":
		return
	if not _ensure_folder(d):
		return
	# the slot's .json and its picture; a picture the save no longer has is removed from the mirror too
	var base := path.get_basename()
	copy_file(path, d.path_join(path.get_file()))
	var png := base + ".png"
	var dest_png := d.path_join(png.get_file())
	if FileAccess.file_exists(png):
		copy_file(png, dest_png)
	elif FileAccess.file_exists(dest_png):
		DirAccess.remove_absolute(dest_png)


## v4.0 (bugs40): a slot is being deleted: its mirror copies (.json and .png) go too when they are byte-for-byte the
## game's own files; anything else in the mirror is never touched. Removed is counted in `removed`.
var removed: int = 0


func _on_slot_deleting(_slot: String, path: String) -> void:
	var d := mirror_dir()
	if d == "":
		return
	for src: String in [path, path.get_basename() + ".png"]:
		var dest := d.path_join(src.get_file())
		if FileAccess.file_exists(dest) and FileAccess.file_exists(src) \
				and FileAccess.get_file_as_bytes(dest) == FileAccess.get_file_as_bytes(src):
			if DirAccess.remove_absolute(dest) == OK:
				removed += 1


func _on_roster_written(path: String) -> void:
	var d := mirror_dir()
	if d == "" or not _ensure_folder(d):
		return
	copy_file(path, d.path_join("characters").path_join(path.get_file()))


## Copies one file with the safe write. False (and one warning per session) when it could not be done.
func copy_file(from: String, to: String) -> bool:
	if not FileAccess.file_exists(from):
		return false
	var e := _write_copy(from, to)
	if e != OK:
		last_error = "error %d writing %s" % [e, to]
		if not warned:
			warned = true
			warnings_logged += 1
			push_warning("SaveMirror: could not copy to the mirror (%s); saves in the game folder are fine, and this is not shown again this session." % last_error)
		return false
	copies += 1
	mirrored.emit(from, to)
	return true


## temp file -> read back and compare -> rename into place, byte for byte (a picture is binary, so no text round trip).
func _write_copy(from: String, to: String) -> Error:
	var bytes := FileAccess.get_file_as_bytes(from)
	if bytes.is_empty() and FileAccess.get_open_error() != OK:
		return FileAccess.get_open_error()
	var dir := to.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		var me := DirAccess.make_dir_recursive_absolute(dir)
		if me != OK:
			return me
	var tmp := to + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_buffer(bytes)
	f.flush()
	f.close()
	if FileAccess.get_file_as_bytes(tmp) != bytes:
		DirAccess.remove_absolute(tmp)
		return ERR_FILE_CORRUPT
	if FileAccess.file_exists(to):
		DirAccess.remove_absolute(to)   # the mirror keeps no .bak: the real file's own .bak is the safety net
	return DirAccess.rename_absolute(tmp, to)


## Makes the folder, characters/ and the README (once). False when the folder cannot be made.
func _ensure_folder(d: String) -> bool:
	for sub: String in ["", "characters"]:
		var p := d.path_join(sub) if sub != "" else d
		if not DirAccess.dir_exists_absolute(p):
			var e := DirAccess.make_dir_recursive_absolute(p)
			if e != OK:
				last_error = "could not make %s (error %d)" % [p, e]
				if not warned:
					warned = true
					warnings_logged += 1
					push_warning("SaveMirror: %s; saves in the game folder are fine, and this is not shown again this session." % last_error)
				return false
	var rd := d.path_join("README.txt")
	if not FileAccess.file_exists(rd):
		var f := FileAccess.open(rd, FileAccess.WRITE)
		if f:
			f.store_string(README)
			f.close()
	return true
