extends Control
## The HUD gallery (hud-build, Oct 14, 2026): every HUD widget on one screen, in its different states, fed by
## fake state. The design playground and the test bed: change data/hud/theme_tokens.json and every piece here
## changes with it. Open this scene and press F6 in the editor. Scroll with the mouse wheel.
## States shown: unit frames (normal, elite, boss, low health, dead, compact), action buttons (empty, ready,
## cooling down, global cooldown, not enough mana, no target, proc glow, item with a count), the cast bar,
## tooltips for a spell, an aura and every item tier, buff and debuff rows, the minimap, quests, chat with 500 lines,
## the XP bar, menu buttons, bag slots, the loot alert and a nameplate.

const W := {
	"unit_frame": preload("res://scripts/hud/widgets/unit_frame.gd"),
	"action_button": preload("res://scripts/hud/widgets/action_button.gd"),
	"cast_bar": preload("res://scripts/hud/widgets/cast_bar.gd"),
	"xp_bar": preload("res://scripts/hud/widgets/xp_bar.gd"),
	"minimap": preload("res://scripts/hud/widgets/minimap.gd"),
	"quest_tracker": preload("res://scripts/hud/widgets/quest_tracker.gd"),
	"chat": preload("res://scripts/hud/widgets/chat_frame.gd"),
	"micro_menu": preload("res://scripts/hud/widgets/micro_menu.gd"),
	"aura_row": preload("res://scripts/hud/widgets/aura_row.gd"),
	"bag_bar": preload("res://scripts/hud/widgets/bag_bar.gd"),
	"loot_alert": preload("res://scripts/hud/widgets/loot_alert.gd"),
	"tooltip": preload("res://scripts/hud/widgets/tooltip_panel.gd"),
}

var root: Control
var _flow: HFlowContainer
var _states: HBoxContainer


static func make_state() -> void:
	UiState.load_demo()
	for pair: Array in [
			["g_low", {"name": "Low health", "level": 12, "hp": 90, "hp_max": 520, "power": 40, "power_max": 340, "power_kind": "mana", "reaction": "friendly"}],
			["g_dead", {"name": "Fallen ally", "level": 10, "hp": 0, "hp_max": 400, "power": 0, "power_max": 100, "power_kind": "energy", "reaction": "friendly", "dead": true}],
			["g_boss", {"name": "Hollowmaw Warden", "level": 20, "hp": 18000, "hp_max": 24000, "power": 50, "power_max": 100, "power_kind": "rage", "reaction": "hostile", "rank": "boss"}],
			["g_neutral", {"name": "Wandering Trader", "level": 15, "hp": 800, "hp_max": 800, "power": 0, "power_max": 0, "reaction": "neutral"}],
			["g_poor", {"name": "Out of mana", "level": 12, "hp": 520, "hp_max": 520, "power": 5, "power_max": 340, "power_kind": "mana", "reaction": "friendly"}]]:
		UiState.set_unit(str(pair[0]), pair[1])
	# one item of the top tier, only for the gallery (the shipped items stop at tier 4)
	(UiContent.defs["items"] as Dictionary)["g_tier5"] = {"id": "g_tier5", "name": "Crown of the First Dawn", "icon": "res://assets/ui/icons/boss_trinkets/" + _first_icon("res://assets/ui/icons/boss_trinkets"),
		"rarity": 5, "slot": "Head", "binding": "Binds when picked up", "stats": [{"text": "+40 Spirit", "tone": "white"}, {"text": "Your spells cost 10% less", "tone": "green"}], "flavor": "Gallery sample.", "price": 9000, "source": "gallery"}
	UiState.set_slot("g_states", 0, {})
	UiState.set_slot("g_states", 1, {"type": "spell", "id": "quick_strike"})
	UiState.set_slot("g_states", 2, {"type": "spell", "id": "cyclone_spin"})
	UiState.set_slot("g_states", 3, {"type": "spell", "id": "ember_bolt"})
	UiState.set_slot("g_states", 4, {"type": "spell", "id": "mend"})
	UiState.set_slot("g_states", 5, {"type": "spell", "id": "shadow_step"})
	UiState.set_slot("g_states", 6, {"type": "item", "id": "red_potion"})
	UiState.set_slot("g_states", 7, {"type": "item", "id": "moon_charm"})
	UiState.start_cooldown("cyclone_spin", 8.0)
	UiState.start_cooldown("mend", 600.0)
	UiState.start_gcd(30.0)
	for i: int in 500:
		UiState.add_chat(["say", "party", "combat", "system", "whisper"][i % 5], "Gallery chat line %d: the quick fox jumps over the lazy moss." % (i + 1))


