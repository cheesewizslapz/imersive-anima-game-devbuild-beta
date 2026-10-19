extends RefCounted
## Every look decision of the Character screen in one place (charscreen, Oct 12, 2026). The layout lives in
## scenes/ui/character_screen.tscn; the logic (character_screen.gd, turntable.gd, body_chooser.gd) only names the
## type variations and reads the constants below, so a re-skin edits this file and the scene, never the logic.
## Placeholder look: the game's menu theme (themes/menu_theme.gd: teal / gold / ink) plus a few variations here.

# --- colours (the picker's teal / gold / ink) ---
const TEAL := Color(0.25, 0.94, 0.85)
const GOLD := Color(1.0, 0.83, 0.42)
const INK := Color(0.02, 0.03, 0.08)
const MUTED := Color(0.64, 0.72, 0.82)
const SLOT_BG := Color(0.08, 0.1, 0.14, 0.95)
const SLOT_BG_HOT := Color(0.12, 0.2, 0.24, 0.98)
const LATER := Color(1.0, 0.62, 0.35)

# --- sizes (px at 1080p; the menu theme scales the text) ---
const SIDE_W := 400.0
const SLOT_SIZE := Vector2(122, 117)        ## v4.0: the gear doll's slot card, the kit frame at a uniform 1.15x (never 9-sliced);
                                            ## 8 fit in one column under the top bar at 1080 lines
const SLOT_PIC := 26.0
## v4.0 (bugs40): the frame's own parchment area (item_slot_ui.png, 106x102: x 20..86, y 32..88) at that scale; the
## slot's name, picture and state text are laid inside it so the frame art never draws over them.
const SLOT_SAFE := [23, 37, 23, 16]
const ITEM_SIZE := Vector2(86, 84)
const PORTRAIT := Vector2(128, 340)         ## the roster's tall portrait cards (look B)
const PORTRAIT_PIC := Vector2(100, 250)
const PORTRAIT_RAISE := 18.0                ## the selected card stands this much higher
const BAG_VIEW_INSET := 800.0               ## the Bag tab: the stage keeps to the left of the big panel
const ITEM_COLUMNS := 3
const ROW_H := 54.0
const RECORD_VALUE_W := 180.0
const SWATCH := Vector2(44, 44)
const VIEW_PX := Vector2i(720, 820)

# --- aura presets (the first is the body's own) ---
const AURA_PRESETS: Array[Color] = [Color(1.0, 0.78, 0.25), Color(0.25, 0.94, 0.85), Color(0.62, 0.3, 1.0),
	Color(1.0, 0.3, 0.35), Color(0.35, 1.0, 0.45), Color(0.4, 0.6, 1.0)]
const AURA_SAT := 0.75
const AURA_VAL := 1.0

# --- the 3D view ---
const VIEW_AMBIENT := Color(0.75, 0.68, 0.6)
const VIEW_AMBIENT_ENERGY := 0.9
const VIEW_SUN_ENERGY := 1.3
const VIEW_RIM := Color(1.0, 0.85, 0.6)   ## warm daylight on look B
const VIEW_RIM_ENERGY := 0.6
const VIEW_FOV := 32.0
const VIEW_DIST := 2.4          ## camera distance in body heights (look B: the character stands large)
const VIEW_LOOK_Y := 0.04        ## the point it looks at, in body heights above the middle
const VIEW_LOW := 0.12           ## the camera sits this much lower than that point (a low, heroic angle)
const VIEW_SPIN := 0.35          ## rad/s until the player drags it
const VIEW_ZOOM_MIN := 0.55
const VIEW_ZOOM_MAX := 1.6
const STAGE_FACING := 0.35       ## the default three-quarter view (also in the roster's defaults)
const SIT_AFTER_S := 20.0        ## no input this long: the character sits (or idles slower)
const SIT_CLIP := "Sitting_Idle"
const SLOW_IDLE := 0.55
const POSES: Array[String] = ["Idle", "combat_idle", "Idle_FoldArms", "Sword_Idle", "Idle_Shield", "Spell_Simple_Idle", "Idle_Talking", "Idle_Lantern", "Pistol_Idle", "Crouch_Idle", "Zombie_Idle"]
const COMPANION_SIDE := 0.5     ## the companion stands this many body heights to the character's side
const GROUP_SPACING := 0.8       ## group view: gap between characters, in body heights
const GROUP_ARC := 0.35          ## how far the ends of the row step back
const GROUP_MAX_H := 2.6
# the card maker (look B portrait card, no stats)
const CARD_PX := Vector2i(360, 560)
const CARD_PIC_RECT := Rect2(28, 30, 304, 420)
const CARD_NAME_RECT := Rect2(30, 456, 300, 40)
const CARD_SIGIL_RECT := Rect2(150, 496, 60, 52)
const CARD_FRAME := "res://assets/ui/kit_b/portrait_card.png"
const CARD_FRAME_MARGIN := 46
const SIGILS: Array[String] = ["res://assets/ui/kit_b/medallion_1_ui.png", "res://assets/ui/kit_b/medallion_2_ui.png", "res://assets/ui/kit_b/medallion_3_ui.png"]
const CARD_SAVED := "Card saved: %s (the roster card uses it)."
const CARD_FAILED := "No picture to make a card from here."
# photo mode: [name, tint, saturation, contrast, sepia]; frames: none, gold panel, card frame, divider bars, vignette
const PHOTO_FILTERS: Array = [["No filter", Vector3(1, 1, 1), 1.0, 1.0, 0.0], ["Warm", Vector3(1.08, 1.0, 0.86), 1.1, 1.02, 0.0],
	["Cool", Vector3(0.88, 0.98, 1.1), 1.0, 1.02, 0.0], ["Mono", Vector3(1, 1, 1), 0.0, 1.1, 0.0], ["Sepia", Vector3(1, 1, 1), 1.0, 1.0, 0.85],
	["Vivid", Vector3(1, 1, 1), 1.45, 1.12, 0.0]]
