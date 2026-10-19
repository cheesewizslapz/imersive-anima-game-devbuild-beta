extends PanelContainer
## The one shared tooltip (hud-build, Oct 14, 2026), owned by the HudRoot. Built from the content data only:
## spells (name, cost, range, cast time, cooldown, text), items (name in its rarity colour, binding, slot, stats in
## white or green, flavour text, price, tier name) and auras (name, text, time left). Layout B pins it bottom-right
## (above the menu buttons); Layout A shows it next to whatever the mouse is over.

const U := preload("res://scripts/hud/widgets/hud_util.gd")

var kind: String = ""
var id: String = ""
var _title: Label
var _body: RichTextLabel


func _ready() -> void:
	theme_type_variation = "HudTooltip"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_title = Label.new()
	_title.theme_type_variation = "HudTitle"
	box.add_child(_title)
	_body = RichTextLabel.new()
	_body.bbcode_enabled = true
	_body.fit_content = true
	_body.scroll_active = false
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.custom_minimum_size = Vector2(280, 0)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_body)


func _hex(name_: String) -> String:
	return get_theme_color(name_, "HudColors").to_html(false)


func show_for(k: String, i: String) -> void:
	kind = k
	id = i
	var def: Dictionary = UiContent.get_def(k, i)
	if def.is_empty():
		visible = false
		return
	_title.text = str(def.get("name", i))
	var lines: Array[String] = []
	match k:
		"spell":
			_title.theme_type_variation = "HudTitle"
			lines = spell_lines(def)
		"item":
			_title.theme_type_variation = "HudTitle_r%d" % clampi(int(def.get("rarity", 1)), 0, 5)
			lines = item_lines(def)
		"aura":
			_title.theme_type_variation = "HudTitle"
			lines = aura_lines(def)
	_body.text = "\n".join(lines)
	visible = true
	reset_size()


func spell_lines(def: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var cost: Dictionary = def.get("cost", {})
	var a := int(cost.get("amount", 0))
	var left := "%d %s" % [a, str(cost.get("resource", "mana")).capitalize()] if a > 0 else ""
	var rng := float(def.get("range", 0.0))
	var right := str(def.get("range_text", "")) if def.has("range_text") else ("%d m range" % int(rng) if rng > 0.0 else "Self")
	if left != "" or right != "":
		out.append(_pair(left, right) if left != "" else right)
	var ct := float(def.get("cast_time", 0.0))
	var cd := float(def.get("cooldown", 0.0))
	var cast_t := "%.1f s cast" % ct if ct > 0.0 else "Instant"
	out.append(_pair(cast_t, "%s cooldown" % _secs(cd)) if cd > 0.0 else cast_t)
	var left_now := UiState.cooldown_left(str(def.get("id", "")))
	if left_now > 0.0:
		out.append("[color=#%s]Ready in %s[/color]" % [_hex("error_text"), U.short_time(left_now)])
	var text := UiContent.fill_text(def)
	if text != "":
		out.append("[color=#%s]%s[/color]" % [_hex("title_gold"), text])
	if str(def.get("source", "")) == "game":
		out.append("[color=#%s]Game ability (from the skill book)[/color]" % _hex("text_dim"))
	return out


## Two things on one line: one on the left, one on the right (a two-column table that fills the width).
static func _pair(a: String, b: String) -> String:
	return "[table=2][cell expand=1]%s[/cell][cell]%s[/cell][/table]" % [a, b]


static func _secs(s: float) -> String:
	if s >= 60.0:
		return "%d min" % roundi(s / 60.0)
	return "%s s" % (str(int(s)) if is_equal_approx(s, roundf(s)) else "%.1f" % s)


func item_lines(def: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if str(def.get("binding", "")) != "":
		out.append(str(def["binding"]))
	if str(def.get("slot", "")) != "":
		out.append(str(def["slot"]))
	for st: Variant in def.get("stats", []):
		var sd: Dictionary = st
		var tone := str(sd.get("tone", "white"))
		var c := _hex("friendly") if tone in ["green", "use"] else _hex("text")
		out.append("[color=#%s]%s[/color]" % [c, str(sd.get("text", ""))])
	if str(def.get("flavor", "")) != "":
		out.append("[color=#%s]\"%s\"[/color]" % [_hex("title_gold"), str(def["flavor"])])
	var tier := HudService.rarity_name(int(def.get("rarity", 1)))
	var price := int(def.get("price", 0))
	out.append(_pair("[color=#%s]%s[/color]" % [_hex("text_dim"), tier], ("Sells for %d coins" % price) if price > 0 else ""))
	return out


func aura_lines(def: Dictionary) -> Array[String]:
	var out: Array[String] = []
	out.append(str(def.get("desc", "")))
	out.append("[color=#%s]%s[/color]" % [_hex("hostile" if str(def.get("kind", "")) == "debuff" else "friendly"), str(def.get("kind", "buff")).capitalize()])
	return out
