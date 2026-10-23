extends Node
## Gathering actor adapter (build-1-40 A3, 2026-10-20, PROVISIONAL). The woodland pilot's gathering scripts were written
## for the pilot's own CharacterBody3D (rig, animator, visual, assist_to ...). This node gives them the same surface over
## the game Player and its current avatar (scripts/avatar/avatar.gd), so the ported scripts need no player of their own:
##   rig / animator / visual      avatar.skeleton / avatar.anim / avatar.model (the model faces +Z; Player walks -Z)
##   global_position              the Player's
##   assist_to / assist_cancel    the short assisted step into the chopping stance, through Player.auto_dir/auto_speed;
##                                cleared on arrival, after ASSIST_SETTLE_MAX_MS, or on any move input
##   gathering_visual             rebuilt whenever the avatar is rebuilt (a character switch drops its skeleton)
## Positions are world positions throughout (critic, build-1-40 scout maps).

const GatheringVisual := preload("res://scripts/gathering_motion/gathering_visual.gd")
const ContactFeedback := preload("res://scripts/gathering_motion/gathering_contact_feedback.gd")
const ASSIST_SETTLE_MAX_MS := 1200
const AVATAR_LAYER_BITS := 1 << 1   ## avatar.gd AVATAR_LAYER 2

var player: Node3D
var avatar: Node3D
var rig: Skeleton3D
var animator: AnimationPlayer
var visual: Node3D
var gathering_visual: Node3D
var feedback: Node3D
## The homestead module (feedback reads its audio_muted).
var host: Node
var global_position: Vector3:
	get:
		return player.global_position if player and is_instance_valid(player) else Vector3.ZERO

var assist_active: bool = false
var assist_target: Vector3 = Vector3.ZERO
var assist_face: Vector3 = Vector3.ZERO
var assist_started_ms: int = 0
var rebuilds: int = 0
var _stowed_by_us: bool = false
var _avatar_id: int = 0


func setup(p: Node3D, site: Node) -> void:
	player = p
	host = site
	feedback = ContactFeedback.new()
	feedback.name = "GatheringContactFeedback"
	feedback.set("host", site)
	site.add_child(feedback)
	refresh()


## Rebinds to the Player's current avatar when it changed (body switch); cheap when nothing changed.
func refresh() -> void:
	if player == null or not is_instance_valid(player):
		return
	var a := _current_avatar()
	var aid := a.get_instance_id() if a else 0
	if aid == _avatar_id and gathering_visual and is_instance_valid(gathering_visual):
		return
	if gathering_visual and is_instance_valid(gathering_visual):
		gathering_visual.call("stop")
		gathering_visual.call("teardown")
		gathering_visual.queue_free()
	_avatar_id = aid
	avatar = a
	rig = a.get("skeleton") as Skeleton3D if a else null
	animator = a.get("anim") as AnimationPlayer if a else null
	visual = a.get("model") as Node3D if a else null
	_stowed_by_us = false
	gathering_visual = GatheringVisual.new()
	gathering_visual.name = "GatheringVisual"
	add_child(gathering_visual)
	gathering_visual.call("setup", self, feedback)
	rebuilds += 1


func _current_avatar() -> Node3D:
	var slot := player.get("avatar_slot") as Node3D
	if slot == null:
		return null
	for c: Node in slot.get_children():
		if c is Node3D and c.get("skeleton") != null and not c.is_queued_for_deletion():
			return c as Node3D
	return null


func motion_ok() -> bool:
	return gathering_visual != null and is_instance_valid(gathering_visual) and bool(gathering_visual.get("motion_ok"))


func avatar_layers() -> int:
	return AVATAR_LAYER_BITS


func has_clip(clip: String) -> bool:
	return avatar != null and is_instance_valid(avatar) and bool(avatar.call("has_clip", clip))


## Lets the avatar's play_action find a clip it does not know yet ("OneHandWork" -> "profession/OneHandWork").
func register_clip(clip_name: String, full: String) -> void:
	if avatar and is_instance_valid(avatar):
		var m: Variant = avatar.get("_clip_of")
		if m is Dictionary:
			(m as Dictionary)[clip_name] = full


## Starts the looping work clip as an avatar action (so locomotion does not replace it) and stows the combat weapon
## without changing what is equipped (chapter 60).
func start_work(clip_name: String, speed: float) -> void:
	if avatar == null or not is_instance_valid(avatar):
		return
	if not bool(avatar.get("stowed")) and bool(avatar.call("can_stow")):
		avatar.call("set_stowed", true)
		_stowed_by_us = bool(avatar.get("stowed"))
	if clip_name != "" and has_clip(clip_name):
		avatar.call("play_action", clip_name, speed, 1.0e6)


func stop_work() -> void:
	if avatar == null or not is_instance_valid(avatar):
		return
	avatar.call("stop_action")
	if visual and is_instance_valid(visual):
		visual.rotation.y = PI   # avatar.gd's resting model yaw (the model faces +Z, the Player walks -Z)
	if _stowed_by_us:
		avatar.call("set_stowed", false)
		_stowed_by_us = false


## Turns the body (the model, not the Player or its camera) to face a world direction while working.
func face(direction: Vector3) -> void:
	if visual == null or not is_instance_valid(visual) or Vector2(direction.x, direction.z).length() < 0.001:
		return
	var s := visual.global_basis.get_scale()
	visual.global_basis = Basis(Vector3.UP, atan2(direction.x, direction.z)).scaled(s)


func get_rid() -> RID:
	return (player as CollisionObject3D).get_rid() if player is CollisionObject3D else RID()


# --- assisted step-in (checkpoint 28/31: never starts or grants work by itself) -------------------------------------

func assist_to(stand: Vector3, face_point: Vector3) -> void:
	assist_target = stand
	assist_face = face_point
	assist_active = true
	assist_started_ms = Time.get_ticks_msec()


func assist_cancel() -> void:
	if assist_active and player and is_instance_valid(player):
		player.set("auto_dir", Vector3.ZERO)
		player.set("auto_speed", 0.0)
	assist_active = false


func _physics_process(_delta: float) -> void:
	if not assist_active or player == null or not is_instance_valid(player):
		return
	var moving := Input.get_action_strength("move_forward") + Input.get_action_strength("move_back") \
		+ Input.get_action_strength("move_left") + Input.get_action_strength("move_right") > 0.05
	if moving or Time.get_ticks_msec() - assist_started_ms > ASSIST_SETTLE_MAX_MS:
		assist_cancel()   # blocked or the player took over: give up, never stall work
		return
	var to := assist_target - player.global_position
	to.y = 0.0
	if to.length() > 0.03:
		player.set("auto_dir", to.normalized())
		player.set("auto_speed", clampf(to.length() * 6.0, 0.5, 2.5))
	else:
		assist_cancel()
		face(assist_face - player.global_position)
