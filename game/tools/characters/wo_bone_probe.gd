extends Node
## Warrior Orange bone probe (world-build, Oct 15, 2026): prints the imported (renamed, rest-fixed) skeleton's rest
## frames for the bones the swords use, the model's own clips and their track paths, to captures/wo/bone_probe.json.
const MODEL := "res://assets/characters/warrior_orange/warrior_orange.glb"
const BONES := ["UpperChest", "LeftHand", "RightHand", "Hips"]
const OUT := "res://captures/wo/bone_probe.json"


func _ready() -> void:
	var m: Node3D = (load(MODEL) as PackedScene).instantiate()
	add_child(m)
	var sk: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]
	var res := {"skeleton_path": str(m.get_path_to(sk)), "skeleton_xf": _xf(m.global_transform.affine_inverse() * sk.global_transform), "bones": {}, "clips": {}}
	for b: String in BONES:
		var i := sk.find_bone(b)
		if i >= 0:
			res["bones"][b] = _xf(sk.get_bone_global_rest(i))
		else:
			res["bones"][b] = null
	for ap: Node in m.find_children("*", "AnimationPlayer", true, false):
		var p := ap as AnimationPlayer
		res["anim_root"] = str(p.root_node)
		res["anim_path"] = str(m.get_path_to(p))
		for an: StringName in p.get_animation_list():
			var a := p.get_animation(an)
			var paths: Array = []
			for t in mini(a.get_track_count(), 6):
				paths.append(str(a.track_get_path(t)))
			res["clips"][str(an)] = {"length": a.length, "tracks": a.get_track_count(), "sample": paths}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/wo"))
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	f.close()
	print("PROBE done")
	get_tree().quit()


func _xf(t: Transform3D) -> Array:
	return [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]
