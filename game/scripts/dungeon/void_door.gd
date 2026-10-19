class_name VoidDoor
extends Node3D
## The glass door (voidroom, Oct 12, 2026): an arch of void glass whose opening is a window onto another galaxy. Walk
## into it and the travel portal takes you to `target` (the void hall from the hub; the hub from the hall), landing at
## `spawn` (a name in AnimaTravelPoints, "" = the target's main arrival). The same node is used for both doors.
## It builds itself: arch mesh (one surface), posts and lintel for collision, a trigger in the opening, a soft light and
## a VoidPull so the galaxy swirls as you near it. The opening faces local +Z, the foot sits on the node's origin.

const OPENING_HALF_W := 2.6            ## the opening: 5.2 m wide, 8.4 m to the top of the arch, so the 7.6 m giant (Gorran) walks through
const OPENING_H := 8.4
const FRAME := 1.3
const DEPTH := 1.2
const GLOW_IN := 0.9                   ## the edge glow reaches this far into the opening, fading out
const GLOW_OUT := 0.3                  ## and this far onto the frame
const GLOW_CAP := 0.5                  ## its brightest point (kept under 1: never a white line)

@export var target: String = "voidroom"
@export var spawn: String = ""
@export var glass_material: Material
@export var pattern_seed: int = 811
@export var light_color: Color = Color(0.6, 0.5, 1.0)

var arch: MeshInstance3D
var trigger: Area3D
var pull_node: VoidPull
var armed: bool = false
var used: int = 0              ## times it has sent someone through (tests read this)


func _ready() -> void:
	_build()
	get_tree().create_timer(1.2).timeout.connect(func() -> void: armed = true)


func set_base_pull(v: float) -> void:
	if pull_node:
		pull_node.base_pull = v


func _build() -> void:
	arch = MeshInstance3D.new()
	arch.name = "Arch"
	arch.mesh = VoidRoomGeometry.door_arch(OPENING_HALF_W, OPENING_H, FRAME, DEPTH)
	arch.material_override = glass_material if glass_material else load("res://materials/void_room_violet.tres") as Material
	arch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(arch)
	# a soft glow along the opening's edge (not glass: an additive gradient that fades to nothing, never a hard white line)
	var trim := MeshInstance3D.new()
	trim.name = "EdgeGlow"
	trim.mesh = VoidRoomGeometry.door_trim(OPENING_HALF_W, OPENING_H, GLOW_IN, DEPTH, GLOW_OUT)
	var tm := ShaderMaterial.new()
	tm.shader = load("res://shaders/materials/void_door_glow.gdshader") as Shader
	tm.set_shader_parameter(&"glow_color", light_color.lightened(0.2))
	tm.set_shader_parameter(&"glow_cap", GLOW_CAP)
	tm.set_shader_parameter(&"edge_u", GLOW_OUT / (GLOW_OUT + GLOW_IN))
	trim.material_override = tm
	trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trim)
	pull_node = VoidPull.new()
	pull_node.name = "VoidPull"
	pull_node.pattern_seed = pattern_seed
	pull_node.radius = 9.0
	pull_node.full_at = 1.2
	arch.add_child(pull_node)
	# solid posts and a lintel; the opening stays free
	var body := StaticBody3D.new()
	body.name = "Collision"
	add_child(body)
	var post_w := FRAME + 0.1
	for sx: float in [-1.0, 1.0]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(post_w, OPENING_H, DEPTH)
		cs.shape = bs
		cs.position = Vector3(sx * (OPENING_HALF_W + post_w * 0.5 - 0.05), OPENING_H * 0.5 - 0.3, 0.0)
		body.add_child(cs)
	var lintel := CollisionShape3D.new()
	var ls := BoxShape3D.new()
	ls.size = Vector3((OPENING_HALF_W + FRAME) * 2.0, FRAME + 0.3, DEPTH)
	lintel.shape = ls
	lintel.position = Vector3(0.0, OPENING_H + (FRAME + 0.3) * 0.5, 0.0)
	body.add_child(lintel)
	# the trigger: a slab filling the opening
	trigger = Area3D.new()
	trigger.name = "Trigger"
	trigger.monitoring = true
	trigger.monitorable = false
	trigger.collision_layer = 0
	trigger.collision_mask = 2        # the player's body layer (Player.LAYER_PLAYER)
	var tcs := CollisionShape3D.new()
	var ts := BoxShape3D.new()
	ts.size = Vector3(OPENING_HALF_W * 1.7, OPENING_H - 0.6, 0.5)
	tcs.shape = ts
	tcs.position = Vector3(0.0, OPENING_H * 0.5 - 0.1, 0.0)
	trigger.add_child(tcs)
	add_child(trigger)
	trigger.body_entered.connect(_on_body)
	var l := OmniLight3D.new()
	l.name = "Glow"
	l.position = Vector3(0.0, 2.2, 1.6)
	l.light_color = light_color
	l.light_energy = 0.6
	l.omni_range = 7.0
	add_child(l)
	add_to_group(&"void_door")


func _on_body(body: Node3D) -> void:
	if body.is_in_group(&"player"):
		go()


## Sends the player through (ignored in the first moments, while a trip is running, or with controls off).
func go() -> bool:
	if not armed or AnimaTravel.is_busy():
		return false
	var p := get_tree().get_first_node_in_group(&"player")
	if p == null or (p.get("controls_enabled") != null and not bool(p.get("controls_enabled"))):
		return false
	if not AnimaTravel.go(get_tree(), target, spawn):
		return false
	used += 1
	return true
