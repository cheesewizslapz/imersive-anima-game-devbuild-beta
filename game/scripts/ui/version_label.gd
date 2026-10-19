extends Label
## The version label (menus_v1, Oct 11, 2026): a small dim line in the bottom-right corner, "v3.1 dev · build
## 2026-10-12". The version is the first line of res://VERSION.txt; the build date is its second line if there is
## one ("build 2026-10-12"), else the date the file was last written. The pause menu shows the same text.
## Hidden with Settings > Interface > "Show the version label".

const PATH := "res://VERSION.txt"


static func version() -> String:
	if not FileAccess.file_exists(PATH):
		return "dev"
	var lines := FileAccess.get_file_as_string(PATH).strip_edges().split("\n")
	return lines[0].strip_edges() if lines.size() > 0 and lines[0].strip_edges() != "" else "dev"


static func build_date() -> String:
	if FileAccess.file_exists(PATH):
		var lines := FileAccess.get_file_as_string(PATH).strip_edges().split("\n")
		if lines.size() > 1 and lines[1].strip_edges() != "":
			return lines[1].strip_edges().trim_prefix("build").strip_edges()
		var t := FileAccess.get_modified_time(PATH)
		if t > 0:
			return Time.get_date_string_from_unix_time(t)
	return ""


static func text_line() -> String:
	var d := build_date()
	return "%s · build %s" % [version(), d] if d != "" else version()


func _ready() -> void:
	name = "VersionLabel"
	text = text_line()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 1.0
	anchor_right = 1.0
	anchor_top = 1.0
	anchor_bottom = 1.0
	offset_left = -420
	offset_right = -12
	offset_top = -26
	offset_bottom = -6
	horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_theme_font_size_override("font_size", 13)
	add_theme_color_override("font_color", Color(0.75, 0.85, 0.9, 0.55))
	add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	add_theme_constant_override("shadow_offset_x", 1)
	add_theme_constant_override("shadow_offset_y", 1)
	visible = bool(SettingsRegistry.get_value("show_version"))
	SettingsRegistry.setting_changed.connect(func(id: String, v: Variant) -> void:
		if id == "show_version":
			visible = bool(v))
