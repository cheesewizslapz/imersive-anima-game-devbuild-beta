extends CanvasLayer
## Combo meter (build lead, Oct 15 overnight): a flame-lit hit counter and style rank on the right of the screen.
## Every landed hit adds style; a new move, an ability, an air hit or a heavy hit adds more. Style drains after a short
## pause and the combo ends after COMBO_GAP seconds without a hit; taking a hit halves the style and ends the combo.
## Ranks: D Spark, C Kindle, B Blaze, A Inferno, S Eternal, then GODLIKE. Reduce Motion: no pop, just a colour flash.
## player_combat.gd adds it; it reads only the combat node's signals, so it never changes a fight.

signal style_added(amount: float)   ## every hit's style (the Trial of Flame scores with it)

const COMBO_GAP := 3.0
const DRAIN_AFTER := 1.2
const DRAIN_PER_S := 45.0
const RANKS := [   # [min style, letter, word, colour]
	[0.0, "D", "Spark", Color(0.72, 0.62, 0.9)],
	[60.0, "C", "Kindle", Color(1.0, 0.82, 0.45)],
	[150.0, "B", "Blaze", Color(1.0, 0.62, 0.22)],
	[280.0, "A", "Inferno", Color(1.0, 0.42, 0.12)],
	[450.0, "S", "Eternal", Color(1.0, 0.25, 0.1)],
	[700.0, "GODLIKE", "", Color(1.0, 0.92, 0.6)],
]

var combat: Node
var style := 0.0
var hits := 0
var best := 0
var rank := -1
var peak_rank := 0   ## the highest rank reached this session (tests read it)
var _since := 99.0
var _last_move := ""
var _flash := 0.0
var _box: Control
var _letter: Label
var _word: Label
var _count: Label
var _bar: ProgressBar
var _best_l: Label


func setup(c: Node) -> void:
	combat = c
	c.connect("hit_landed", _on_hit)
	if c.has_signal("took_hit"):
		c.connect("took_hit", _on_hurt)


func _ready() -> void:
	layer = 4
	_box = Control.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.anchor_left = 1.0
	_box.anchor_right = 1.0
	_box.anchor_top = 0.40
	_box.anchor_bottom = 0.40
	_box.offset_left = -250.0
	_box.offset_right = -24.0
	_box.offset_bottom = 170.0
	_box.pivot_offset = Vector2(226.0, 60.0)
	add_child(_box)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(v)
	_letter = _label(84, HORIZONTAL_ALIGNMENT_RIGHT)
	_word = _label(22, HORIZONTAL_ALIGNMENT_RIGHT)
	_count = _label(30, HORIZONTAL_ALIGNMENT_RIGHT)
	for l: Label in [_letter, _word, _count]:
		v.add_child(l)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(0, 6)
	_bar.max_value = 1.0
	_bar.step = 0.001
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.06, 0.16, 0.7)
	bg.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0, 0.5, 0.15)
	fill.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("background", bg)
	_bar.add_theme_stylebox_override("fill", fill)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_bar)
	_best_l = _label(15, HORIZONTAL_ALIGNMENT_RIGHT)
	_best_l.modulate = Color(0.75, 0.72, 0.9, 0.85)
	v.add_child(_best_l)
	_box.modulate.a = 0.0


func _label(sz: int, al: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.horizontal_alignment = al
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_constant_override("outline_size", maxi(6, int(sz / 6.0)))
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.12, 0.95))
	l.add_theme_color_override("font_shadow_color", Color(1.0, 0.35, 0.05, 0.45))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_constant_override("shadow_outline_size", maxi(10, int(sz / 3.0)))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _on_hit(_t: Node, hit: Dictionary) -> void:
	if not _enabled():
		return
	var add := 10.0
	var mid := str(combat.get("move_id")) if combat else ""
	if mid != "" and mid != _last_move:
		add += 14.0
	if mid.begins_with("wo_") or mid.begins_with("ability") or mid == "x_slash":
		add += 10.0
	if str(hit.get("kind", "light")) != "light":
		add += 6.0
	var pl := combat.get("player") as CharacterBody3D if combat else null
	if pl and not pl.is_on_floor():
		add += 10.0
	_last_move = mid
	hits += 1
	best = maxi(best, hits)
	var gained := add * (1.0 + minf(hits, 60) * 0.01)
	style = minf(style + gained, 999.0)
	style_added.emit(gained)
	_since = 0.0
	_refresh()


