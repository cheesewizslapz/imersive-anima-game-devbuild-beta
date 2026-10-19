extends Node3D
## The playable character's body (avatar helper, Oct 11, 2026). Lives in the Player's `avatar_slot`.
## Built from a character record (res://data/characters/<id>.json): the model (or the tinted stand-in body when
## the model is not there yet), the shared UAL animation library (retargeted onto every character's skeleton),
## weapons on the hand bones, spring bones on tail_* / cloth_* chains and the aura.
## The animation brain is a small code state machine on an AnimationPlayer:
##   idle / walk / jog / sprint chosen by speed (playback matched to the stride), jump start -> loop -> land,
##   fall, fly (a calm idle while god mode flies), and one-shot actions (attacks, roll, hits, knockdown) that
##   the combat node starts with play_action().
## The Player calls set_motion(local_velocity_xz, on_floor, delta) every physics frame.

signal footstep(strength: float)

const LIBS: Dictionary = {"ual1": "res://assets/characters/ual/ual1_lib.res", "ual2": "res://assets/characters/ual/ual2_lib.res"}
const AVATAR_LAYER := 2
const TOON := "res://look/anima_toon/toon_default.tres"

var record: Dictionary = {}
var model: Node3D
var skeleton: Skeleton3D
var anim: AnimationPlayer
var using_standin: bool = false
var _gear_hands: Dictionary = {}   ## Oct 15: sides holding a gear weapon (no guard stance then)
var weapons: Array[Node3D] = []      ## one grip node per weapon (child of a BoneAttachment3D)
var weapon_trails: Array = []        ## per weapon: [base, tip] in the weapon's own space (for the trail)
var springs: SpringBoneSimulator3D
## Brain state: idle, walk, jog, sprint, jump_start, jump, fall, land, fly, action
var state: String = "idle"
var states_seen: Dictionary = {}
var action_clip: String = ""
var speed_now: float = 0.0
var _clip_of: Dictionary = {}        ## "Idle" -> "ual1/Idle"
var _action_left: float = 0.0
var _hold_at: float = -1.0
var _action_speed := 1.0
var _land_left: float = 0.0
var _air_time: float = 0.0
var _jump_left: float = 0.0
var _last_phase: float = 0.0
var _aura: Node3D
var _aura_left: float = 0.0
var _player: CharacterBody3D
## Oct 15 (world-build): the swords on the back. record "stow" = {"bone": "UpperChest", "after": s, "xform":
## {"<weapon name>": [basis x, basis y, basis z, origin] (12 numbers, bone space)}}. set_stowed() moves each grip
## between its hand and the back; record "grip_sets" holds other hand grips a move can switch to (set_grip_set).
var stowed: bool = false
var _stow_att: BoneAttachment3D


