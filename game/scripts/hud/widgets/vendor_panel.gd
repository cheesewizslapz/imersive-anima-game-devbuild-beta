extends "res://scripts/hud/window_frame.gd"
## The vendor and trainer window (build-1-40 C3, 2026-10-20, PROVISIONAL; ui-ux skill). A HUD window like Bags or
## Character (scripts/hud/window_frame.gd: the same HudWindow glass, title bar, tabs and drag), opened from a vendor or
## trainer NPC in the world instead of a key. Its pages are built by scripts/hud/window_pages.gd (pages "vendor_buy",
## "vendor_sell", "vendor_buyback", "trainer"); this file holds the window's state and its actions.
##   - Who opens it: hook_npcs() (the game bridge calls it once a second during an adventure) gives every campaign
##     interactable whose canon id is a vendor's or trainer's actor (res://data/campaign/catalog/vendors_campaign.json:
##     VENDOR01 Sella Reed = NPC101, VENDOR02 Orla = NPC030, TRAINER01-07 = NPC151-157) an on_use (B2 Interactable), so
##     E or a right click on that NPC reaches use_npc(). An on_use a director already set is never replaced.
##   - use_npc(): quest business first (an open conversation with this speaker, or anything DialogueRunner.build_talk
##     has for them: a record, an offer or an unread exchange) plays through the dialogue runner as before; otherwise the
##     shop opens with the vendor's canon greeting. Using the same NPC again closes it (WoW-like toggle).
##   - Buy / Sell / Buy back go only through Vendors.quote, buy_copper, sell_copper, buyback_list and buyback (copper,
##     one request id per confirmation: a double press inside DOUBLE_PRESS_MS repeats the same id and pays nothing
##     twice). The trainer page goes only through CombatAuthority.trainers, class_change_fee, change_class and learn.
##     Nothing here changes copper, items or the class by itself.
##   - Closing: the x button, Esc or the pad's B (ui_cancel), walking more than CLOSE_EXTRA_M past the NPC's range,
##     the NPC leaving the world, or the adventure ending.
##   - Keyboard and controller: Up/Down (arrow keys or the D-pad) put focus on the first entry, then move between
##     entries and buttons; Enter or the pad's A presses the focused one; the shoulder buttons switch tabs. Space never
##     presses a focused entry (it is jump): it drops the focus instead. pad_mode (set by the game bridge from the last
##     input) puts focus on the first entry when the window opens from a pad press.
##   - Text size: SettingsRegistry.text_scale() ("Menu text size") scales every label and button of the page.
## Canon used: vendors_campaign display rule ("item, unit and total price, owned amount, use requirement and comparison
## before confirmation; quantity starts at one"), COMMERCE_BUYBACK (10 newest sales, 60 minutes), ch01 trainer switch
## (keeps level and XP, refunds every point, fee 20 + 2 x level gold).

const SELF_PATH := "res://scripts/hud/widgets/vendor_panel.gd"
const VENDORS_FILE := "res://data/campaign/catalog/vendors_campaign.json"
const GROUP := &"vendor_panel"
const HOOK_META := &"c3_trade_role"
## The window closes when the player is this far past the NPC's use range (metres).
const CLOSE_EXTRA_M := 3.0
## Two presses of Buy / Sell inside this time are one request (the second repeats the first's request id).
const DOUBLE_PRESS_MS := 250
const MAX_QTY := 200
const REASON_TEXT := {"cannot afford": "You don't have enough copper.", "bag full": "Your bags are full.",
	"not sold here": "This vendor doesn't sell that.", "not bought here": "This vendor doesn't buy that.",
	"not enough": "You don't have that many.", "no such buyback": "That sale can no longer be bought back.",
	"no such vendor": "This vendor isn't trading.", "no purse": "Trading isn't available here.",
	"no character": "No character is playing.", "bad count": "Choose how many first.",
	"copper": "You don't have enough copper for the fee.", "no_points": "You have no class points to spend.",
	"level": "Your class level is too low for that.", "max_rank": "That technique is already at its highest rank.",
	"other_class": "That technique belongs to another class.", "signature": "Signature techniques come with your level.",
	"same_class": "You already follow this path.", "no_trainer": "This trainer can't teach that.",
	"wrong_trainer": "This trainer teaches another class.", "unknown_class": "Unknown class.",
	"no_campaign": "Only during an adventure.", "no authority": "Training isn't available here."}

