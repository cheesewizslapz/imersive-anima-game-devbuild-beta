extends "res://scripts/quest/side_quest.gd"
## S26 The Locked Cupboard (canon ch08, ch32:443, side_quests.csv, DIA_S26). Dena Marr (NPC323) offers it after the
## first inn night. "Dena has let a ghost story outgrow a bad latch and a clever animal's entrance": inspect the
## haunted cupboard; follow small physical signs; relocate the animal without a fight. Brief and comic, no pet award.
## The animal (Tyler 2026-10-30): a forearm-length tree lizard that squeezes through the bad latch. It is never a
## hostile target. Placement: the inn's ground floor in the dressing's site frame (site = OPEN_DENA), on bare floor
## found by tests/probe_inn_floor.gd. PROVISIONAL stand-ins: cupboard, signs and lizard (STANDIN_S26_*).

const CUPBOARD := Vector3(-3.4, 0.0, -4.4)
const SIGNS := [
	{"flag": "S26_sign_skin", "at": Vector3(-2.6, 0.0, -3.2), "label": "a pale scrap on the floor", "note": "Shed skin, thin as paper. Not a ghost, then."},
	{"flag": "S26_sign_crumbs", "at": Vector3(-3.0, 0.0, -1.6), "label": "crumbs by the wall", "note": "A trail of crumbs and tiny four-toed prints along the wall."},
	{"flag": "S26_sign_gap", "at": Vector3(-3.85, 0.0, -2.9), "label": "a gap under the boards", "note": "A gap under the wall boards, rubbed smooth. Something comes and goes here."},
]
const RELEASE := Vector2(406, 261)    ## the old tree at the edge of the yard (Ford tree screen spot)

var site: Vector3
var lizard: Node3D


func _init() -> void:
	qid = "S26"
	title = "The Locked Cupboard"
	giver = "OPEN_DENA"
	speaker = "NPC323"
	offer_line = "The cupboard is haunted, according to the inn. I suspect a haunting with very small hands."
	return_line = "Keep the latch closed. Let the story stay open. Tobin would never forgive a completely solved mystery."
	stages = [
		{"flag": "S26_inspected", "text": "Inspect the haunted cupboard"},
		{"flag": "S26_signs", "text": "Follow the small signs"},
		{"flag": "S26_caught", "text": "Coax the animal out without a fight"},
		{"flag": "S26_released", "text": "Let it go at the old tree by the yard"},
	]


func gate() -> bool:
	return road.beat() == "OPEN_DONE"


func at(local: Vector3) -> Vector3:
	return site + Vector3(local.x, 0.54 + local.y, local.z)


func _signs_found() -> int:
	var n := 0
	for s: Dictionary in SIGNS:
		if campaign.flag(str(s.flag)):
			n += 1
	return n


func stage_text(i: int) -> String:
	if i == 1:
		return "Follow the small signs (%d/3)" % _signs_found()
	return super(i)


func target_for(i: int) -> Vector3:
	match i:
		0: return at(CUPBOARD) + Vector3(0, 2.1, 0)
		1:
			for s: Dictionary in SIGNS:
				if not campaign.flag(str(s.flag)):
					return at(s.at) + Vector3(0, 0.9, 0)
		2: return at(SIGNS[2].at) + Vector3(0, 0.9, 0)
		3: return Vector3(RELEASE.x, road.ground_at(RELEASE.x, RELEASE.y) + 1.6, RELEASE.y)
	return Vector3.ZERO