func build(rec: Dictionary) -> void:
	record = rec
	name = "avatar_" + str(rec.get("id", "x"))
	var path := str(rec.get("model", ""))
	var s := float(rec.get("scale", 1.0))
	var tint: Array = []
	var accent: Array = []
	using_standin = path == "" or not ResourceLoader.exists(path)
	if using_standin:
		var sd: Dictionary = rec.get("standin", {})
		path = str(sd.get("model", "res://assets/characters/standin/standin_body.glb"))
		s = float(sd.get("scale", 1.0))
		tint = sd.get("tint", [])
		accent = sd.get("accent", [])
	var ps: PackedScene = load(path)
	model = ps.instantiate() as Node3D
	model.name = "model"
	model.rotation.y = PI   # the models face +Z (glTF); the Player walks toward -Z
	model.scale = Vector3.ONE * s
	add_child(model)
	for hm: Variant in rec.get("hide_meshes", []):   # Oct 15 overnight: parts a body's record turns off (broken in the file)
		for hn: Node in model.find_children(str(hm), "MeshInstance3D", true, false):
			(hn as MeshInstance3D).visible = false
	var found := model.find_children("*", "Skeleton3D", true, false)
	skeleton = found[0] as Skeleton3D if not found.is_empty() else null
	_part_files(rec)
	var own := AnimationLibrary.new()   # Oct 15: clips the record asks for from the model's own file (own_clips)
	var own_map: Dictionary = rec.get("own_clips", {})
	for ap: Node in model.find_children("*", "AnimationPlayer", true, false):
		for nm: String in own_map:
			var src := str(own_map[nm])
			if (ap as AnimationPlayer).has_animation(src) and not own.has_animation(src):
				own.add_animation(StringName(src), (ap as AnimationPlayer).get_animation(src))
		ap.queue_free()   # the model's own clips (if any): the shared library drives it
	# Oct 15 overnight: extra clip files for this body (animation-only GLBs, so a new move never needs the model
	# re-exported). "anim_files": [{"file": res path, "clips": {our name: clip name in that file}, "loop": [our names]}]
	var extra_map: Dictionary = {}
	for af: Variant in rec.get("anim_files", []):
		if not (af is Dictionary) or not ResourceLoader.exists(str(af.get("file", ""))):
			continue
		var inst := (load(str(af["file"])) as PackedScene).instantiate()
		var loops: Array = af.get("loop", [])
		for ap2: Node in inst.find_children("*", "AnimationPlayer", true, false):
			var cl: Dictionary = af.get("clips", {})
			for nm: String in cl:
				var src2 := str(cl[nm])
				var key := "x_" + nm
				if (ap2 as AnimationPlayer).has_animation(src2) and not own.has_animation(key):
					var a2: Animation = (ap2 as AnimationPlayer).get_animation(src2).duplicate()
					a2.loop_mode = Animation.LOOP_LINEAR if loops.has(nm) else Animation.LOOP_NONE
					own.add_animation(StringName(key), a2)
					extra_map[nm] = key
		inst.free()
	anim = AnimationPlayer.new()
	anim.name = "anim"
	model.add_child(anim)
	anim.root_node = anim.get_path_to(model)
	for k: String in LIBS:
		var lib: AnimationLibrary = load(LIBS[k])
		if lib == null:
			continue
		anim.add_animation_library(StringName(k), lib)
		for an: StringName in lib.get_animation_list():
			if not _clip_of.has(str(an)):
				_clip_of[str(an)] = "%s/%s" % [k, an]
	if not own.get_animation_list().is_empty():
		anim.add_animation_library(&"own", own)
		for nm: String in own_map:
			if own.has_animation(str(own_map[nm])):
				_clip_of[nm] = "own/" + str(own_map[nm])
		for nm: String in extra_map:
			_clip_of[nm] = "own/" + str(extra_map[nm])
	if not tint.is_empty():
		_tint(model, Color(tint[0], tint[1], tint[2]), Color(accent[0], accent[1], accent[2]) if accent.size() >= 3 else Color.WHITE)
	_weapons(s)
	_springs()
	if bool(rec.get("head_look", true)) and skeleton:   # Oct 15 overnight: the head turns toward a nearby target
		var hl := Node3D.new()
		hl.set_script(load("res://scripts/avatar/head_look.gd"))
		hl.name = "head_look_target"
		add_child(hl)
		if not bool(hl.call("setup", skeleton, self, "Head")):
			hl.queue_free()
	_layers(self)
	_play_loop("Idle", 0.0, 1.0)
	_player = _find_player()


## Oct 15 overnight: replacement parts from small skinned files (same skeleton, bound by bone name), for pieces the
## main model file got wrong. "part_files": [{"file": res path, "meshes": [mesh names]}]. Each part takes the material
## of the model's own piece of the same name (kept hidden through "hide_meshes").
func _part_files(rec: Dictionary) -> void:
	if skeleton == null:
		return
	for pf: Variant in rec.get("part_files", []):
		if not (pf is Dictionary) or not ResourceLoader.exists(str(pf.get("file", ""))):
			continue
		var inst := (load(str(pf["file"])) as PackedScene).instantiate()
		for nm: Variant in pf.get("meshes", []):
			var src := inst.find_child(str(nm), true, false) as MeshInstance3D
			if src == null or src.mesh == null:
				continue
			var mi := MeshInstance3D.new()
			mi.name = str(nm) + "_part"
			mi.mesh = src.mesh
			mi.skin = src.skin
			skeleton.add_child(mi)
			mi.transform = src.transform
			mi.skeleton = mi.get_path_to(skeleton)
			var orig := model.find_child(str(nm), true, false) as MeshInstance3D
			if orig and orig.mesh:
				var m0 := orig.get_active_material(0)
				for si: int in mi.mesh.get_surface_count():
					mi.set_surface_override_material(si, m0)
		inst.free()