const PHOTO_FRAMES: Array[String] = ["No frame", "Gold frame", "Card frame", "Ribbon bars", "Vignette"]
const PHOTO_FRAME_TEX: Array[String] = ["", "res://assets/ui/kit_b/panel.png", "res://assets/ui/kit_b/portrait_card.png", "res://assets/ui/kit_b/divider_ui.png", ""]
const PHOTO_FRAME_MARGIN: Array[int] = [0, 70, 50, 0, 0]
const PHOTO_VIGNETTE := Color(0.1, 0.04, 0.02, 0.75)
const PHOTO_BLUR := 2.5
const PHOTO_BAR_W := 1000.0
const PICKUP_GLOW := 1.6
# the Bag tab
const BAG_COLUMNS := 5
const BAG_CARD_SIZE := Vector2(116, 112)
const BAG_SLOT_SIZE := Vector2(52, 52)
const BAG_PREVIEW_FRAME := "res://assets/ui/kit_b/portrait_card_selected.png"
const BAG_DROP_MAX_PICKUPS := 5
const NO_COMPANION := "No companion"
const EXPLORED_TEXT := "%d %% explored"
## Where the live-world stage stands, per scene: [x, z, start angle]: a sunny hub clearing with flowers ahead and trees
## beyond (picked from data/flora_near.json: no tree within 7 m of the camera line, ~8 flowers and ~12 trees in view).
const STAGE_SPOTS: Dictionary = {"hub_main": [16.0, 40.0, 0.0]}
const STAGE_SWAY := 0.45          ## rad: the camera drifts this far to each side of its start angle
const BACKDROP_NAMES: Dictionary = {"world": "Live world", "home": "Home world picture", "photo": "A game photo", "random": "Random"}
# petals and light motes drifting in front of the backdrop (Settings: "Petals on the Character screen")
const PETAL_COLOURS: Array[Color] = [Color(1.0, 0.72, 0.78, 0.85), Color(1.0, 0.9, 0.7, 0.8), Color(1.0, 1.0, 0.85, 0.55)]
const PETAL_AMOUNT := 28
const PETAL_LIFETIME := 14.0
const PETAL_SIZE := Vector2(0.5, 1.1)         ## a taller body stands in scaled to this height in the row

# --- the picker grid and the body chooser (v4.0: look B) ---
const PICK_CARD := Vector2(160, 252)      ## the portrait card (120x189) at a uniform 4/3
const PICK_SAFE := [22, 32, 24, 33]       ## its parchment area at that scale (native x 16..102, y 24..164)
const PICK_THUMB_H := 128.0

# --- the body chooser and the layer ---
const CHOOSER_LAYER := 90
const CHOOSER_TITLE := "CHOOSE A BODY"
const CHOOSER_SCREEN_BUTTON := "CHARACTER SCREEN (%s)"

# --- words the logic shows ---
const LATER_MARK := "3D later"
const HAS_3D_MARK := "3D"
const EMPTY_SLOT := "empty"
const ANIMS: Array = [["Idle", "idle"], ["Walk", "walk"], ["Jog_Fwd", "run"], ["Sprint", "sprint"],
	["#light", "light combo"], ["#heavy", "heavy"], ["Dance", "dance"], ["Yes", "nod"], ["Idle_FoldArms", "fold arms"],
	# Oct 15 overnight: a body's own pose-sheet moves (shown only on bodies that have them), and all of them in a row
	["combat_idle", "guard"], ["chiburi", "flick"], ["xslash", "X-Slash"], ["twin_fang", "Twin Fang"], ["emberstep", "Emberstep"], ["chain_snare", "Chain Snare"],
	["cinder_cyclone", "Cinder Cyclone"], ["#ashfall", "Ashfall"], ["#abilities", "showcase"]]
## Oct 15 overnight: the own-clip moves "#abilities" plays one after the other (those the body has)
const SHOWCASE: Array[String] = ["xslash", "twin_fang", "emberstep", "chain_snare", "cinder_cyclone", "ashfall_air", "ashfall_land"]


## The screen's own theme, look B "anime adventure" (Tyler, Oct 12): the cut UI kit (assets/ui/kit_b/*_ui.png, made by
## tools/ui/cut_kit.py) as 9-slice frames (corners keep their pixels, the middle stretches), dark ink on parchment,
## cream text on the deep-red tab and Play button. Base types are overridden here so nothing falls back to the
## cold-glass menu theme; every variation the logic and the scene name is defined below.
const KIT := "res://assets/ui/kit_b/%s_ui.png"
const KitFrame := preload("res://scripts/character/kit_frame.gd")
const StartVoid := preload("res://scripts/ui/start_void_look.gd")

