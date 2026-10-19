extends RefCounted
## Small shared helpers of the ambient life (life_v3, Claude, Oct 11, 2026): model lookup and loading (first
## model of a list that exists, so new fauna_v3 models take over from stand-ins), clip playing, tints, fades.

static var _scenes: Dictionary = {}   # path -> PackedScene


## The first path in `models` that exists (new models first, stand-ins after). "" when none.
static func first_model(models: Array) -> String:
	for m: Variant in models:
		var p := str(m)
		if ResourceLoader.exists(p):
			return p
	return ""


static func instance_model(path: String) -> Node3D:
	if path == "":
		return null
	var ps: PackedScene = _scenes.get(path)
	if ps == null:
		ps = load(path) as PackedScene
		if ps == null:
			return null
		_scenes[path] = ps
	return ps.instantiate() as Node3D


static func find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var a := find_ap(c)
		if a:
			return a
	return null


## Plays the first clip of `names` the player has. loop = make it loop. Returns the clip played or "".
static func play(ap: AnimationPlayer, names: Array, loop: bool = true, blend: float = 0.25, random_start: bool = false) -> String:
	if ap == null:
		return ""
	for nm: Variant in names:
		var c := StringName(str(nm))
		if ap.has_animation(c):
			var a := ap.get_animation(c)
			if a:
				a.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
			if ap.current_animation != String(c) or not ap.is_playing():
				ap.play(c, blend)
			# Oct 14: per-clip playback speed (a creature whose walk was sped up plays its walk faster, no foot sliding)
			if ap.has_meta(&"anim_speeds"):
				ap.speed_scale = float((ap.get_meta(&"anim_speeds") as Dictionary).get(String(c), 1.0))
				if random_start and a:
					ap.seek(randf() * a.length, true)
			return String(c)
	return ""


## Every mesh under n draws `overlay` on top (a tint or a hit flash); null clears it.
static func set_overlay(n: Node, overlay: Material) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).material_overlay = overlay
	for c: Node in n.get_children():
		set_overlay(c, overlay)


static func no_shadow(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c: Node in n.get_children():
		no_shadow(c)


## A multiply tint (keeps the toon shading, shifts the colour).
static func tint_material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
	m.albedo_color = c
	return m


## A white additive flash for hits.
static func flash_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(0.9, 0.85, 0.8)
	return m


## Level of detail for a clip player (creature-behaviour fix, Oct 14, 2026): full = it plays by itself every frame;
## cheap = its owner advances it on its own lower beat (manual mode); neither = the pose holds.
static func set_lod_anim(ap: AnimationPlayer, full: bool, anim: bool) -> void:
	if ap == null:
		return
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE if full else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ap.active = full or anim


## Grows a node from nothing to `to_scale` over `seconds` (life fades in out of sight).
static func grow_in(n: Node3D, to_scale: float, seconds: float) -> void:
	n.scale = Vector3.ONE * maxf(to_scale * 0.02, 0.001)
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector3.ONE * to_scale, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Heading (rotation.y) for a model that faces +Z (Blender -Y) along dir.
static func yaw(dir: Vector3) -> float:
	return atan2(dir.x, dir.z)
