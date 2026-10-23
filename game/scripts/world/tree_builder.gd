extends Node
var player: CharacterBody3D
var active := false
var yaw := 0.0
var _hit := {}
var _preview: MeshInstance3D
var _label: Label
var _layer: CanvasLayer

func _ready() -> void:
	player = get_parent() as CharacterBody3D
	_layer = CanvasLayer.new()
	_layer.layer = 12
	add_child(_layer)
	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_label.offset_left = -450
	_label.offset_right = 450
	_label.offset_top = 92
	_label.offset_bottom = 164
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 18)
	_label.add_theme_color_override("font_outline_color", Color(0.02, 0.02, 0.04))
	_label.add_theme_constant_override("outline_size", 5)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_label)
	_layer.visible = false

func set_active(on: bool) -> void:
	if on and (not bool(player.get("controls_enabled")) or bool(player.get_meta("tree_climbing", false))): return
	if on and _campaign_active(): return   # build-1-40 A2: no tree builder during the adventure
	active = on
	player.set_meta("tree_building", active)
	_layer.visible = active
	player.call("release_mouse_buttons")
	if not active and is_instance_valid(_preview): _preview.visible = false
	if active:
		var skills := player.get_node_or_null("skills")
		if skills: skills.set("auto_attack", false)
		var combat := player.get_node_or_null("combat")
		if combat: combat.call("cancel_for_tree_activity")

func _exit_tree() -> void:
	if is_instance_valid(_preview): _preview.queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("tree_build"):
		set_active(not active)
		get_viewport().set_input_as_handled()
	elif active and event.is_action_pressed("tree_rotate"):
		yaw = fposmod(yaw + PI / 12.0, TAU)
		get_viewport().set_input_as_handled()
	elif active and event.is_action_pressed("tree_place"):
		var result: Dictionary = TreeConstruction.try_place(_hit, yaw, player.global_position)
		Notify.post("hint", str(result.reason))
		get_viewport().set_input_as_handled()
	elif active and event.is_action_pressed("tree_remove"):
		var id := ""
		if _hit.has("collider") and is_instance_valid(_hit.collider): id = str(_hit.collider.get_meta("tree_piece_id", ""))
		if not id.is_empty() and TreeConstruction.remove_piece(id, player.global_position): Notify.post("hint", "Platform removed")
		get_viewport().set_input_as_handled()

func _physics_process(_delta: float) -> void:
	if not active: return
	if not bool(player.get("controls_enabled")) or get_tree().paused:
		set_active(false)
		return
	var camera := get_viewport().get_camera_3d()
	if camera == null: return
	var mouse := get_viewport().get_mouse_position()
	var origin := camera.project_ray_origin(mouse)
	var direction := camera.project_ray_normal(mouse)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 24.0, 1)
	_hit = player.get_world_3d().direct_space_state.intersect_ray(query)
	var result: Dictionary = TreeConstruction.validate(_hit, yaw, player.global_position)
	_label.text = "Wooden platform — %s\n%s place · %s rotate · %s remove · %s finish" % [str(result.reason), Keybinds.key_text("tree_place"), Keybinds.key_text("tree_rotate"), Keybinds.key_text("tree_remove"), Keybinds.key_text("tree_build")]
	if _hit.is_empty():
		if is_instance_valid(_preview): _preview.visible = false
		return
	if not is_instance_valid(_preview):
		_preview = MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = TreeConstruction.SIZE
		_preview.mesh = mesh
		_preview.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_preview.material_override = material
		get_tree().current_scene.add_child(_preview)
	_preview.visible = true
	var up: Vector3 = _hit.normal.normalized()
	_preview.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, yaw), Vector3(_hit.position) + up * (TreeConstruction.SIZE.y * 0.5 + 0.02))
	(_preview.material_override as StandardMaterial3D).albedo_color = Color(0.25, 0.9, 0.58, 0.42) if result.ok else Color(0.9, 0.25, 0.2, 0.42)


## build-1-40 A2: true while an adventure profile is entered (Campaign autoload).
func _campaign_active() -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("is_active"))