## Oct 15, 2026 (build lead; Tyler: "just go through all interfaces", every screen in the HUD's void glass look).
## true: the Character screen, its tabs, the menus (pause, Settings, Controls, Save / Load, dialogs), toasts, the skill
## book and the target frame all take the void glass frames, buttons and colours (start_void_look.gd). false: look B
## (parchment and gold) comes back exactly as before. The colour names below keep their old meaning ("ink" = body
## text, "gold" = a frame rim, "red" = an accent), so every script that reads them follows the switch.
const VOID_LOOK := true
const V_TEXT := Color(0.85, 0.87, 0.94)
const V_DIM := Color(0.58, 0.6, 0.72)
const V_TITLE := Color(0.76, 0.8, 0.98)
const V_ACCENT := Color(0.7, 0.52, 1.0)
const V_RIM := Color(0.44, 0.54, 0.96)
const V_GLASS := Color(0.035, 0.03, 0.08, 0.93)

const INK_B := V_TEXT if VOID_LOOK else Color(0.27, 0.16, 0.09)
const INK_DIM := V_DIM if VOID_LOOK else Color(0.45, 0.33, 0.22)
const CREAM := Color(0.92, 0.94, 1.0) if VOID_LOOK else Color(1.0, 0.95, 0.84)
const RED := V_ACCENT if VOID_LOOK else Color(0.62, 0.08, 0.1)
const GOLD_B := V_RIM if VOID_LOOK else Color(0.86, 0.64, 0.24)
const LATER_B := Color(1.0, 0.62, 0.35) if VOID_LOOK else Color(0.72, 0.28, 0.08)
const HAS3D_B := Color(0.3, 0.92, 0.85) if VOID_LOOK else Color(0.1, 0.45, 0.42)
## surfaces the other scripts draw themselves (toasts, the target frame, the skill book's pages, rows, bars)
const PAPER_BG := V_GLASS if VOID_LOOK else Color(1.0, 0.95, 0.84, 0.94)
const PAGE_BG := Color(0.045, 0.04, 0.1, 0.97) if VOID_LOOK else Color(0.98, 0.93, 0.8)
const COVER_BG := Color(0.09, 0.06, 0.2) if VOID_LOOK else Color(0.55, 0.08, 0.09)
const ROW_BG := Color(1.0, 1.0, 1.0, 0.05) if VOID_LOOK else Color(1.0, 0.96, 0.86)
const BAR_BG := Color(0.09, 0.09, 0.18, 0.85) if VOID_LOOK else Color(0.3, 0.2, 0.12, 0.6)
const BAR_FILL := V_ACCENT if VOID_LOOK else Color(0.78, 0.12, 0.1)
const HP_FILL := Color(0.86, 0.2, 0.22)
const HILITE := Color(0.55, 0.45, 1.0, 0.25) if VOID_LOOK else Color(1.0, 0.85, 0.45, 0.35)
const LOCKED_TEXT := Color(0.45, 0.46, 0.56) if VOID_LOOK else Color(0.55, 0.5, 0.45)


## The HUD's live Theme (HudService builds it from data/hud/theme_tokens.json), or null outside the game.
static func _hud() -> Theme:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	var hs := tree.root.get_node_or_null(^"HudService")
	return hs.get("theme") as Theme if hs else null


## A void glass panel box (the HUD's window frame), with at least `margin` px of content margin. A flat glass box
## when the HUD theme is not there (tests, tools).
static func glass_box(margin: float = 12.0, rim: Color = V_RIM) -> StyleBox:
	var h := _hud()
	var sb: StyleBox
	if h and h.has_stylebox("panel", "HudWindow"):
		sb = h.get_stylebox("panel", "HudWindow").duplicate() as StyleBox
	else:
		var f := StyleBoxFlat.new()
		f.bg_color = V_GLASS
		f.border_color = Color(rim, 0.8)
		f.set_border_width_all(1)
		f.set_corner_radius_all(6)
		f.shadow_color = Color(rim, 0.25)
		f.shadow_size = 6
		sb = f
	for side: int in 4:
		sb.set_content_margin(side, maxf(sb.get_content_margin(side), margin))
	return sb