## Set by the game bridge: true while the last input came from a game pad.
static var pad_mode: bool = false
static var _roles: Dictionary = {}       ## actor id -> {"vendor": VENDOR id} or {"trainer": TRAINER id}
static var _role_names: Dictionary = {}  ## VENDOR / TRAINER id -> its vendors_campaign row

var vendor_id: String = ""
var trainer_id: String = ""
var npc_ref: WeakRef = null
## The chosen entry of the open tab: an item id (buy, sell), a buyback slot id, a technique id (trainer).
var selected: String = ""
var qty: int = 1
## The last result shown under the header ("" = none) and whether it was a success.
var message: String = ""
var message_ok: bool = true
## The class switch waits for a second press (the fee is large).
var confirm_switch: bool = false
var last_result: Dictionary = {}
var _rid: String = ""
var _rid_at_ms: int = -1000000
var _seq: int = 0
var _text_scale: float = 1.0


# --- who trades -----------------------------------------------------------------------------------------------------

static func _load_roles() -> void:
	if not _roles.is_empty():
		return
	if not FileAccess.file_exists(VENDORS_FILE):
		return
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(VENDORS_FILE))
	if not (v is Dictionary):
		return
	var d: Dictionary = v
	var vendors: Dictionary = d.get("vendors", {}) if d.get("vendors") is Dictionary else {}
	for vid: String in vendors.keys():
		var row: Dictionary = vendors[vid]
		_role_names[vid] = row
		var actor := str(row.get("actor", ""))
		if actor != "":
			_roles[actor] = {"vendor": vid}
	for t: Variant in d.get("trainers", []):
		if t is Dictionary:
			var trow: Dictionary = t
			_role_names[str(trow.get("id", ""))] = trow
			var actor_t := str(trow.get("actor", ""))
			if actor_t != "" and not _roles.has(actor_t):
				_roles[actor_t] = {"trainer": str(trow.get("id", ""))}


## {"vendor": id} / {"trainer": id} for a canon actor id ({} = neither).
static func role_of(actor: String) -> Dictionary:
	_load_roles()
	return (_roles.get(actor, {}) as Dictionary).duplicate()


## The vendors_campaign row of a vendor or trainer id.
static func role_row(id: String) -> Dictionary:
	_load_roles()
	return (_role_names.get(id, {}) as Dictionary).duplicate()


## Gives every vendor and trainer NPC in the world its trade entry (on_use). Returns how many were hooked this call.
static func hook_npcs(tree: SceneTree) -> int:
	if tree == null:
		return 0
	_load_roles()
	var n_new := 0
	for n: Node in tree.get_nodes_in_group(&"campaign_interactable"):
		if n.has_meta(HOOK_META) or not n.has_method("ids"):
			continue
		var cur: Variant = n.get("on_use")
		if cur is Callable and (cur as Callable).is_valid():
			continue
		var role: Dictionary = {}
		var ids: Array[String] = n.call("ids")
		for id: String in ids:
			if _roles.has(id):
				role = _roles[id]
				break
		if role.is_empty():
			continue
		n.set("on_use", Callable(load(SELF_PATH) as GDScript, "use_npc").bind(n))
		n.set_meta(HOOK_META, role)
		n_new += 1
	return n_new


## The open window, or null.
static func current(tree: SceneTree) -> Node:
	if tree == null:
		return null
	for n: Node in tree.get_nodes_in_group(GROUP):
		if is_instance_valid(n) and not n.is_queued_for_deletion():
			return n
	return null


