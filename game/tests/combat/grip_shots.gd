extends Node3D
## Grip shots (build lead, Oct 15 overnight): Warrior Orange's right fist in a closed-hand frame of his own X-slash
## clip, holding his katana (the reference) and then gear items, two angles each. Also prints each weapon's shape box
## in its grip space (GS lines) so the handle conventions can be compared. Writes captures/grip_shots/.
const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/grip_shots"
const Gear := preload("res://scripts/character/gear.gd")
var av: Node3D
var cam: Camera3D
var lines: PackedStringArray = []
var clip := "twin_fang"
var t_pose := 0.35

func _ready() -> void:
	_run.call_deferred()

func _say(t: String) -> void:
	print(t)
	lines.append(t)

func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame

func _box(g: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi: Node in g.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var xf := g.global_transform.affine_inverse() * m.global_transform
		var b := xf * m.mesh.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out

func _pose() -> void:
	var anim: AnimationPlayer = av.get("anim")
	var co: Dictionary = av.get("_clip_of")
	var full := str(co.get(clip, co.get("Idle", "")))
	anim.play(StringName(full))
	anim.seek(t_pose, true)
	anim.pause()

func _shoot(nm: String) -> void:
	_pose()
	await _frames(3)
	var sk: Skeleton3D = av.get("skeleton")
	var hb := sk.find_bone("RightHand")
	var hp := (sk.global_transform * sk.get_bone_global_pose(hb)).origin
	var i := 0
	for d: Vector3 in [Vector3(0.0, 0.1, 0.6), Vector3(0.0, 0.1, -0.6), Vector3(0.6, 0.1, 0.0), Vector3(-0.6, 0.1, 0.0)]:
		cam.global_position = hp + d
		cam.look_at(hp, Vector3.UP)
		await _frames(4)
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s_%d.png" % [OUT, nm, i]))
		i += 1

## The gear grip for each hand: handle along the katana's blade axis (gear items run along +Y), item origin in the fist
## hollow, item +Z (the head) toward the knuckles. Printed in the record's units (metres, degrees).
func _solve() -> void:
	var sk: Skeleton3D = av.get("skeleton")
	var ms := float((av.get("model") as Node3D).scale.x)
	for g: Node3D in av.get("weapons"):
		var side := str(g.get_parent().get_meta(&"hand", ""))
		var sd := "Right" if side == "right" else "Left"
		var hm := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(sd + "Hand"))
		var c := Vector3.ZERO
		var k := Vector3.ZERO
		var n := 0
		for f: String in ["Index", "Middle", "Ring", "Little"]:
			for j: String in ["Proximal", "Intermediate"]:
				var b := sk.find_bone(sd + f + j)
				if b >= 0:
					var p := (sk.global_transform * sk.get_bone_global_pose(b)).origin
					c += p
					n += 1
					if j == "Proximal":
						k += p
		c /= maxf(n, 1)
		k /= 4.0
		var palm := hm.origin.lerp(c, 0.5)
		var hollow := c.lerp(palm, 0.35)
		var inv := hm.affine_inverse()
		var hl := inv * hollow                       # bone units
		var y := g.transform.basis.z.normalized()    # the katana blade axis in bone space
		var kd := (inv * k) - hl
		var z := (kd - y * kd.dot(y)).normalized()
		var x := y.cross(z).normalized()
		var b3 := Basis(x, y, z).orthonormalized()
		var e := b3.get_euler() * (180.0 / PI)
		_say("GS SOLVE %s offset [%.4f, %.4f, %.4f] rotation [%.1f, %.1f, %.1f]" % [side, hl.x * ms, hl.y * ms, hl.z * ms, e.x, e.y, e.z])


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.22, 0.24, 0.3)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.75)
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	add_child(sun)
	cam = Camera3D.new()
	cam.fov = 40
	add_child(cam)
	cam.current = true
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REC))
	var _args := OS.get_cmdline_user_args()
	av = Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	add_child(av)
	av.call("build", rec)
	await _frames(3)
	for g: Node3D in av.get("weapons"):
		_say("GS katana %s grip %s box %s" % [str(g.get_parent().get_meta(&"hand", "")), str(g.transform), str(_box(g))])
	_pose()
	await _frames(3)
	_solve()
	await _shoot("00_katana")
	var h := float(rec.get("height_m", 1.8))
	var ids: Array = ["w_korvax_axe_large", "g01_kingbreaker", "g01_thunderjaw", "g01_gutterstar", "storm_bow", "tide_trident", "g03_sneezecannon"]
	var n := 1
	for id: String in ids:
		var spec: Dictionary = Gear.weapon_spec(id, "right", h, rec.get("weapon_grip", {}))
		var g: Node3D = av.call("set_hand_weapon", "right", spec)
		await _frames(2)
		if g:
			_say("GS %s grip %s box %s" % [id, str(g.transform), str(_box(g))])
		await _shoot("%02d_%s" % [n, id])
		n += 1
	var f := FileAccess.open(OUT + "/grip_shots.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	print("GS DONE")
	get_tree().quit()