## Turns a look-B Theme into void glass: the shared swap (start_void_look.gd), then the cards and slots get the glass
## card frames with their old content margins (so the layout inside them is unchanged), and the special labels keep
## their meaning colours.
static func _voidify(t: Theme, is_menu: bool) -> Theme:
	var h := _hud()
	StartVoid.void_theme(t, h)
	var cards: Array[StyleBox] = []
	if h:
		cards = StartVoid.card_boxes(h)
	if cards.size() < 2:
		cards.clear()
		var n := glass_box(8.0)
		var hot := glass_box(8.0, Color(0.62, 0.88, 1.0))
		if hot is StyleBoxFlat:
			(hot as StyleBoxFlat).border_color = Color(0.62, 0.88, 1.0)
			(hot as StyleBoxFlat).set_border_width_all(2)
		cards.append(n)
		cards.append(hot)
		cards.append(n)
	for v: String in ["CharSlot", "CharSlotOn", "CharGearSlot", "CharGearSlotOn", "CharPortrait", "CharPortraitOn", "PickCard", "PickCardOn", "SlotButton"]:
		if not t.has_stylebox("normal", v):
			continue
		var old: StyleBox = t.get_stylebox("normal", v)
		var on := v.ends_with("On")
		var nb: StyleBox = (cards[1] if on else cards[0]).duplicate() as StyleBox
		var hb: StyleBox = cards[1].duplicate() as StyleBox
		for side: int in 4:
			nb.set_content_margin(side, old.get_content_margin(side))
			hb.set_content_margin(side, old.get_content_margin(side))
		for st: String in ["normal", "disabled"]:
			t.set_stylebox(st, v, nb)
		for st: String in ["hover", "pressed", "hover_pressed"]:
			t.set_stylebox(st, v, hb)
		t.set_stylebox("focus", v, StyleBoxEmpty.new())
		for c: String in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			t.set_color(c, v, V_TEXT)
	# the selected tab stays lit (tabs are toggle buttons)
	for v: String in ["CharTab", "TabButton"]:
		if t.has_stylebox("hover", v):
			var lit: StyleBox = cards[1].duplicate() as StyleBox
			var ref: StyleBox = t.get_stylebox("normal", v) if t.has_stylebox("normal", v) else t.get_stylebox("hover", v)
			for side: int in 4:
				lit.set_content_margin(side, ref.get_content_margin(side))   # keep the tab's padding: the card frame's big margins clipped the label ("G")
			t.set_stylebox("pressed", v, lit)
			t.set_stylebox("hover_pressed", v, lit)
	for v: String in ["CharDanger", "DangerButton"]:
		if t.has_color("font_color", v) or t.get_type_variation_base(v) != "":
			t.set_color("font_color", v, Color(1.0, 0.55, 0.5))
	# labels that carry a meaning keep it
	for v: Array in [["CharError", LATER_B], ["CharLater", LATER_B], ["CharGearLater", LATER_B], ["PickStandin", LATER_B],
			["CharHas3D", HAS3D_B], ["CharGear3D", HAS3D_B], ["CharActive", V_ACCENT], ["PickIdNow", V_ACCENT],
			["CharTitle", V_TITLE], ["CharHeading", V_TITLE], ["CharCardTitle", V_TITLE], ["MenuValue", Color(0.62, 0.88, 1.0)],
			["MenuTag", V_ACCENT], ["CharHint", V_TEXT]]:
		if t.get_type_variation_base(v[0]) != "" or t.has_color("font_color", v[0]):
			t.set_color("font_color", v[0], v[1])
	for v: String in ["CharCardTitle", "CharHint", "MenuTitle"]:
		t.set_color("font_outline_color", v, Color(0.06, 0.03, 0.16, 0.95))
	# fields, sliders, lists, scroll bars and tooltips
	var rail := StyleBoxFlat.new()
	rail.bg_color = Color(0.1, 0.1, 0.2, 1.0)
	rail.set_corner_radius_all(4)
	rail.content_margin_top = 4
	rail.content_margin_bottom = 4
	var fill := rail.duplicate() as StyleBoxFlat
	fill.bg_color = V_ACCENT
	t.set_stylebox("slider", "HSlider", rail)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var pop := glass_box(6.0)
	for ty: String in ["PopupMenu", "TooltipPanel"]:
		t.set_stylebox("panel", ty, pop)
	var pop_hot := StyleBoxFlat.new()
	pop_hot.bg_color = Color(0.3, 0.25, 0.6, 0.9)
	pop_hot.set_corner_radius_all(4)
	t.set_stylebox("hover", "PopupMenu", pop_hot)
	t.set_color("font_color", "PopupMenu", V_TEXT)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_color("font_color", "TooltipLabel", V_TEXT)
	var sc := StyleBoxFlat.new()
	sc.bg_color = Color(1, 1, 1, 0.04)
	sc.set_corner_radius_all(4)
	sc.set_content_margin_all(2)
	t.set_stylebox("scroll", "VScrollBar", sc)
	var gr := sc.duplicate() as StyleBoxFlat
	gr.bg_color = Color(V_RIM, 0.6)
	t.set_stylebox("grabber", "VScrollBar", gr)
	var grh := sc.duplicate() as StyleBoxFlat
	grh.bg_color = V_ACCENT
	t.set_stylebox("grabber_highlight", "VScrollBar", grh)
	t.set_stylebox("grabber_pressed", "VScrollBar", grh)
	if is_menu:
		# rows stay a faint band inside the window, never a whole window of their own
		var row := StyleBoxFlat.new()
		row.bg_color = ROW_BG
		row.set_corner_radius_all(6)
		row.set_content_margin_all(6)
		t.set_stylebox("panel", "MenuRow", row)
		t.set_stylebox("panel", "Panel", glass_box(0.0))
		var check_hot := row.duplicate() as StyleBoxFlat
		check_hot.bg_color = Color(0.4, 0.35, 0.9, 0.18)
		for st: String in ["normal", "disabled"]:
			t.set_stylebox(st, "CheckButton", StyleBoxEmpty.new())
		for st: String in ["hover", "pressed", "hover_pressed"]:
			t.set_stylebox(st, "CheckButton", check_hot)
		for c: String in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			t.set_color(c, "CheckButton", V_TEXT)
		var MenuTheme: GDScript = load("res://themes/menu_theme.gd")
		var sw_cols := [Color(V_ACCENT, 0.95), Color(0.85, 0.78, 1.0), Color(0.1, 0.1, 0.2), Color(0.42, 0.45, 0.62), Color(0.6, 0.62, 0.75)]
		var sw_on: Texture2D = MenuTheme.call("_switch", true, sw_cols)
		var sw_off: Texture2D = MenuTheme.call("_switch", false, sw_cols)
		for nm: String in ["checked", "checked_mirrored", "checked_disabled", "checked_disabled_mirrored"]:
			t.set_icon(nm, "CheckButton", sw_on)
		for nm: String in ["unchecked", "unchecked_mirrored", "unchecked_disabled", "unchecked_disabled_mirrored"]:
			t.set_icon(nm, "CheckButton", sw_off)
		t.set_icon("grabber", "HSlider", MenuTheme.call("_dot", 18, V_TEXT))
		t.set_icon("grabber_highlight", "HSlider", MenuTheme.call("_dot", 20, Color(0.62, 0.88, 1.0)))
	return t