## A vendor or trainer NPC was used (E or a right click). Quest business talks first; otherwise the window opens
## (or closes when it is already open for this NPC).
static func use_npc(_player: Node3D, n: Node3D) -> void:
	if n == null or not is_instance_valid(n) or not n.is_inside_tree():
		return
	var tree := n.get_tree()
	var role: Dictionary = n.get_meta(HOOK_META, {})
	var ids: Array[String] = n.call("ids")
	var r := tree.root.get_node_or_null(^"DialogueRunner")
	if r != null:
		if r.has_method("load_data"):
			r.call("load_data")
		if bool(r.call("is_open")):
			var spk: Array = (r.get("conv") as Dictionary).get("speakers", [])
			for id: String in ids:
				if spk.has(id):
					r.call("talk_to", ids, n)
					return
		var c: Dictionary = r.call("build_talk", ids) if r.has_method("build_talk") else {}
		if _quest_business(c):
			var open_now := current(tree)
			if open_now != null:
				open_now.call("close")
			r.call("talk_to", ids, n)
			return
	var w := current(tree)
	if w != null and w.call("npc") == n:
		w.call("close")
		return
	if w != null:
		w.call("close")
	if r != null and bool(r.call("is_open")):
		r.call("close", true)
	open_for(n, role)


static func _quest_business(c: Dictionary) -> bool:
	if c.is_empty():
		return false
	return str(c.get("record", "")) != "" or str(c.get("quest", "")) != "" or str(c.get("key", "")) != ""


## Opens the window for NPC `n` with `role` ({"vendor": id} or {"trainer": id}) on the HUD (its Windows layer), or on
## a layer of its own when no HUD is on screen. Returns the window.
static func open_for(n: Node3D, role: Dictionary) -> Control:
	var w := (load(SELF_PATH) as GDScript).new() as Control
	w.set("vendor_id", str(role.get("vendor", "")))
	w.set("trainer_id", str(role.get("trainer", "")))
	w.set("npc_ref", weakref(n))
	w.call("setup", w.call("window_def"), "")
	var host: Node = null
	var hs := n.get_tree().root.get_node_or_null(^"HudService")
	var roots: Array = hs.get("roots") if hs else []
	for i: int in range(roots.size() - 1, -1, -1):
		var hr: Variant = roots[i]
		if is_instance_valid(hr) and (hr as Node).is_inside_tree():
			host = (hr as Node).get_node_or_null(^"Windows")
			if host != null:
				break
	if host == null:
		var layer := CanvasLayer.new()
		layer.name = "VendorLayer"
		layer.layer = 10
		n.get_tree().root.add_child(layer)
		var holder := Control.new()
		holder.name = "Windows"
		holder.set_anchors_preset(Control.PRESET_FULL_RECT)
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if hs and hs.get("theme") is Theme:
			holder.theme = hs.get("theme") as Theme
		layer.add_child(holder)
		w.set_meta(&"own_layer", layer)
		host = holder
	host.add_child(w)
	w.call("place")
	return w


# --- the window -------------------------------------------------------------------------------------------------------

## The window definition (the same shape as an entry of data/hud/windows.json).
func window_def() -> Dictionary:
	if trainer_id != "":
		var trow := role_row(trainer_id)
		return {"id": "trainer", "title": "%s Trainer" % str(trow.get("class_name", "Class")), "size": [600, 600],
			"tabs": [{"id": "train", "label": "Training", "page": "trainer"}]}
	var vr := role_row(vendor_id)
	return {"id": "vendor", "title": str(vr.get("name", vendor_id)), "size": [600, 620],
		"tabs": [{"id": "buy", "label": "Buy", "page": "vendor_buy"}, {"id": "sell", "label": "Sell", "page": "vendor_sell"},
			{"id": "buyback", "label": "Buy back", "page": "vendor_buyback"}]}


func _ready() -> void:
	super()
	name = "VendorPanel" if trainer_id == "" else "TrainerPanel"
	add_to_group(GROUP)
	closed.connect(func(_id: String) -> void: _shut())
	focused.connect(func(_id: String) -> void: _raise_self())
	var camp := get_node_or_null(^"/root/Campaign")
	if camp and camp.has_signal("profile_left"):
		camp.connect("profile_left", func(_p: String) -> void: close())
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg and reg.has_signal("setting_changed"):
		reg.connect("setting_changed", _on_setting)
	if pad_mode:
		focus_first.call_deferred()