func _find_player() -> CharacterBody3D:
	var n: Node = get_parent()
	while n and not (n is CharacterBody3D):
		n = n.get_parent()
	return n as CharacterBody3D


## Stand-in only: skin gets the character's colour, eyebrows/hair the accent colour.
func _tint(root: Node, skin: Color, accent: Color) -> void:
	for mi: Node in root.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i: int in m.mesh.get_surface_count():
			var mat := m.get_active_material(i)
			if mat == null:
				continue
			var mname := (str(mat.resource_name) + " " + str(m.mesh.surface_get_name(i))).to_lower()
			var col := skin if mname.contains("skin") or mname.contains("superhero") else (accent if mname.contains("brow") or mname.contains("hair") else Color(-1, 0, 0))
			if col.r < 0.0:
				continue
			var d := mat.duplicate() as Material
			if d is ShaderMaterial:
				(d as ShaderMaterial).set_shader_parameter("albedo", col)
			elif d is BaseMaterial3D:
				(d as BaseMaterial3D).albedo_color = col
			m.set_surface_override_material(i, d)


func _layers(root: Node) -> void:
	for v: Node in root.find_children("*", "VisualInstance3D", true, false):
		(v as VisualInstance3D).layers = 1 << (AVATAR_LAYER - 1)
		if v is GeometryInstance3D:
			(v as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED


## Weapons on hand bones. Offsets and sizes are world metres whatever the model's scale.
func _weapons(model_scale: float) -> void:
	weapons.clear()
	weapon_trails.clear()
	if skeleton == null:
		return
	for w: Dictionary in record.get("weapons", []):
		_attach_weapon(w, model_scale)


## charscreen (Oct 12): the hand bone by name on any rig: the record's name, then the humanoid profile name the
## importer retargets to (old rigs and the new 65-bone rigs alike), then the source rig's own names.
const HAND_BONES: Dictionary = {
	"right": ["RightHand", "hand_r", "Hand_R", "hand.R", "right_hand", "mixamorig:RightHand", "right_weapon"],
	"left": ["LeftHand", "hand_l", "Hand_L", "hand.L", "left_hand", "mixamorig:LeftHand", "left_weapon"],
}


static func hand_side(bone: String) -> String:
	var b := bone.to_lower()
	return "left" if b.begins_with("left") or b.ends_with("_l") or b.ends_with(".l") else "right"


func find_hand_bone(wanted: String) -> String:
	if skeleton == null:
		return ""
	if wanted != "" and skeleton.find_bone(wanted) >= 0:
		return wanted
	for n: String in HAND_BONES[hand_side(wanted)]:
		if skeleton.find_bone(n) >= 0:
			return n
	return ""


## One weapon on its hand bone (a grip node under a BoneAttachment3D); returns the grip or null.
func _attach_weapon(w: Dictionary, model_scale: float) -> Node3D:
	var bone := find_hand_bone(str(w.get("hand", "RightHand")))
	if bone == "":
		return null
	var att := BoneAttachment3D.new()
	att.name = "hold_" + str(w.get("name", bone))
	att.bone_name = bone
	att.set_meta(&"hand", hand_side(bone))
	skeleton.add_child(att)
	var grip := Node3D.new()
	grip.name = "grip"
	var off: Array = w.get("offset", [0, 0, 0])
	var rot: Array = w.get("rotation", [0, 0, 0])
	grip.position = Vector3(off[0], off[1], off[2]) / model_scale
	grip.rotation_degrees = Vector3(rot[0], rot[1], rot[2])
	grip.scale = Vector3.ONE * float(w.get("scale", 1.0)) / model_scale
	if (w.get("xform", []) as Array).size() == 12:   # Oct 15: a full grip in bone space (overrides offset / rotation)
		grip.transform = xform_of(w["xform"])
	grip.set_meta(&"weapon", str(w.get("name", "")))
	grip.set_meta(&"base_xf", grip.transform)
	att.add_child(grip)
	var file := str(w.get("file", ""))
	if file != "" and ResourceLoader.exists(file):
		var winst := (load(file) as PackedScene).instantiate()
		grip.add_child(winst)
		_add_pommel_sway(winst)
	else:
		grip.add_child(_standin_weapon(w))
	weapons.append(grip)
	var trail_d: Dictionary = w.get("trail", {})
	var l := float(w.get("standin_length", 1.0))
	var tb: Array = trail_d.get("base", [0, l * 0.4, 0])
	var tt: Array = trail_d.get("tip", [0, l * 0.85, 0])
	weapon_trails.append([Vector3(tb[0], tb[1], tb[2]), Vector3(tt[0], tt[1], tt[2])])
	if is_inside_tree():
		_layers(att)
	return grip


## charscreen (Oct 12): swaps what one hand ("right" / "left") holds. w = a weapon like the record's entries;
## {} puts back the body's own weapon for that hand (if it has one). The combat trail reads `weapons`, so it follows.
func set_hand_weapon(side: String, w: Dictionary) -> Node3D:
	if skeleton == null:
		return null
	set_grip_set("")
	set_stowed(false)   # Oct 15: the grips must be back on their hands before a hand is rebuilt
	for i: int in range(weapons.size() - 1, -1, -1):
		var att := weapons[i].get_parent()
		if att and str(att.get_meta(&"hand", "")) == side:
			weapons.remove_at(i)
			weapon_trails.remove_at(i)
			att.get_parent().remove_child(att)
			att.queue_free()
	var s := model.scale.x if model else 1.0
	if w.is_empty():
		_gear_hands.erase(side)
	else:
		_gear_hands[side] = true
	if not w.is_empty():
		var ww := w.duplicate()
		ww["hand"] = "RightHand" if side == "right" else "LeftHand"
		return _attach_weapon(ww, s)
	var got: Node3D = null
	for rw: Dictionary in record.get("weapons", []):
		if hand_side(str(rw.get("hand", "RightHand"))) == side:
			got = _attach_weapon(rw, s)
	return got


## Oct 15: 12 numbers (basis x, y, z columns, then origin) to a transform.
static func xform_of(a: Array) -> Transform3D:
	return Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]))