static func _kit(piece: String, m: Array, content: Array, mod: Color = Color.WHITE) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(KIT % piece) as Texture2D
	sb.texture_margin_left = m[0]
	sb.texture_margin_top = m[1]
	sb.texture_margin_right = m[2]
	sb.texture_margin_bottom = m[3]
	sb.content_margin_left = content[0]
	sb.content_margin_top = content[1]
	sb.content_margin_right = content[2]
	sb.content_margin_bottom = content[3]
	sb.modulate_color = mod
	return sb


static func _label(t: Theme, v: String, col: Color, size: int, outline: int = 0, out_col: Color = Color(0, 0, 0, 0)) -> void:
	if v != "Label":
		t.set_type_variation(v, "Label")
	t.set_color("font_color", v, col)
	t.set_font_size("font_size", v, size)
	t.set_constant("outline_size", v, outline)
	t.set_color("font_outline_color", v, out_col)
	t.set_constant("shadow_offset_x", v, 0)
	t.set_constant("shadow_offset_y", v, 0)
	t.set_color("font_shadow_color", v, Color(0, 0, 0, 0))


static func _button(t: Theme, v: String, normal: StyleBox, hot: StyleBox, text: Color, hot_text: Color, size: int) -> void:
	if v != "Button":
		t.set_type_variation(v, "Button")
	t.set_stylebox("normal", v, normal)
	t.set_stylebox("hover", v, hot)
	t.set_stylebox("pressed", v, hot)
	t.set_stylebox("hover_pressed", v, hot)
	t.set_stylebox("disabled", v, normal)
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = GOLD_B
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(10)
	focus.set_expand_margin_all(2)
	t.set_stylebox("focus", v, focus)
	for c: String in ["font_color", "font_focus_color"]:
		t.set_color(c, v, text)
	for c: String in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, v, hot_text)
	t.set_color("font_disabled_color", v, Color(text, 0.45))
	t.set_font_size("font_size", v, size)
	t.set_constant("outline_size", v, 0)


## The petal layer: a cheap CPU particle field over the whole screen (one per colour).
static func petals(screen_size: Vector2) -> Node2D:
	var root := Node2D.new()
	root.name = "petals"
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 24
	tex.height = 14   # an oval: reads as a petal when it turns
	for i: int in PETAL_COLOURS.size():
		var p := CPUParticles2D.new()
		p.amount = int(float(PETAL_AMOUNT) / PETAL_COLOURS.size()) + 2
		p.lifetime = PETAL_LIFETIME
		p.preprocess = PETAL_LIFETIME
		p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		p.emission_rect_extents = Vector2(screen_size.x * 0.6, 10.0)
		p.position = Vector2(screen_size.x * 0.45, -20.0)
		p.direction = Vector2(0.35, 1.0)
		p.spread = 25.0
		p.gravity = Vector2(6.0, 14.0)
		p.initial_velocity_min = 18.0
		p.initial_velocity_max = 42.0
		p.angular_velocity_min = -90.0
		p.angular_velocity_max = 90.0
		p.angle_min = 0.0
		p.angle_max = 360.0
		p.scale_amount_min = PETAL_SIZE.x if i < 2 else 0.25
		p.scale_amount_max = PETAL_SIZE.y if i < 2 else 0.5
		p.color = PETAL_COLOURS[i]
		p.texture = tex
		root.add_child(p)
	return root


static func theme() -> Theme:
	var t := _theme_b()
	return _voidify(t, false) if VOID_LOOK else t