func npc() -> Node3D:
	return npc_ref.get_ref() as Node3D if npc_ref != null else null


## Where it opens: the left side like the other HUD windows (WoW: the merchant frame opens top left).
func place() -> void:
	var area := get_parent_area_size()
	if area.x <= 0.0:
		area = get_viewport_rect().size
	position = Vector2(60.0, clampf(area.y * 0.42 - size.y * 0.5, 20.0, maxf(area.y - size.y, 20.0)))


func _raise_self() -> void:
	var p := get_parent()
	if p != null:
		p.move_child(self, -1)


func _shut() -> void:
	remove_from_group(GROUP)
	var layer: Variant = get_meta(&"own_layer") if has_meta(&"own_layer") else null   # a null default still logs an error
	if layer is Node and is_instance_valid(layer):
		(layer as Node).queue_free()
	else:
		queue_free()


func _process(_delta: float) -> void:
	var n := npc()
	var camp := get_node_or_null(^"/root/Campaign")
	if n == null or not n.is_inside_tree() or (camp != null and not bool(camp.call("is_active"))):
		close()
		return
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null:
		return
	var at: Vector3 = n.call("interact_position") if n.has_method("interact_position") else n.global_position
	var rng: float = float(n.get("range_m")) if n.get("range_m") != null else 3.0
	if at.distance_to(p.global_position + Vector3(0, 1.0, 0)) > rng + CLOSE_EXTRA_M:
		close()


## The page was rebuilt by window_frame: the text size setting and the controller focus come back.
func _rebuild() -> void:
	var had := ""
	if _focus_inside():
		had = str(get_viewport().gui_get_focus_owner().name)
	super()
	_text_scale = _scale_setting()
	if _content != null and not is_equal_approx(_text_scale, 1.0):
		_scale_text(_content, _text_scale)
	if had != "" or (pad_mode and is_inside_tree()):
		_refocus.call_deferred(had)


## Focus goes back to the entry or button of the same name after a rebuild (else to the first one).
func _refocus(control_name: String) -> void:
	if not is_inside_tree() or _focus_inside() or _content == null:
		return
	var c := _content.find_child(control_name, true, false) as Control if control_name != "" else null
	if c != null and c.focus_mode == Control.FOCUS_ALL and c.is_visible_in_tree():
		c.grab_focus()
	else:
		focus_first()


func _scale_setting() -> float:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return float(reg.call("text_scale")) if reg and reg.has_method("text_scale") else 1.0


func _on_setting(id: String, _v: Variant) -> void:
	if id == "text_size":
		refresh()


static func _scale_text(n: Node, s: float) -> void:
	if n is Label or n is Button:
		var c := n as Control
		var fs := c.get_theme_font_size(&"font_size")
		if fs > 0:
			c.add_theme_font_size_override(&"font_size", roundi(float(fs) * s))
	for ch: Node in n.get_children():
		_scale_text(ch, s)


# --- keyboard and controller ------------------------------------------------------------------------------------------

func _focus_inside() -> bool:
	if not is_inside_tree():
		return false
	var f := get_viewport().gui_get_focus_owner()
	return f != null and is_ancestor_of(f)


## The page's entries and buttons that take focus, in page order.
func nav_controls() -> Array[Control]:
	var out: Array[Control] = []
	if _content != null:
		_collect_nav(_content, out)
	return out


func _collect_nav(n: Node, out: Array[Control]) -> void:
	for ch: Node in n.get_children():
		var c := ch as Control
		if c != null and c.is_visible_in_tree() and c.focus_mode == Control.FOCUS_ALL and c is BaseButton and not (c as BaseButton).disabled:
			out.append(c)
		_collect_nav(ch, out)


