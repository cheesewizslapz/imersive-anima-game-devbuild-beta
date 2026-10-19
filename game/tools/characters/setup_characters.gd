extends SceneTree
## Character import setup (avatar helper, Oct 11, 2026). Every character shares the UAL skeleton (Unreal-mannequin
## bone names), so one humanoid BoneMap retargets them all: the animation library plays on any of them.
##   godot --headless --path <proj> --script res://tools/characters/setup_characters.gd -- --prepare
##       writes res://assets/characters/ual/ual_bone_map.tres (BoneMap + SkeletonProfileHumanoid, filled here)
##       and the .import settings (retarget, unique "GeneralSkeleton", only root and hips keep position tracks)
##       for the two UAL libraries, the stand-in body and every res://assets/characters/<id>/<id>.glb
##   godot --headless --path <proj> --import
##   godot --headless --path <proj> --script res://tools/characters/setup_characters.gd -- --extract
##       saves the clips as AnimationLibrary resources (ual1_lib.res, ual2_lib.res) and prints checks
## tools/characters/import_characters.sh runs all three steps (and copies new models in first).

const MAP_PATH := "res://assets/characters/ual/ual_bone_map.tres"
const LIBS: Dictionary = {"ual1": "res://assets/characters/ual/ual1_standard.glb", "ual2": "res://assets/characters/ual/ual2_standard.glb"}
const STANDIN := "res://assets/characters/standin/standin_body.glb"
const CHAR_DIR := "res://assets/characters"

## Humanoid profile bone -> UAL (Unreal mannequin) bone.
const MAP: Dictionary = {
	"Root": "root", "Hips": "pelvis", "Spine": "spine_01", "Chest": "spine_02", "UpperChest": "spine_03",
	"Neck": "neck_01", "Head": "Head",
	"LeftShoulder": "clavicle_l", "LeftUpperArm": "upperarm_l", "LeftLowerArm": "lowerarm_l", "LeftHand": "hand_l",
	"RightShoulder": "clavicle_r", "RightUpperArm": "upperarm_r", "RightLowerArm": "lowerarm_r", "RightHand": "hand_r",
	"LeftUpperLeg": "thigh_l", "LeftLowerLeg": "calf_l", "LeftFoot": "foot_l", "LeftToes": "ball_l",
	"RightUpperLeg": "thigh_r", "RightLowerLeg": "calf_r", "RightFoot": "foot_r", "RightToes": "ball_r",
}
const FINGERS: Dictionary = {"Thumb": ["thumb", ["Metacarpal", "Proximal", "Distal"]], "Index": ["index", ["Proximal", "Intermediate", "Distal"]],
	"Middle": ["middle", ["Proximal", "Intermediate", "Distal"]], "Ring": ["ring", ["Proximal", "Intermediate", "Distal"]],
	"Little": ["pinky", ["Proximal", "Intermediate", "Distal"]]}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if "--prepare" in args:
		_prepare()
	elif "--extract" in args:
		_extract()
	else:
		print("CHARSETUP usage: -- --prepare | -- --extract")
	quit(0)


func _full_map() -> Dictionary:
	var m: Dictionary = MAP.duplicate()
	for side: String in ["Left", "Right"]:
		var s := "l" if side == "Left" else "r"
		for f: String in FINGERS:
			var spec: Array = FINGERS[f]
			var parts: Array = spec[1]
			for i: int in parts.size():
				m["%s%s%s" % [side, f, parts[i]]] = "%s_%02d_%s" % [spec[0], i + 1, s]
	m["Jaw"] = "jaw"   # only bones that exist get mapped (Korvax may add a jaw)
	return m


func _prepare() -> void:
	var bm := BoneMap.new()
	bm.profile = SkeletonProfileHumanoid.new()
	var m := _full_map()
	for prof: String in m:
		bm.set_skeleton_bone_name(StringName(prof), StringName(m[prof]))
	var err := ResourceSaver.save(bm, MAP_PATH)
	print("CHARSETUP bone map saved (%d bones mapped): %s" % [m.size(), error_string(err)])
	var targets: Array[String] = []
	for k: String in LIBS:
		targets.append(LIBS[k])
	if FileAccess.file_exists(STANDIN):
		targets.append(STANDIN)
	var d := DirAccess.open(CHAR_DIR)
	if d:
		for sub: String in d.get_directories():
			var glb := CHAR_DIR.path_join(sub).path_join(sub + ".glb")
			if FileAccess.file_exists(glb):
				targets.append(glb)
	for t: String in targets:
		_write_import(t, LIBS.values().has(t))


## The node path of the first Skeleton3D inside the file, the way Godot's importer names it.
func _skeleton_path(glb: String) -> String:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(glb), st) != OK:
		return ""
	var scn := doc.generate_scene(st)
	if scn == null:
		return ""
	var found := scn.find_children("*", "Skeleton3D", true, false)
	var out := str(scn.get_path_to(found[0])) if not found.is_empty() else ""
	scn.free()
	return out


