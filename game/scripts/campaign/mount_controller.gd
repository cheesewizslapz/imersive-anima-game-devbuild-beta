extends Node
## Ground mount controller (build-1-40 D4, 2026-10-20, PROVISIONAL, LIGHT MODE: no new assets, untested).
## QRIDE01 canon loan first: NPC322 Nalo at SET01_BLOCK07 loans MOUNT08 Varushi to a character of class level 20+.
## LICENSE_GROUND rides at 1.6x the player's run speed. loan_grants_ownership is false: the loan never adds the mount
## to the account collection; ownership stays with MOUNT_ACQUIRE_FIRST (purchase).
## Mount once from hub_main.gd _ready:  preload("res://scripts/campaign/mount_controller.gd").mount(self)
## No mount model yet: riding only changes speed (a stand-in model is a later, non-light pass).
## D4 hook (2026-10-20, UNTESTED): the loan is granted when QRIDE01_S02 ("Prepare a willing Varushi") is complete, read
## from the Campaign flag each poll, so a reload restores it without a save field. Ride toggle: Z (PROVISIONAL key, not
## in project.godot input map; Z is unbound there). Leaving an adventure dismounts.

signal mounted_changed(is_mounted: bool)

const SELF_PATH := "res://scripts/campaign/mount_controller.gd"
const NODE_NAME := "MountController"
const LOAN_MOUNT := "MOUNT08"
const LOAN_QUEST := "QRIDE01"
const LOAN_NPC := "NPC322"
const LICENSE := "LICENSE_GROUND"
const MIN_CLASS_LEVEL := 20
const SPEED_MULT := 1.6
const LOAN_GRANTS_OWNERSHIP := false
const LOAN_FLAG := "QRIDE01_S02_complete"
## Canon audit 2026-10-20: riding_quest_stages QRIDE01_S04 "Quest gives eligibility, not a free mount": the loan ends
## when ground_qualified is committed. The loan is supervised practice and needs no licence; LICENSE_GROUND (Basic
## Riding, 120000 copper PROVISIONAL test price) is bought from Nalo, never granted by the loan.
const LOAN_END_FLAG := "QRIDE01_S04_complete"
const RIDE_KEY := KEY_Z
const POLL_S := 1.0

var loaned: String = ""                  ## mount id on loan, "" when none
var owned: Array[String] = []            ## account collection (purchase only)
var licenses: Array[String] = []
var is_mounted: bool = false
var _base_run: float = -1.0
var _base_sprint: float = -1.0
var _poll: float = 0.0


static func mount(host: Node) -> Node:
	var have := host.get_node_or_null(NodePath(NODE_NAME))
	if have:
		return have
	var n := (load(SELF_PATH) as GDScript).new() as Node
	n.name = NODE_NAME
	host.add_child(n)
	return n


func _process(delta: float) -> void:
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var c := get_node_or_null(^"/root/Campaign")
	if c == null or not bool(c.call("is_active")):
		if is_mounted:
			set_mounted(false)
		return
	if loaned != "" and bool(c.call("flag", LOAN_END_FLAG)):
		release_loan()
		_flash("You return the Varushi to Nalo. You may now buy a mount of your own.")
	elif loaned == "" and bool(c.call("flag", LOAN_FLAG)) and not bool(c.call("flag", LOAN_END_FLAG)):
		if grant_loan(int(c.call("level_of_class"))):
			_flash("Nalo lends you a Varushi. Press Z to ride (loan only; buying one is separate).")


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo or k.physical_keycode != RIDE_KEY:
		return
	if not can_ride():
		return
	var p := get_tree().get_first_node_in_group("player")
	if p != null and p.get("controls_enabled") != null and not bool(p.get("controls_enabled")):
		return
	if toggle():
		_flash("Riding." if is_mounted else "Dismounted.")
		get_viewport().set_input_as_handled()


func _flash(text: String) -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	var hud: Node = scene.get("hud") as Node if scene and scene.get("hud") is Node else null
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.5)


## QRIDE01 grant: returns false (and changes nothing) below class level 20.
func grant_loan(class_level: int) -> bool:
	if class_level < MIN_CLASS_LEVEL:
		return false
	loaned = LOAN_MOUNT
	if LOAN_GRANTS_OWNERSHIP and not owned.has(LOAN_MOUNT):
		owned.append(LOAN_MOUNT)
	return true


## Ends the QRIDE01 practice loan (dismounts first when riding the loan).
func release_loan() -> void:
	if loaned == "":
		return
	if is_mounted and owned.is_empty():
		set_mounted(false)
	loaned = ""


func can_ride() -> bool:
	_sync_owned()
	return loaned != "" or (licenses.has(LICENSE) and not owned.is_empty())


## Bought at Nalo's stable (Vendors._buy_service): the licence and the first mount are Campaign flags.
func _sync_owned() -> void:
	var c := get_node_or_null(^"/root/Campaign") if is_inside_tree() else null
	if c == null or not bool(c.call("is_active")):
		return
	if bool(c.call("flag", LICENSE + "_owned")) and not licenses.has(LICENSE):
		licenses.append(LICENSE)
	if bool(c.call("flag", LOAN_MOUNT + "_owned")) and not owned.has(LOAN_MOUNT):
		owned.append(LOAN_MOUNT)


func toggle() -> bool:
	return set_mounted(not is_mounted)


func set_mounted(on: bool) -> bool:
	if on and not can_ride():
		return false
	var p := get_tree().get_first_node_in_group("player") if is_inside_tree() else null
	if p == null or not ("run_speed" in p):
		return false
	if on and not is_mounted:
		_base_run = p.run_speed
		_base_sprint = p.sprint_speed
		p.run_speed = _base_run * SPEED_MULT
		p.sprint_speed = maxf(_base_sprint, _base_run) * SPEED_MULT
	elif not on and is_mounted:
		p.run_speed = _base_run
		p.sprint_speed = _base_sprint
	if on != is_mounted:
		is_mounted = on
		mounted_changed.emit(on)
	return true


## Dismount on combat or damage (callers: combat_authority hooks, not wired yet).
func force_dismount() -> void:
	set_mounted(false)


func to_save() -> Dictionary:
	return {"loaned": loaned, "owned": owned.duplicate(), "licenses": licenses.duplicate()}


func from_save(d: Dictionary) -> void:
	loaned = str(d.get("loaned", ""))
	owned.assign(d.get("owned", []))
	licenses.assign(d.get("licenses", []))