func focus_first() -> void:
	if not is_inside_tree() or _focus_inside():
		return
	var list := nav_controls()
	if not list.is_empty():
		list[0].grab_focus()


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion:
		if e.is_action_pressed(&"ui_cancel") or (InputMap.has_action(&"menu") and e.is_action_pressed(&"menu")):
			close()
			get_viewport().set_input_as_handled()
			return
	var k := e as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_SPACE and _focus_inside():
		get_viewport().gui_get_focus_owner().release_focus()   # Space is jump: it never presses a focused entry
		return
	var jb := e as InputEventJoypadButton
	if jb != null and jb.pressed and (jb.button_index == JOY_BUTTON_LEFT_SHOULDER or jb.button_index == JOY_BUTTON_RIGHT_SHOULDER):
		_cycle_tab(1 if jb.button_index == JOY_BUTTON_RIGHT_SHOULDER else -1)
		get_viewport().set_input_as_handled()
		return
	if (e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion) and not _focus_inside() \
			and (e.is_action_pressed(&"ui_down") or e.is_action_pressed(&"ui_up")):
		var list := nav_controls()
		if not list.is_empty():
			(list[0] if e.is_action_pressed(&"ui_down") else list[-1]).grab_focus()
			get_viewport().set_input_as_handled()


func _cycle_tab(step: int) -> void:
	var tabs: Array = def.get("tabs", [])
	if tabs.size() < 2:
		return
	var at := 0
	for i: int in tabs.size():
		if str((tabs[i] as Dictionary).get("id", "")) == tab_id:
			at = i
	open_tab(str((tabs[posmod(at + step, tabs.size())] as Dictionary).get("id", "")))


# --- state the pages read and change ----------------------------------------------------------------------------------

## Switches tab (clears the selection and the last message).
func open_tab(id: String) -> void:
	selected = ""
	qty = 1
	message = ""
	confirm_switch = false
	show_tab(id)


func select(id: String) -> void:
	if id != selected:
		qty = 1
		_rid = ""
	selected = id
	confirm_switch = false
	refresh()


func set_qty(n: int) -> void:
	var v := clampi(n, 1, MAX_QTY)
	if v != qty:
		_rid = ""
	qty = v
	refresh()


func _uid() -> String:
	var camp := get_node_or_null(^"/root/Campaign")
	var u := str(camp.call("character_uid")) if camp and camp.has_method("character_uid") else ""
	return u


## One request id per confirmation; a second press within DOUBLE_PRESS_MS repeats it (Vendors then pays nothing again).
func _request_id(op: String) -> String:
	var now := Time.get_ticks_msec()
	if _rid == "" or now - _rid_at_ms > DOUBLE_PRESS_MS:
		_seq += 1
		_rid = "c3-%s-%s-%d-%d" % [op, vendor_id if vendor_id != "" else trainer_id, Time.get_ticks_usec(), _seq]
	_rid_at_ms = now
	return _rid


func _say(ok: bool, text: String) -> void:
	message = text
	message_ok = ok
	var us := get_node_or_null(^"/root/UiState")
	if us:
		if ok:
			us.call("add_chat", "system", text)
		else:
			us.call("push_error", text)
	refresh()


static func reason_text(reason: String) -> String:
	if reason.begins_with("missing "):
		return "You need the exchange item for that."
	return str(REASON_TEXT.get(reason, reason.capitalize() if reason != "" else "That didn't work."))


func _vendors() -> Node:
	return get_node_or_null(^"/root/Vendors")


func _item_name(id: String) -> String:
	var inv := get_node_or_null(^"/root/Inventory")
	var rec: Dictionary = inv.call("item", id) if inv else {}
	return str(rec.get("name", id))


func _price(n: int) -> String:
	var eco := get_node_or_null(^"/root/Economy")
	return str(eco.call("format_copper", n)) if eco else "%d copper" % n


## Buy `qty` of the selected item (the Buy button). {"ok", "reason", ...} from Vendors.buy_copper.
func press_buy() -> Dictionary:
	var v := _vendors()
	if v == null or selected == "":
		last_result = {"ok": false, "reason": "no purse" if v == null else "bad count"}
		_say(false, reason_text(str(last_result["reason"])))
		return last_result
	var r: Dictionary = v.call("buy_copper", vendor_id, selected, qty, _request_id("buy"), _uid())
	last_result = r
	if bool(r.get("duplicate", false)):
		return r
	if bool(r.get("ok", false)):
		_say(true, "Bought %d %s for %s." % [int(r.get("count", qty)), _item_name(selected), _price(int(r.get("spent", 0)))])
	else:
		_say(false, reason_text(str(r.get("reason", ""))))
	return r


