class_name NileLodRange
extends Node
## Draw range for a placed model (nile assembly, Oct 11, 2026): on start, every mesh under the parent is drawn only
## between `begin` and `end` metres from the camera (0 = no limit), optionally without casting shadows. Used for the
## near and far versions of the tombs, temples, the guardian and the gate (the far one takes over where the near
## one stops), for hero buildings and boats. Margins keep the swap from flickering.

@export var begin: float = 0.0
@export var end: float = 0.0
@export var cast_shadows: bool = true


func _ready() -> void:
	_apply(get_parent())


func _apply(n: Node) -> void:
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		g.visibility_range_begin = begin
		g.visibility_range_begin_margin = 6.0 if begin > 0.0 else 0.0
		if end > 0.0:
			g.visibility_range_end = end
			g.visibility_range_end_margin = 6.0
		if not cast_shadows:
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c: Node in n.get_children():
		_apply(c)