## Oct 15: true when the record says where its weapons rest on the body.
func can_stow() -> bool:
	return skeleton != null and not (record.get("stow", {}) as Dictionary).is_empty()


## Oct 15: weapons onto the back (true) or back into the hands (false). Weapons the record has no stow spot for stay put.
func set_stowed(on: bool) -> void:
	if on == stowed or not can_stow():
		return
	var st: Dictionary = record["stow"]
	if on and (_stow_att == null or not is_instance_valid(_stow_att)):
		var bone := str(st.get("bone", "UpperChest"))
		if skeleton.find_bone(bone) < 0:
			return
		_stow_att = BoneAttachment3D.new()
		_stow_att.name = "stow"
		_stow_att.bone_name = bone
		skeleton.add_child(_stow_att)
		_layers(_stow_att)
	var xfs: Dictionary = st.get("xform", {})
	for g: Node3D in weapons:
		if on:
			var wn := str(g.get_meta(&"weapon", ""))
			if not xfs.has(wn):
				continue
			g.set_meta(&"hand_att", g.get_parent())
			g.set_meta(&"hand_xf", g.transform)
			g.reparent(_stow_att, false)
			g.transform = xform_of(xfs[wn])
		elif g.has_meta(&"hand_att"):
			var ha: Node = g.get_meta(&"hand_att")
			if is_instance_valid(ha):
				g.reparent(ha, false)
				g.transform = g.get_meta(&"hand_xf")
			g.remove_meta(&"hand_att")
	stowed = on


## Oct 15: switch the hand grips to a named set from record "grip_sets" ("" = each weapon's own grip).
func set_grip_set(grip_set_name: String) -> void:
	var xfs: Dictionary = (record.get("grip_sets", {}) as Dictionary).get(grip_set_name, {})
	for g: Node3D in weapons:
		if _stow_att and g.get_parent() == _stow_att:
			continue
		var wn := str(g.get_meta(&"weapon", ""))
		g.transform = xform_of(xfs[wn]) if xfs.has(wn) else (g.get_meta(&"base_xf", g.transform) as Transform3D)