## Sell `qty` of the selected item (the Sell button).
func press_sell() -> Dictionary:
	var v := _vendors()
	if v == null or selected == "":
		last_result = {"ok": false, "reason": "no purse" if v == null else "bad count"}
		_say(false, reason_text(str(last_result["reason"])))
		return last_result
	var nm := _item_name(selected)
	var r: Dictionary = v.call("sell_copper", vendor_id, selected, qty, _request_id("sell"), _uid())
	last_result = r
	if bool(r.get("duplicate", false)):
		return r
	if bool(r.get("ok", false)):
		_say(true, "Sold %d %s for %s." % [int(r.get("count", qty)), nm, _price(int(r.get("earned", 0)))])
		var eco := get_node_or_null(^"/root/Economy")
		if eco == null or int(eco.call("count_item", selected, _uid())) <= 0:
			selected = ""
		qty = 1
	else:
		_say(false, reason_text(str(r.get("reason", ""))))
	return r


## Buy back the selected sale (the Buy back button).
func press_buyback() -> Dictionary:
	var v := _vendors()
	if v == null or selected == "":
		last_result = {"ok": false, "reason": "no such buyback"}
		_say(false, reason_text("no such buyback"))
		return last_result
	var r: Dictionary = v.call("buyback", selected, _request_id("buyback"), _uid())
	last_result = r
	if bool(r.get("ok", false)):
		_say(true, "Bought back %d %s for %s." % [int(r.get("count", 0)), _item_name(str(r.get("item", ""))), _price(int(r.get("spent", 0)))])
		selected = ""
	else:
		_say(false, reason_text(str(r.get("reason", ""))))
	return r


func _authority() -> Node:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	return ads.call("combat") as Node if ads and ads.has_method("combat") else null


## The class this trainer teaches ("" when unknown).
func trainer_class() -> String:
	var au := _authority()
	if au == null:
		return ""
	var rows: Array[Dictionary] = au.call("trainers")
	for t: Dictionary in rows:
		if str(t.get("id", "")) == trainer_id:
			return str(t.get("class_id", ""))
	return ""


## Learn one rank of the selected tree technique (the Learn button).
func press_learn() -> Dictionary:
	var au := _authority()
	if au == null or selected == "":
		last_result = {"ok": false, "reason": "no authority" if au == null else "no_trainer"}
		_say(false, reason_text(str(last_result["reason"])))
		return last_result
	var r: Dictionary = au.call("learn", selected)
	last_result = r
	var nm := str((au.call("ability", selected) as Dictionary).get("name", selected))
	if bool(r.get("ok", false)):
		_say(true, "Learned %s (rank %d)." % [nm, int(r.get("rank", 1))])
	else:
		_say(false, reason_text(str(r.get("reason", ""))))
	return r


## The class switch: the first press asks for confirmation (it shows the fee), the second switches.
func press_switch() -> Dictionary:
	var au := _authority()
	var cid := trainer_class()
	if au == null or cid == "":
		last_result = {"ok": false, "reason": "no authority" if au == null else "no_trainer"}
		_say(false, reason_text(str(last_result["reason"])))
		return last_result
	if not confirm_switch:
		confirm_switch = true
		last_result = {"ok": false, "reason": "confirm"}
		message = "Press Switch class again to pay %s." % _price(int(au.call("class_change_fee")))
		message_ok = true
		refresh()
		return last_result
	confirm_switch = false
	var r: Dictionary = au.call("change_class", cid, trainer_id)
	last_result = r
	if bool(r.get("ok", false)):
		_say(true, "You are now a %s. Your class points were refunded (fee %s)." % [str((au.call("class_info", cid) as Dictionary).get("name", cid)), _price(int(r.get("fee", 0)))])
	else:
		_say(false, reason_text(str(r.get("reason", ""))))
	return r
