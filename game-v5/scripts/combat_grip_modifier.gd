extends "res://scripts/gathering_grip_modifier.gd"
## 2026-10-30: closes the right hand around the combat sword while weapons are drawn (Tyler's board: "fingers
## still open on the handle"). Reuses the gathering power-grip solver: it is fitted once against a proxy handle
## (a 1.8 cm radius cylinder along the sword's own grip axis, placed where the sword sits in the hand), because the
## STANDIN KayKit sword's handle is outside the solver's tool-space window. The sword itself does not move.
var player
const HANDLE_RADIUS=.018

func fit_combat(sword: Node3D) -> void:
	var proxy=Node3D.new();proxy.basis=sword.basis.orthonormalized();proxy.position=sword.position
	var mesh=MeshInstance3D.new();var cyl=CylinderMesh.new();cyl.top_radius=HANDLE_RADIUS;cyl.bottom_radius=HANDLE_RADIUS;cyl.height=.30;cyl.radial_segments=12
	mesh.mesh=cyl;mesh.position.y=.05;proxy.add_child(mesh)
	fit(proxy,"SWORD",player.animator,"combat/Sword_Idle")
	proxy.free()

func _process_modification_with_delta(delta: float) -> void:
	if not player or not poses.has("SWORD"):return
	var target=1.0 if player.weapons_drawn() else 0.0
	weight=move_toward(weight,target,delta/.12) if delta>0 else target
	if weight<=.001:return
	var rig=get_skeleton()
	for bone in poses["SWORD"]:
		rig.set_bone_pose_rotation(bone,rig.get_bone_pose_rotation(bone).slerp(poses["SWORD"][bone],weight))
	applied_samples+=1