static func _theme_b() -> Theme:
	var t := Theme.new()
	# labels: dark ink on parchment
	_label(t, "Label", INK_B, 19)
	_label(t, "CharTitle", RED, 26)
	_label(t, "CharHeading", RED, 21)
	_label(t, "CharDim", INK_DIM, 16)
	_label(t, "CharValue", INK_B, 18)
	_label(t, "CharError", LATER_B, 16)
	_label(t, "CharActive", RED, 13)
	_label(t, "CharLater", LATER_B, 12)
	_label(t, "CharHas3D", HAS3D_B, 12)
	_label(t, "CharSlotName", INK_B, 13)
	_label(t, "CharCardName", INK_B, 14)
	_label(t, "CharCardSmall", INK_DIM, 12)
	_label(t, "CharCardTitle", RED, 26, 4, Color(1.0, 0.95, 0.84))
	_label(t, "CharHint", CREAM, 16, 6, Color(0.15, 0.06, 0.04, 0.9))
	# panels: the gold-framed board, a plain parchment card, nothing (the Gear tab's slots stand on the world)
	t.set_type_variation("CharBoard", "PanelContainer")
	t.set_stylebox("panel", "CharBoard", KitFrame.make("panel", [56, 56, 56, 56], [46, 44, 46, 42]))
	t.set_type_variation("CharBare", "PanelContainer")
	t.set_stylebox("panel", "CharBare", StyleBoxEmpty.new())
	t.set_type_variation("CharCard", "PanelContainer")
	t.set_stylebox("panel", "CharCard", KitFrame.make("panel", [56, 56, 56, 56], [40, 36, 40, 34]))
	t.set_type_variation("CharBar", "PanelContainer")
	t.set_stylebox("panel", "CharBar", KitFrame.make("long_bar", [52, 24, 52, 24], [60, 14, 60, 12]))
	# buttons: cream pill, deep red when hot or selected
	var cream := _kit("tab", [22, 12, 22, 12], [20, 6, 20, 6])
	var red := _kit("tab_selected", [22, 12, 22, 12], [20, 6, 20, 6])
	_button(t, "Button", cream, red, INK_B, CREAM, 17)
	_button(t, "CharTab", cream, red, INK_B, CREAM, 18)
	t.set_stylebox("pressed", "CharTab", red)
	_button(t, "CharDanger", red, red, CREAM, Color(1, 0.85, 0.6), 17)
	_button(t, "CharPlay", _kit("play_button", [84, 22, 26, 22], [96, 8, 30, 8]), _kit("play_button", [84, 22, 26, 22], [96, 8, 30, 8], Color(1.12, 1.08, 1.0)),
		CREAM, Color(1, 0.9, 0.62), 32)
	# slot and portrait cards
	_button(t, "CharSlot", _kit("item_slot", [18, 28, 18, 16], [8, 4, 8, 8]), _kit("item_slot_selected", [18, 28, 18, 16], [8, 4, 8, 8]), INK_B, INK_B, 13)
	_button(t, "CharSlotOn", _kit("item_slot_selected", [18, 28, 18, 16], [8, 4, 8, 8]), _kit("item_slot_selected", [18, 28, 18, 16], [8, 4, 8, 8], Color(1.1, 1.1, 1.05)), INK_B, INK_B, 13)
	# v4.0: the gear doll's slots: the whole frame scaled evenly (no margins, so the gems never stretch), content inside
	# the frame's parchment area (SLOT_SAFE)
	_button(t, "CharGearSlot", _kit("item_slot", [0, 0, 0, 0], SLOT_SAFE), _kit("item_slot_selected", [0, 0, 0, 0], SLOT_SAFE), INK_B, INK_B, 13)
	_button(t, "CharGearSlotOn", _kit("item_slot_selected", [0, 0, 0, 0], SLOT_SAFE), _kit("item_slot_selected", [0, 0, 0, 0], SLOT_SAFE, Color(1.1, 1.1, 1.05)), INK_B, INK_B, 13)
	_label(t, "CharGearName", INK_B, 14)
	_label(t, "CharGearEmpty", INK_DIM, 13)
	_label(t, "CharGearLater", LATER_B, 13)
	_label(t, "CharGear3D", HAS3D_B, 13)
	_button(t, "CharPortrait", _kit("portrait_card", [22, 90, 22, 90], [14, 16, 14, 20]), _kit("portrait_card_selected", [22, 90, 22, 90], [14, 16, 14, 20]), INK_B, INK_B, 14)
	_button(t, "CharPortraitOn", _kit("portrait_card_selected", [22, 90, 22, 90], [14, 16, 14, 20]), _kit("portrait_card_selected", [22, 90, 22, 90], [14, 16, 14, 20], Color(1.1, 1.1, 1.05)), INK_B, INK_B, 14)
	# v4.0 (bugs40): the picker grid and the body chooser ("Choose a Body") in look B: portrait-card frames scaled evenly
	# (no gem stretches), ink text, red title, small badges
	_button(t, "PickCard", _kit("portrait_card", [0, 0, 0, 0], PICK_SAFE), _kit("portrait_card_selected", [0, 0, 0, 0], PICK_SAFE), INK_B, INK_B, 14)
	_button(t, "PickCardOn", _kit("portrait_card_selected", [0, 0, 0, 0], PICK_SAFE), _kit("portrait_card_selected", [0, 0, 0, 0], PICK_SAFE, Color(1.1, 1.1, 1.05)), INK_B, INK_B, 14)
	t.set_stylebox("focus", "PickCard", StyleBoxEmpty.new())
	t.set_stylebox("focus", "PickCardOn", StyleBoxEmpty.new())
	_label(t, "PickId", INK_B, 15)
	_label(t, "PickIdNow", RED, 15)
	_label(t, "PickSmall", INK_DIM, 13)
	_label(t, "PickNote", INK_DIM, 12)
	_label(t, "PickStandin", LATER_B, 12)
	_label(t, "PickKeys", INK_DIM, 13)
	for v: Array in [["PickBadgeFinal", HAS3D_B], ["PickBadgeTest", GOLD_B]]:
		_label(t, v[0], CREAM, 12)
		var bb := StyleBoxFlat.new()
		bb.bg_color = v[1]
		bb.set_corner_radius_all(3)
		bb.content_margin_left = 2
		bb.content_margin_right = 2
		t.set_stylebox("normal", v[0], bb)
	t.set_type_variation("PickFrame", "PanelContainer")
	var pf := StyleBoxFlat.new()
	pf.bg_color = Color(0.95, 0.9, 0.8, 0.55)
	pf.border_color = GOLD_B
	pf.set_border_width_all(2)
	pf.set_corner_radius_all(8)
	pf.set_content_margin_all(4)
	t.set_stylebox("panel", "PickFrame", pf)
	# text fields and the slider
	var field := StyleBoxFlat.new()
	field.bg_color = Color(1.0, 0.97, 0.9)
	field.border_color = GOLD_B
	field.set_border_width_all(2)
	field.set_corner_radius_all(6)
	field.set_content_margin_all(8)
	t.set_stylebox("normal", "LineEdit", field)
	var ff := field.duplicate() as StyleBoxFlat
	ff.border_color = RED
	t.set_stylebox("focus", "LineEdit", ff)
	t.set_color("font_color", "LineEdit", INK_B)
	t.set_color("font_placeholder_color", "LineEdit", Color(INK_DIM, 0.7))
	t.set_color("caret_color", "LineEdit", RED)
	t.set_font_size("font_size", "LineEdit", 18)
	var rail := StyleBoxFlat.new()
	rail.bg_color = Color(0.55, 0.4, 0.22)
	rail.set_corner_radius_all(3)
	rail.content_margin_top = 3
	rail.content_margin_bottom = 3
	t.set_stylebox("slider", "HSlider", rail)
	var fill := rail.duplicate() as StyleBoxFlat
	fill.bg_color = RED
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	return t