func _build() -> void:
	site = road.pos("OPEN_DENA")
	var root := Node3D.new()
	root.name = "STANDIN_S26_Cupboard"
	host.world.add_child(root)
	_cupboard(root)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.82, 0.78, 0.66)
	mat.roughness = 0.9
	var skin := MeshInstance3D.new()
	var q := BoxMesh.new()
	q.size = Vector3(0.22, 0.004, 0.09)
	skin.mesh = q
	skin.material_override = mat
	skin.position = at(SIGNS[0].at) + Vector3(0, 0.006, 0)
	skin.rotation.y = 0.6
	root.add_child(skin)
	var crumb := StandardMaterial3D.new()
	crumb.albedo_color = Color(0.55, 0.42, 0.26)
	for k: int in 9:
		var c := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.025, 0.012, 0.02)
		c.mesh = b
		c.material_override = crumb
		c.position = at(SIGNS[1].at + Vector3(0.05 * sin(k * 1.7), 0, -0.45 + 0.11 * k)) + Vector3(0, 0.006, 0)
		root.add_child(c)
	var hole := MeshInstance3D.new()
	var hb := BoxMesh.new()
	hb.size = Vector3(0.05, 0.12, 0.2)
	hole.mesh = hb
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.03, 0.025, 0.02)
	hole.material_override = dark
	hole.position = at(SIGNS[2].at + Vector3(-0.15, 0.06, 0))
	root.add_child(hole)
	road._interactable("S26_CUPBOARD", "inspect", "the haunted cupboard", at(CUPBOARD) + Vector3(0, 1.0, 0.3), _inspect,
		func() -> bool: return accepted() and not campaign.flag("S26_inspected"))
	for s: Dictionary in SIGNS:
		var sd := s
		road._interactable(str(s.flag).to_upper(), "inspect", str(s.label), at(s.at) + Vector3(0, 0.15, 0), func(_p: Node3D) -> void: _sign(sd),
			func() -> bool: return campaign.flag("S26_inspected") and not campaign.flag(str(sd.flag)))
	_lizard(root)
	road._interactable("S26_LIZARD", "coax", "the tree lizard into a sack", at(SIGNS[2].at) + Vector3(0.3, 0.15, 0), _coax,
		func() -> bool: return campaign.flag("S26_signs") and not campaign.flag("S26_caught"))
	road._interactable("S26_RELEASE", "release", "the old tree", Vector3(RELEASE.x, road.ground_at(RELEASE.x, RELEASE.y) + 0.8, RELEASE.y),
		_release, func() -> bool: return campaign.flag("S26_caught") and not campaign.flag("S26_released"))


## A tall plank cupboard with a sagging latch; the door does not quite meet its frame at the bottom corner.
func _cupboard(root: Node3D) -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.24, 0.15)
	wood.roughness = 0.8
	var tex: Texture2D = load("res://assets/adapted/ford/bld_ocf_inn_dena_T_WoodGrain_D.png") if ResourceLoader.exists("res://assets/adapted/ford/bld_ocf_inn_dena_T_WoodGrain_D.png") else null
	if tex != null:
		wood.albedo_texture = tex
		wood.albedo_color = Color(0.62, 0.48, 0.36)
	var parts := [[Vector3(1.0, 1.85, 0.05), Vector3(0, 0.925, -0.22)], [Vector3(0.05, 1.85, 0.48), Vector3(-0.475, 0.925, 0)],
		[Vector3(0.05, 1.85, 0.48), Vector3(0.475, 0.925, 0)], [Vector3(1.0, 0.05, 0.48), Vector3(0, 1.83, 0)],
		[Vector3(1.0, 0.08, 0.48), Vector3(0, 0.04, 0)], [Vector3(0.46, 1.68, 0.035), Vector3(-0.235, 0.94, 0.225)],
		[Vector3(0.46, 1.64, 0.035), Vector3(0.24, 0.96, 0.235)], [Vector3(1.08, 0.06, 0.54), Vector3(0, 1.88, 0)]]
	var c := Node3D.new()
	c.name = "STANDIN_S26_HauntedCupboard"
	c.position = at(CUPBOARD)
	root.add_child(c)
	for p: Array in parts:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = p[0]
		mi.mesh = b
		mi.material_override = wood
		mi.position = p[1]
		c.add_child(mi)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.55, 0.42, 0.2)
	brass.metallic = 0.7
	brass.roughness = 0.4
	var latch := MeshInstance3D.new()
	var lb := BoxMesh.new()
	lb.size = Vector3(0.16, 0.03, 0.02)
	latch.mesh = lb
	latch.material_override = brass
	latch.position = Vector3(0.02, 1.0, 0.26)
	latch.rotation.z = -0.35   # hangs loose
	c.add_child(latch)
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.0, 1.85, 0.5)
	col.shape = shape
	col.position = Vector3(0, 0.925, 0)
	body.add_child(col)
	c.add_child(body)