## A simple weapon until the armoury's file exists: a dark handle along +Y and a head (blade toward +Z).
func _standin_weapon(w: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "standin_" + str(w.get("name", "weapon"))
	var length := float(w.get("standin_length", 0.9))
	var c: Array = w.get("colour", [0.9, 0.9, 0.85])
	var head_size: Array = w.get("standin_head", [length * 0.05, length * 0.36, length * 0.42])
	var base: ShaderMaterial = load(TOON)
	var parts: Array = [
		[CylinderMesh.new(), Vector3(0, length * 0.35, 0), Vector3(length * 0.025, length * 0.9, 0), Color(0.16, 0.12, 0.1)],
		[BoxMesh.new(), Vector3(0, length * 0.8, head_size[2] * 0.3), Vector3(head_size[0], head_size[1], head_size[2]), Color(c[0], c[1], c[2])],
		[SphereMesh.new(), Vector3(0, length * 0.8, 0), Vector3(length * 0.05, 0, 0), Color(0.95, 0.75, 0.25)],
	]
	for p: Array in parts:
		var mi := MeshInstance3D.new()
		var mesh: PrimitiveMesh = p[0]
		var sz: Vector3 = p[2]
		if mesh is CylinderMesh:
			(mesh as CylinderMesh).top_radius = sz.x
			(mesh as CylinderMesh).bottom_radius = sz.x
			(mesh as CylinderMesh).height = sz.y
		elif mesh is BoxMesh:
			(mesh as BoxMesh).size = sz
		elif mesh is SphereMesh:
			(mesh as SphereMesh).radius = sz.x
			(mesh as SphereMesh).height = sz.x * 2.0
		mi.mesh = mesh
		mi.position = p[1]
		var mat: ShaderMaterial = base.duplicate()
		mat.set_shader_parameter("albedo", p[3])
		mi.material_override = mat
		root.add_child(mi)
	return root


## Spring bones on every tail_NN and cloth_<part>_NN chain the skeleton has.
func _springs() -> void:
	if skeleton == null:
		return
	var chains: Dictionary = {}
	for i: int in skeleton.get_bone_count():
		var bn := skeleton.get_bone_name(i)
		if bn.begins_with("tail_") or bn.begins_with("cloth_"):
			var key := bn.substr(0, bn.rfind("_"))
			if not chains.has(key):
				chains[key] = []
			(chains[key] as Array).append(bn)
	if chains.is_empty():
		return
	springs = SpringBoneSimulator3D.new()
	springs.name = "springs"
	skeleton.add_child(springs)
	springs.setting_count = chains.size()
	var i := 0
	for key: String in chains:
		var bones: Array = chains[key]
		bones.sort()
		springs.set_root_bone_name(i, bones[0])
		springs.set_end_bone_name(i, bones[bones.size() - 1])
		springs.set_stiffness(i, 1.2 if key == "tail" else 0.6)
		springs.set_drag(i, 0.5)
		springs.set_gravity(i, 0.4 if key == "tail" else 1.0)
		i += 1


func has_clip(clip: String) -> bool:
	return _clip_of.has(clip)


func clip_length(clip: String) -> float:
	if not _clip_of.has(clip):
		return 0.0
	return anim.get_animation(StringName(_clip_of[clip])).length


func _play_loop(clip: String, blend: float, speed: float) -> void:
	if not _clip_of.has(clip):
		return
	var full: String = _clip_of[clip]
	if anim.current_animation != full:
		anim.play(StringName(full), blend)
	anim.speed_scale = speed


## One-shot: plays `clip` at `speed` for `seconds` (0 = the clip's own length at that speed). hold_at >= 0
## freezes the clip at that time (guard).
func play_action(clip: String, speed: float = 1.0, seconds: float = 0.0, blend: float = 0.08, hold_at: float = -1.0) -> void:
	if not _clip_of.has(clip):
		return
	state = "action"
	states_seen["action"] = true
	action_clip = clip
	anim.play(StringName(_clip_of[clip]), blend)
	# Restart the clip on the next animation tick so the blend keeps the outgoing
	# skeleton pose; an immediate seek used to snap the arms to frame zero.
	anim.seek(0.0, false)
	anim.speed_scale = speed
	_action_speed = speed
	_hold_at = hold_at
	_action_left = seconds if seconds > 0.0 else clip_length(clip) / maxf(speed, 0.01)
	if hold_at >= 0.0:
		_action_left = 1e9


## Oct 15 (build lead): the double jump: the jump-start clip again from partway in (a ninja jump when the
## library has one), so the second jump reads as a fresh push off the air.
func on_air_jump() -> void:
	if _action_left > 0.0 or anim == null:
		return
	_set_state("jump_start")
	_jump_left = 0.3
	var c := str(_clip_of.get("NinjaJump_Start", _clip_of.get("Jump_Start", "")))
	if c != "":
		anim.play(StringName(c), 0.05)
		anim.seek(0.1, true)
		anim.speed_scale = 1.5


func stop_action() -> void:
	_action_left = 0.0
	_hold_at = -1.0
	action_clip = ""
	if state == "action":
		state = "idle"
		_play_loop("Idle", 0.2, float(record.get("anim_speed", 1.0)))


func in_action() -> bool:
	return _action_left > 0.0


func set_tree_climbing(on: bool, moving: bool, delta: float) -> void:
	if not on:
		if state == "climb":
			_set_state("idle")
			_play_loop("Idle", 0.2, 1.0)
		return
	if state != "climb":
		stop_action()
		set_stowed(true)
		_set_state("climb")
		if not _clip_of.has("TreeClimb") and _clip_of.has("ClimbUp_1m"):
			var source := anim.get_animation(_clip_of["ClimbUp_1m"])
			var clip := source.duplicate() as Animation
			clip.loop_mode = Animation.LOOP_LINEAR
			# Physics moves the player. Remove the ledge clip's accumulated root
			# translation so the visual body stays with its collision capsule.
			for track in clip.get_track_count():
				if clip.track_get_type(track) != Animation.TYPE_POSITION_3D: continue
				var path := str(clip.track_get_path(track)).to_lower()
				if not path.ends_with(":hips") and not path.ends_with(":root"): continue
				var count := clip.track_get_key_count(track)
				if count < 2: continue
				var first: Vector3 = clip.track_get_key_value(track, 0)
				var last: Vector3 = clip.track_get_key_value(track, count - 1)
				for key in count:
					var value: Vector3 = clip.track_get_key_value(track, key)
					var fraction := clip.track_get_key_time(track, key) / maxf(clip.length, 0.001)
					clip.track_set_key_value(track, key, value - (last - first) * fraction)
			var lib := AnimationLibrary.new()
			lib.add_animation("climb", clip)
			anim.add_animation_library("tree", lib)
			_clip_of["TreeClimb"] = "tree/climb"
	_play_loop("TreeClimb" if _clip_of.has("TreeClimb") else "Idle", 0.18, 0.9 if moving else 0.0)
	_tick(delta)


func set_motion(local_vel: Vector2, on_floor: bool, delta: float) -> void:
	speed_now = local_vel.length()
	var vy := _player.velocity.y if _player else 0.0
	if _flying():
		return
	_tick(delta)
	if _action_left > 0.0:
		_action_left -= delta
		if _hold_at >= 0.0:
			var remaining := _hold_at - anim.current_animation_position
			if remaining <= 0.001:
				anim.seek(_hold_at, false)
				anim.speed_scale = 0.0
			else:
				anim.speed_scale = _action_speed * clampf(remaining / 0.10, 0.08, 1.0)
		if _action_left <= 0.0:
			stop_action()
		return
	var asp := float(record.get("anim_speed", 1.0))
	if not on_floor:
		_air_time += delta
		if state != "jump_start" and state != "jump" and state != "fall" and vy > 1.0:
			_set_state("jump_start")
			_jump_left = 0.35
			anim.play(StringName(_clip_of.get("Jump_Start", "")), 0.08)
			anim.seek(0.35, true)
			anim.speed_scale = 1.6
		elif state == "jump_start":
			_jump_left -= delta
			if _jump_left <= 0.0:
				_set_state("jump")
				_play_loop("Jump", 0.2, asp)
		elif state != "jump" and state != "fall" and _air_time > 0.25:
			_set_state("fall")
			_play_loop("Jump", 0.25, asp * 0.8)
		return
	if state == "jump" or state == "fall" or state == "jump_start":
		_air_time = 0.0
		_set_state("land")
		_land_left = 0.28
		anim.play(StringName(_clip_of.get("Jump_Land", "")), 0.06)
		anim.seek(0.15, true)
		anim.speed_scale = 1.4
		footstep.emit(1.0)
		return
	_air_time = 0.0
	if state == "land":
		_land_left -= delta
		if _land_left > 0.0 and speed_now < 2.0:
			return
	var sp: Dictionary = record.get("speeds", {})
	var stride: Dictionary = record.get("anim_stride", {})
	var walk := float(sp.get("walk", 4.2))
	var run := float(sp.get("run", 6.5))
	var sprint := float(sp.get("sprint", 9.0))
	var clip := "Idle"
	if not stowed and can_stow() and _gear_hands.is_empty() and _clip_of.has("combat_idle"):   # Oct 15 overnight: blades out -> his guard stance
		# Standing idle can retain the relaxed library motion. Explicit guard
		# actions and the authored combat clips remain available independently.
		var armed_idle := str(record.get("armed_idle", "combat_idle"))
		clip = armed_idle if _clip_of.has(armed_idle) else "Idle"
	var st := "idle"
	var key := ""
	if speed_now > 0.35 * walk:
		if speed_now < (walk + run) * 0.5:
			clip = "Walk"; st = "walk"; key = "walk"
		elif speed_now < (run + sprint) * 0.5:
			clip = "Jog_Fwd"; st = "jog"; key = "jog"
		else:
			clip = "Sprint"; st = "sprint"; key = "sprint"
	_set_state(st)
	_sprint_embers(st == "sprint")
	var rate := asp
	if key != "":
		rate = clampf(speed_now / maxf(float(stride.get(key, 2.0)), 0.1), 0.55, 1.6)
	_play_loop(clip, 0.22, rate)
	if key != "":
		var len_ := maxf(anim.current_animation_length, 0.01)
		var ph := fmod(anim.current_animation_position / len_, 1.0)
		if (_last_phase < 0.5 and ph >= 0.5) or ph < _last_phase:
			footstep.emit(clampf(speed_now / maxf(run, 0.1), 0.4, 1.3))
		_last_phase = ph


## God mode pauses the Player's physics (so set_motion stops coming): hold a calm idle while it flies.
func _physics_process(delta: float) -> void:
	if _flying():
		if state != "fly":
			_action_left = 0.0
			_hold_at = -1.0
			_set_state("fly")
			_play_loop("Idle", 0.3, 0.6)
		_tick(delta)
	elif state == "fly":
		_set_state("idle")


func _flying() -> bool:
	var god: Node = _player.get_node_or_null(^"god_mode") if _player else null
	return god != null and bool(god.get("flying"))


## Oct 15 overnight: a fire body kicks up embers from its feet while it sprints.
const _FLAME_FX := preload("res://scripts/combat/flame_fx.gd")
var _embers: CPUParticles3D = null

func _sprint_embers(on: bool) -> void:
	if str(record.get("element", "")) != "fire":
		return
	if _embers == null:
		if not on:
			return
		_embers = _FLAME_FX._embers(26, 0.7, 35.0, 1.6, Vector3(0.25, 0.05, 0.25))
		_embers.name = "sprint_embers"
		_embers.one_shot = false
		_embers.explosiveness = 0.0
		_embers.position = Vector3(0, 0.08, 0)
		add_child(_embers)
	_embers.emitting = on


func _set_state(s: String) -> void:
	state = s
	states_seen[s] = true


func _tick(delta: float) -> void:
	if _aura_left > 0.0:
		_aura_left -= delta
		if _aura and is_instance_valid(_aura):
			if _aura.has_meta(&"fallback"):
				var k := clampf(_aura_left / maxf(float(_aura.get_meta(&"fallback")), 0.01), 0.0, 1.0)
				_aura.scale = Vector3.ONE * (1.25 - 0.25 * k)
				_aura.rotate_y(delta * 2.0)
		if _aura_left <= 0.0:
			stop_aura()


## The character's aura for `seconds`: the armoury's scene when it exists, otherwise a glowing ground ring.
func play_aura(seconds: float) -> void:
	stop_aura()
	var a: Dictionary = record.get("aura", {})
	var path := str(a.get("scene", ""))
	if path != "" and ResourceLoader.exists(path):
		_aura = (load(path) as PackedScene).instantiate() as Node3D
		var bolt: Array = a.get("bolt", [])
		if bolt.size() >= 6 and _aura.has_method("set_bolt_colours"):   # Oct 15: [body rgb, core rgb]
			_aura.call("set_bolt_colours", Color(bolt[0], bolt[1], bolt[2]), Color(bolt[3], bolt[4], bolt[5]))
		add_child(_aura)
		if _aura.has_method("set_strength"):
			_aura.call("set_strength", 1.0)
		if _aura.has_method("play"):
			_aura.call("play")
	else:
		_aura = _fallback_aura(a, seconds)
		add_child(_aura)
	_layers(_aura)
	_aura_left = seconds


func stop_aura() -> void:
	if _aura and is_instance_valid(_aura):
		if _aura.has_method("stop"):
			_aura.call("stop")
		_aura.queue_free()
	_aura = null
	_aura_left = 0.0


func aura_active() -> bool:
	return _aura != null and is_instance_valid(_aura)


func _fallback_aura(a: Dictionary, seconds: float) -> Node3D:
	var root := Node3D.new()
	root.name = "aura_fallback"
	root.set_meta(&"fallback", seconds)
	var r := float(a.get("radius", 1.6))
	var c: Array = a.get("colour", [1, 0.8, 0.3])
	var c2: Array = a.get("spark", [0.3, 0.9, 1])
	var col := Color(c[0], c[1], c[2])
	var col2 := Color(c2[0], c2[1], c2[2])
	for i: int in 2:
		var ring := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = r * (0.9 if i == 0 else 0.55)
		t.outer_radius = r * (1.0 if i == 0 else 0.6)
		t.rings = 48
		ring.mesh = t
		ring.position.y = 0.05 + i * r * 0.15
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = col if i == 0 else col2
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = 3.0
		ring.material_override = m
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(ring)
	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = 2.0
	light.omni_range = r * 3.0
	light.position.y = r * 0.5
	root.add_child(light)
	return root


## World positions of a weapon's trail points (the armoury's weapons.json, in the weapon's own space).
func weapon_tip(i: int) -> Vector3:
	if i < 0 or i >= weapons.size():
		return global_position
	return weapons[i].global_transform * (weapon_trails[i][1] as Vector3)


func weapon_base(i: int) -> Vector3:
	if i < 0 or i >= weapons.size():
		return global_position
	return weapons[i].global_transform * (weapon_trails[i][0] as Vector3)


## Oct 15 (build lead): the sword's pommel chain, knot and tassel swing on a pivot at the top of the chain
## (scripts/combat/pommel_sway.gd). Works on any weapon file whose pieces end in _chain / _tassel_cords / _tassel_knot.
func _add_pommel_sway(root: Node) -> void:
	var parts: Array[MeshInstance3D] = []
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var nm := str(n.name)
		if nm.ends_with("_chain") or nm.ends_with("_tassel_cords") or nm.ends_with("_tassel_knot"):
			parts.append(n as MeshInstance3D)
	if parts.is_empty():
		return
	var host := parts[0].get_parent() as Node3D
	var top := -1e9
	var cx := 0.0
	var cz := 0.0
	for m: MeshInstance3D in parts:
		if m.get_parent() != host or m.mesh == null:
			return
		var bb := m.transform * m.mesh.get_aabb()
		if bb.end.y > top:
			top = bb.end.y
			cx = bb.get_center().x
			cz = bb.get_center().z
	var pivot := Node3D.new()
	pivot.name = "pommel_sway"
	pivot.set_script(load("res://scripts/combat/pommel_sway.gd"))
	pivot.position = Vector3(cx, top, cz)
	host.add_child(pivot)
	for m: MeshInstance3D in parts:
		var t := m.transform
		host.remove_child(m)
		pivot.add_child(m)
		t.origin -= pivot.position
		m.transform = t