func _on_hurt(_amount: float) -> void:
	if hits == 0 and style <= 0.0:
		return
	style *= 0.5
	hits = 0
	_moments.clear()
	_last_move = ""
	_refresh()


func rank_of(s: float) -> int:
	var r := 0
	for i: int in RANKS.size():
		if s >= float(RANKS[i][0]):
			r = i
	return r


func _refresh() -> void:
	var r := rank_of(style)
	if r > rank and hits > 0:
		_flash = 1.0
		if not _reduce_motion():
			_box.scale = Vector2.ONE * 1.25
		if r >= RANKS.size() - 2:
			_rank_moment(r)
	rank = r
	peak_rank = maxi(peak_rank, r)
	var c: Color = RANKS[r][3]
	_letter.text = str(RANKS[r][1])
	_letter.add_theme_font_size_override("font_size", 58 if r == RANKS.size() - 1 else 84)
	_word.text = str(RANKS[r][2])
	_count.text = ("%d HITS" % hits) if hits > 1 else ("1 HIT" if hits == 1 else "")
	_best_l.text = "best combo %d" % best if best > 1 else ""
	_letter.add_theme_color_override("font_color", c)
	_word.add_theme_color_override("font_color", c.lightened(0.25))
	_count.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85))
	var lo := float(RANKS[r][0])
	var hi := float(RANKS[mini(r + 1, RANKS.size() - 1)][0])
	_bar.value = 1.0 if hi <= lo else clampf((style - lo) / (hi - lo), 0.0, 1.0)
	(_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = c


func _process(delta: float) -> void:
	_since += delta
	if _since > DRAIN_AFTER and style > 0.0:
		style = maxf(style - DRAIN_PER_S * delta, 0.0)
		if _since > COMBO_GAP:
			hits = 0
			_moments.clear()
		_refresh()
	var shown := hits > 0 or style > 0.5
	_box.modulate.a = move_toward(_box.modulate.a, 1.0 if shown and _enabled() else 0.0, delta * (6.0 if shown else 2.0))
	_box.scale = _box.scale.lerp(Vector2.ONE, minf(1.0, delta * 12.0))
	if _flash > 0.0:
		_flash = maxf(_flash - delta * 2.5, 0.0)
		_letter.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.4, 1.1), _flash)


## Oct 15 overnight: reaching S or GODLIKE is a moment: a flame burst at his feet; GODLIKE also posts a big banner
## and (unless Reduce Motion is on) slows time for a beat. Once per combo per rank.
var _moments: Dictionary = {}
const FLAME := preload("res://scripts/combat/flame_fx.gd")

func _rank_moment(r: int) -> void:
	if _moments.has(r):
		return
	_moments[r] = true
	var pl := combat.get("player") as Node3D if combat else null
	var root := get_tree().current_scene if get_tree().current_scene else get_tree().root
	if pl:
		FLAME.burst(root, pl.global_position, 2.6 if r < RANKS.size() - 1 else 3.6, 1.4 if r < RANKS.size() - 1 else 2.2, 0.9)
	if r == RANKS.size() - 1:
		var nt := get_node_or_null(^"/root/Notify")
		if nt:
			nt.call("post", "banner", "GODLIKE", {"big": true, "seconds": 2.2, "key": "combo_godlike"})
		if not _reduce_motion():
			Engine.time_scale = 0.35
			get_tree().create_timer(0.35, true, false, true).timeout.connect(Engine.set.bind(&"time_scale", 1.0))   # bound to the engine, so it runs even if this node is gone


func _enabled() -> bool:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return reg == null or not bool(reg.call("has_setting", "combo_meter")) or bool(reg.call("get_value", "combo_meter"))


func _reduce_motion() -> bool:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return reg != null and bool(reg.call("get_value", "reduce_motion"))
