extends VBoxContainer
## Party frames (hud-build, Layout A, Oct 14, 2026): small unit frames stacked down the left side, one per party
## member id (party1, party2, party3). Each is the same unit frame as the player's, in its compact form.

const UnitFrame := preload("res://scripts/hud/widgets/unit_frame.gd")

var units: Array = ["party1", "party2", "party3"]


func setup(opts: Dictionary) -> void:
	units = opts.get("units", units)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 6)
	for u: Variant in units:
		var f: Control = UnitFrame.new()
		f.call("setup", {"unit": str(u), "compact": true})
		add_child(f)


func set_edit_preview(on: bool) -> void:
	for c: Node in get_children():
		c.call("set_edit_preview", on)