static func _first_icon(dir: String) -> String:
	var d := DirAccess.open(dir)
	if d == null:
		return ""
	for f: String in d.get_files():
		if f.get_extension() == "png":
			return f
	return ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.11, 0.13, 0.12)
	add_child(bg)
	make_state()
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = HudService.theme
	HudService.theme_changed.connect(_on_theme)
	add_child(root)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 20)
	scroll.add_child(margin)
	_flow = HFlowContainer.new()
	_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flow.add_theme_constant_override("h_separation", 22)
	_flow.add_theme_constant_override("v_separation", 18)
	margin.add_child(_flow)
	_title("HUD gallery: every widget, every state (fake data). Theme: data/hud/theme_tokens.json")
	for u: Array in [["player", false, false], ["target", true, false], ["g_boss", true, false], ["g_low", false, false], ["g_dead", false, false], ["g_neutral", true, false], ["party2", false, true], ["party3", false, true]]:
		_card(str(u[0]), _w("unit_frame", {"unit": str(u[0]), "mirrored": bool(u[1]), "compact": bool(u[2])}))
	var states := HBoxContainer.new()
	states.add_theme_constant_override("separation", 10)
	var names: Array[String] = ["empty", "global cd", "cooldown", "global cd", "10 min cd", "off the GCD", "item x7", "item"]
	for i: int in 8:
		var col := VBoxContainer.new()
		var b: Control = W["action_button"].new()
		b.set("bar_id", "g_states")
		b.set("index", i)
		b.set("key_text", str(i + 1))
		b.set("px", 52.0)
		if i == 1:
			b.set("proc", true)
		col.add_child(b)
		var l := Label.new()
		l.theme_type_variation = "HudDim"
		l.text = names[i] + (" + proc" if i == 1 else "")
		col.add_child(l)
		states.add_child(col)
	_states = states
	HudService.tick.connect(_on_tick)
	_card("action buttons", states)
	_card("cast bar", _w("cast_bar", {"unit": "player"}))
	UiState.start_cast("player", "ember_bolt", 1.8, 0.7)
	for k: Array in [["spell", "frost_lance"], ["spell", "ember_bolt"], ["aura", "chilled"], ["item", "logs"], ["item", "red_potion"], ["item", "pouch"], ["item", "moon_charm"], ["item", "cosmic_chest"], ["item", "g_tier5"]]:
		var tp: PanelContainer = W["tooltip"].new()
		_card("tooltip: %s %s" % [str(k[0]), str(k[1])], tp)
		tp.call_deferred("show_for", str(k[0]), str(k[1]))
	_card("buffs", _w("aura_row", {"unit": "player", "kind": "buff"}))
	_card("debuffs", _w("aura_row", {"unit": "player", "kind": "debuff"}))
	_card("target debuffs", _w("aura_row", {"unit": "target", "kind": "debuff"}))
	_card("minimap", _w("minimap", {}))
	_card("quests", _w("quest_tracker", {}))
	_card("chat (500 lines kept)", _w("chat", {}))
	var xp: Control = _w("xp_bar", {})
	xp.custom_minimum_size = Vector2(900, 14)
	_card("XP bar", xp)
	_card("menu buttons", _w("micro_menu", {"buttons": ["character", "bags", "spellbook", "skills", "quests", "map", "menu"]}))
	_card("bag slots", _w("bag_bar", {}))
	var la: Control = _w("loot_alert", {})
	_card("loot alert", la)
	la.call_deferred("show_loot", {"item": "cosmic_chest", "count": 1})


func _on_theme() -> void:
	root.theme = HudService.theme


func _on_tick(_t: float) -> void:
	if _states:
		for c: Node in _states.get_children():
			(c.get_child(0) as Control).queue_redraw()


func _w(kind: String, opts: Dictionary) -> Control:
	var w: Control = W[kind].new()
	if w.has_method("setup"):
		w.call("setup", opts)
	return w


func _title(t: String) -> void:
	var l := Label.new()
	l.theme_type_variation = "HudTitle"
	l.text = t
	l.custom_minimum_size.x = 1800
	_flow.add_child(l)


func _card(caption: String, w: Control) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var l := Label.new()
	l.theme_type_variation = "HudDim"
	l.text = caption
	box.add_child(l)
	box.add_child(w)
	_flow.add_child(box)