## Forearm-length tree lizard: long body, long tail, splayed legs and a low neck frill. Bark-brown with moss flecks.
func _lizard(root: Node3D) -> void:
	lizard = Node3D.new()
	lizard.name = "STANDIN_S26_TreeLizard"
	root.add_child(lizard)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.26, 0.24, 0.15)
	skin.roughness = 0.6
	var bodym := CapsuleMesh.new()
	bodym.radius = 0.04
	bodym.height = 0.26
	_part(bodym, Vector3(0, 0.045, 0), Vector3(PI * 0.5, 0, 0), skin)
	var head := CapsuleMesh.new()
	head.radius = 0.028
	head.height = 0.09
	_part(head, Vector3(0, 0.05, 0.16), Vector3(PI * 0.5, 0, 0), skin)
	var tail := CylinderMesh.new()
	tail.top_radius = 0.026
	tail.bottom_radius = 0.004
	tail.height = 0.34
	_part(tail, Vector3(0, 0.035, -0.29), Vector3(PI * 0.5, 0, 0), skin)
	var frill := CylinderMesh.new()
	frill.top_radius = 0.05
	frill.bottom_radius = 0.05
	frill.height = 0.006
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.45, 0.2, 0.1)
	_part(frill, Vector3(0, 0.06, 0.12), Vector3(PI * 0.5, 0, 0), fm)
	for leg: Vector3 in [Vector3(0.06, 0.02, 0.08), Vector3(-0.06, 0.02, 0.08), Vector3(0.06, 0.02, -0.08), Vector3(-0.06, 0.02, -0.08)]:
		var l := BoxMesh.new()
		l.size = Vector3(0.07, 0.015, 0.02)
		_part(l, leg, Vector3(0, 0, 0.3 * signf(leg.x)), skin)
	lizard.position = at(SIGNS[2].at + Vector3(0.25, 0, 0.1))
	lizard.rotation.y = -1.2
	lizard.visible = campaign.flag("S26_signs") and not campaign.flag("S26_caught")


func _part(mesh: Mesh, pos: Vector3, rot: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	lizard.add_child(mi)


func _inspect(_p: Node3D) -> void:
	set_stage("S26_inspected", "Scratches round a latch that never quite catches. Ghosts rarely need claws.")


func _sign(s: Dictionary) -> void:
	var r: Dictionary = campaign.submit_now("side:" + str(s.flag), {"type": "flag", "flag": str(s.flag)})
	if not bool(r.get("ok", false)):
		return
	road.note(str(s.note))
	if _signs_found() >= SIGNS.size():
		lizard.visible = true
		set_stage("S26_signs", "A tree lizard the length of your forearm freezes by the gap, frill raised. Here is your ghost.")


func _coax(_p: Node3D) -> void:
	if set_stage("S26_caught", "You hold out a crust; it creeps closer and you scoop it into a sack. It complains, but it does not bite."):
		lizard.visible = false


func _release(_p: Node3D) -> void:
	if not set_stage("S26_released", "You open the sack at the old tree. The lizard is three branches up before you stand."):
		return
	lizard.position = Vector3(RELEASE.x + 0.9, road.ground_at(RELEASE.x, RELEASE.y) + 0.05, RELEASE.y)
	lizard.visible = true
	var tw := lizard.create_tween()
	tw.tween_property(lizard, "position:y", lizard.position.y + 3.0, 1.6)
	tw.tween_callback(func() -> void: lizard.visible = false)