func _write_import(glb: String, is_library: bool) -> void:
	var skel := _skeleton_path(glb)
	if skel == "":
		print("CHARSETUP no skeleton in %s, skipped" % glb)
		return
	var cfg := ConfigFile.new()
	var ipath := glb + ".import"
	if FileAccess.file_exists(ipath):
		cfg.load(ipath)   # keep its uid
	cfg.set_value("remap", "importer", "scene")
	cfg.set_value("remap", "importer_version", 1)
	cfg.set_value("remap", "type", "PackedScene")
	cfg.set_value("deps", "source_file", glb)
	cfg.set_value("params", "nodes/use_name_suffixes", true)
	cfg.set_value("params", "animation/import", is_library)
	cfg.set_value("params", "animation/fps", 30)
	cfg.set_value("params", "animation/remove_immutable_tracks", true)
	cfg.set_value("params", "meshes/generate_lods", not is_library)
	cfg.set_value("params", "anima/apply_rules", true)
	var bm: BoneMap = load(MAP_PATH)
	var opts := {
		"retarget/bone_map": bm,
		"retarget/bone_renamer/rename_bones": true,
		"retarget/bone_renamer/unique_node/make_unique": true,
		"retarget/bone_renamer/unique_node/skeleton_name": "GeneralSkeleton",
		"retarget/rest_fixer/apply_node_transforms": true,
		"retarget/rest_fixer/normalize_position_tracks": true,
		"retarget/rest_fixer/reset_all_bone_poses_after_import": true,
		"retarget/rest_fixer/retarget_method": 1,
		"retarget/rest_fixer/fix_silhouette/enable": false,
		"retarget/remove_tracks/except_bone_transform": false,
		"retarget/remove_tracks/unimportant_positions": true,
		"retarget/remove_tracks/unmapped_bones": false,
	}
	cfg.set_value("params", "_subresources", {"nodes": {"PATH:" + skel: opts}})
	cfg.save(ipath)
	print("CHARSETUP import settings written: %s (skeleton at %s, library %s)" % [glb, skel, is_library])


func _extract() -> void:
	for k: String in LIBS:
		var ps: PackedScene = load(LIBS[k])
		if ps == null:
			print("CHARSETUP FAIL cannot load %s" % LIBS[k])
			continue
		var inst := ps.instantiate()
		var aps := inst.find_children("*", "AnimationPlayer", true, false)
		var skels := inst.find_children("*", "Skeleton3D", true, false)
		if aps.is_empty():
			print("CHARSETUP FAIL no AnimationPlayer in %s" % LIBS[k])
			inst.free()
			continue
		var ap := aps[0] as AnimationPlayer
		var src: AnimationLibrary = ap.get_animation_library(&"")
		var lib := AnimationLibrary.new()
		var pos_tracks := 0
		var other_pos := PackedStringArray()
		for an: StringName in src.get_animation_list():
			var a: Animation = src.get_animation(an).duplicate(true)
			lib.add_animation(an, a)
			for i: int in a.get_track_count():
				if a.track_get_type(i) == Animation.TYPE_POSITION_3D:
					pos_tracks += 1
					var bone := str(a.track_get_path(i).get_concatenated_subnames())
					if bone != "Hips" and bone != "Root" and not other_pos.has(bone):
						other_pos.append(bone)
		var out := "res://assets/characters/ual/%s_lib.res" % k
		var err := ResourceSaver.save(lib, out)
		var sk := skels[0] as Skeleton3D if not skels.is_empty() else null
		var names := lib.get_animation_list()
		var sample: Animation = lib.get_animation(names[0])
		print("CHARSETUP %s: %d clips saved to %s (%s); skeleton %s (%d bones, motion scale %.3f); sample track %s; position tracks %d, on bones other than root/hips: %s" % [
			k, names.size(), out, error_string(err), str(sk.name) if sk else "-", sk.get_bone_count() if sk else 0, sk.motion_scale if sk else 0.0,
			str(sample.track_get_path(0)) if sample.get_track_count() > 0 else "-", pos_tracks, str(other_pos)])
		print("CHARSETUP %s clips: %s" % [k, ", ".join(PackedStringArray(names))])
		inst.free()
	# the stand-in and the characters: renamed skeleton, unique name, motion scale
	var models: Array[String] = [STANDIN]
	var d := DirAccess.open(CHAR_DIR)
	if d:
		for sub: String in d.get_directories():
			var glb := CHAR_DIR.path_join(sub).path_join(sub + ".glb")
			if FileAccess.file_exists(glb):
				models.append(glb)
	for mp: String in models:
		var ps2: PackedScene = load(mp)
		if ps2 == null:
			print("CHARSETUP FAIL cannot load %s" % mp)
			continue
		var inst2 := ps2.instantiate()
		var sk2 := inst2.find_children("*", "Skeleton3D", true, false)
		if sk2.is_empty():
			print("CHARSETUP FAIL no skeleton in %s" % mp)
		else:
			var s := sk2[0] as Skeleton3D
			var hips := s.find_bone("Hips")
			print("CHARSETUP model %s: skeleton %s unique %s, %d bones, Hips %d at %s, motion scale %.3f" % [
				mp, s.name, s.is_unique_name_in_owner(), s.get_bone_count(), hips,
				str(s.get_bone_global_rest(hips).origin.snapped(Vector3.ONE * 0.001)) if hips >= 0 else "-", s.motion_scale])
		inst2.free()