## v4.0 (bugs40): the menu screens (pause, Settings, Save / Load, Controls, the small dialogs) in look B. The same
## variation names as themes/menu_theme.gd (MenuTitle, MenuPanel, SlotButton, ...), so this is a theme swap: no menu
## script changes. Text size and high contrast still apply. Built on the old theme so nothing is left undefined.
static func menu_theme(text_scale: float = 1.0, high_contrast: bool = false) -> Theme:
	var MenuTheme: GDScript = load("res://themes/menu_theme.gd")
	var t: Theme = MenuTheme.call("build", text_scale, high_contrast)
	if VOID_LOOK:
		return _voidify(t, true)   # the dark glass menu theme, swapped to the HUD's void glass frames and buttons
	var fs := func(px: float) -> int: return maxi(roundi(px * text_scale), 10)
	var outline := 4 if high_contrast else 0
	# labels: ink on parchment, red headings
	t.set_color("font_color", "Label", INK_B)
	t.set_color("font_outline_color", "Label", CREAM)
	t.set_constant("outline_size", "Label", outline)
	t.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0))
	for v: Array in [["MenuTitle", RED], ["MenuHeading", RED], ["MenuDim", INK_DIM], ["MenuValue", LATER_B], ["MenuTag", HAS3D_B]]:
		t.set_color("font_color", v[0], v[1])
		t.set_color("font_outline_color", v[0], CREAM)
		t.set_constant("outline_size", v[0], outline)
	# panels: the gold-framed parchment board; rows and cards a shade darker on it
	var board := KitFrame.make("panel", [56, 56, 56, 56], [46, 44, 46, 42])
	t.set_stylebox("panel", "PanelContainer", board)
	t.set_stylebox("panel", "MenuPanel", board)
	t.set_stylebox("panel", "Panel", KitFrame.make("panel", [56, 56, 56, 56], [0, 0, 0, 0]))
	var row := StyleBoxFlat.new()
	row.bg_color = Color(0.55, 0.38, 0.18, 0.1)
	row.set_corner_radius_all(6)
	row.set_content_margin_all(6)
	t.set_stylebox("panel", "MenuRow", row)
	var card := StyleBoxFlat.new()
	card.bg_color = Color(1.0, 0.97, 0.9, 0.85)
	card.border_color = GOLD_B
	card.set_border_width_all(2)
	card.set_corner_radius_all(8)
	card.set_content_margin_all(10)
	t.set_stylebox("panel", "MenuCard", card)
	# buttons: the cream pill, deep red when hot; keyboard focus a gold rim
	var cream := _kit("tab", [22, 12, 22, 12], [20, 6, 20, 6])
	var red := _kit("tab_selected", [22, 12, 22, 12], [20, 6, 20, 6])
	var dull := _kit("tab", [22, 12, 22, 12], [20, 6, 20, 6], Color(1, 1, 1, 0.5))
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = GOLD_B
	focus.set_border_width_all(3)
	focus.set_corner_radius_all(10)
	focus.set_expand_margin_all(3)
	for ty: String in ["Button", "OptionButton", "CheckBox", "SlotButton", "DangerButton", "TabButton"]:
		t.set_stylebox("normal", ty, cream)
		t.set_stylebox("hover", ty, red)
		t.set_stylebox("pressed", ty, red)
		t.set_stylebox("hover_pressed", ty, red)
		t.set_stylebox("disabled", ty, dull)
		t.set_stylebox("focus", ty, focus)
		for c: String in ["font_color", "font_focus_color"]:
			t.set_color(c, ty, INK_B)
		for c: String in ["font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
			t.set_color(c, ty, CREAM)
		t.set_color("font_disabled_color", ty, Color(INK_DIM, 0.6))
		t.set_color("font_outline_color", ty, CREAM)
		t.set_constant("outline_size", ty, 0)
	var danger := _kit("tab_selected", [22, 12, 22, 12], [20, 6, 20, 6], Color(0.85, 0.6, 0.6))
	t.set_stylebox("hover", "DangerButton", danger)
	t.set_stylebox("pressed", "DangerButton", danger)
	t.set_color("font_color", "DangerButton", RED)
	# the save slots: a parchment card that turns red when hot
	var slot := card.duplicate() as StyleBoxFlat
	slot.content_margin_left = 14
	slot.content_margin_right = 14
	t.set_stylebox("normal", "SlotButton", slot)
	t.set_color("font_color", "SlotButton", INK_B)
	# tabs: the selected one stays red
	t.set_stylebox("pressed", "TabButton", red)
	t.set_stylebox("hover_pressed", "TabButton", red)
	t.set_color("font_pressed_color", "TabButton", CREAM)
	t.set_font_size("font_size", "TabButton", fs.call(20.0))
	# the on / off switches on parchment: red when on, a brown outline when off
	var check_bg: StyleBox = StyleBoxEmpty.new()
	var check_hot: StyleBox = row
	for st: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(st, "CheckButton", check_bg if st == "normal" or st == "disabled" else check_hot)
	t.set_stylebox("focus", "CheckButton", focus)
	for c: String in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(c, "CheckButton", INK_B)
	var sw_cols := [Color(RED, 0.95), Color(0.4, 0.04, 0.05), Color(0.93, 0.86, 0.72), Color(0.55, 0.4, 0.22), Color(0.6, 0.47, 0.3)]
	var sw_on: Texture2D = MenuTheme.call("_switch", true, sw_cols)
	var sw_off: Texture2D = MenuTheme.call("_switch", false, sw_cols)
	for nm: String in ["checked", "checked_mirrored", "checked_disabled", "checked_disabled_mirrored"]:
		t.set_icon(nm, "CheckButton", sw_on)
	for nm: String in ["unchecked", "unchecked_mirrored", "unchecked_disabled", "unchecked_disabled_mirrored"]:
		t.set_icon(nm, "CheckButton", sw_off)
	# sliders, lists, fields, scroll bars, tooltips
	var rail := StyleBoxFlat.new()
	rail.bg_color = Color(0.55, 0.4, 0.22)
	rail.set_corner_radius_all(4)
	rail.content_margin_top = 4
	rail.content_margin_bottom = 4
	var fill := rail.duplicate() as StyleBoxFlat
	fill.bg_color = RED
	t.set_stylebox("slider", "HSlider", rail)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	t.set_icon("grabber", "HSlider", MenuTheme.call("_dot", 18, CREAM))
	t.set_icon("grabber_highlight", "HSlider", MenuTheme.call("_dot", 20, GOLD_B))
	var pop := card.duplicate() as StyleBoxFlat
	pop.bg_color = Color(1.0, 0.96, 0.88, 0.99)
	pop.set_content_margin_all(6)
	t.set_stylebox("panel", "PopupMenu", pop)
	var pop_hot := StyleBoxFlat.new()
	pop_hot.bg_color = RED
	pop_hot.set_corner_radius_all(4)
	t.set_stylebox("hover", "PopupMenu", pop_hot)
	t.set_color("font_color", "PopupMenu", INK_B)
	t.set_color("font_hover_color", "PopupMenu", CREAM)
	var field := StyleBoxFlat.new()
	field.bg_color = Color(1.0, 0.97, 0.9)
	field.border_color = GOLD_B
	field.set_border_width_all(2)
	field.set_corner_radius_all(6)
	field.set_content_margin_all(8)
	t.set_stylebox("normal", "LineEdit", field)
	t.set_stylebox("focus", "LineEdit", focus)
	t.set_color("font_color", "LineEdit", INK_B)
	t.set_color("caret_color", "LineEdit", RED)
	var sc := StyleBoxFlat.new()
	sc.bg_color = Color(0.55, 0.38, 0.18, 0.15)
	sc.set_corner_radius_all(4)
	sc.set_content_margin_all(2)
	t.set_stylebox("scroll", "VScrollBar", sc)
	var gr := sc.duplicate() as StyleBoxFlat
	gr.bg_color = Color(0.55, 0.4, 0.22, 0.8)
	t.set_stylebox("grabber", "VScrollBar", gr)
	var grh := sc.duplicate() as StyleBoxFlat
	grh.bg_color = RED
	t.set_stylebox("grabber_highlight", "VScrollBar", grh)
	t.set_stylebox("grabber_pressed", "VScrollBar", grh)
	t.set_stylebox("panel", "TooltipPanel", pop)
	t.set_color("font_color", "TooltipLabel", INK_B)
	return t
