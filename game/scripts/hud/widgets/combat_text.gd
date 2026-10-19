extends Control
## Floating combat numbers (hud-build, Layout A, Oct 14, 2026): a fixed pool of 32 labels, reused (never made and
## thrown away per hit), floating up and fading over 1.2 s. Damage white, heals green, big hits larger and gold.
## A number appears over its unit's nameplate spot when the unit has one, else near the middle of the screen.

const POOL := 32

var _pool: Array[Label] = []
var _next: int = 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in POOL:
		var l := Label.new()
		l.theme_type_variation = "HudCombat"
		l.visible = false
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(160, 40)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)
		_pool.append(l)
	UiState.combat_event.connect(spawn)


func spawn(ev: Dictionary) -> void:
	var l := _pool[_next]
	_next = (_next + 1) % POOL
	var kind := str(ev.get("kind", "damage"))
	var amt := int(float(ev.get("amount", 0.0)))
	l.text = ("+%d" % amt) if kind == "heal" else str(amt)
	var colour := get_theme_color("health" if kind == "heal" else ("border_gold_bright" if kind == "crit" else "text"), "HudColors")
	l.modulate = colour
	l.scale = Vector2.ONE * (1.5 if kind == "crit" else 1.0)
	var uid := str(ev.get("unit", "target"))
	var sp: Variant = UiState.screen_pos.get(uid, null)
	var base := Vector2(size.x * 0.5, size.y * 0.42) if uid != "player" else Vector2(size.x * 0.5, size.y * 0.62)
	if sp is Vector2:
		base = sp as Vector2
	var jitter := Vector2(randf_range(-40.0, 40.0), randf_range(-10.0, 10.0))
	l.pivot_offset = l.size * 0.5
	l.position = base + jitter - l.size * 0.5
	l.visible = true
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 70.0, 1.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 1.2).set_delay(0.3)
	tw.chain().tween_callback(func() -> void: l.visible = false)


func active_count() -> int:
	var n := 0
	for l: Label in _pool:
		if l.visible:
			n += 1
	return n
