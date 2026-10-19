extends Node
## The character card maker (charscreen, Oct 12, 2026): a portrait card like the game's character cards, made from
## the stage's picture of the character, their name, their home world's sigil and the look-B card frame. No stats.
## The card is saved as user://characters/cards/<uid>.png and the roster card uses it as its portrait.
## make() renders in a small 2D viewport of its own (needs a renderer; a headless run returns "" and tests use
## save_card() with a generated picture).

const Style := preload("res://scripts/character/character_screen_style.gd")
const CARD_DIR := "user://characters/cards/"


## Renders the card for roster character `uid` with `portrait` (the stage's picture). Returns the PNG path or "".
func make(roster: Node, uid: String, portrait: Image) -> String:
	var c: Dictionary = roster.call("get_character", uid)
	if c.is_empty() or portrait == null or portrait.is_empty() or DisplayServer.get_name() == "headless":
		return ""
	var vp := SubViewport.new()
	vp.size = Style.CARD_PX
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	var root := Control.new()
	root.size = Vector2(Style.CARD_PX)
	root.theme = Style.theme()
	vp.add_child(root)
	var pic := TextureRect.new()
	pic.texture = ImageTexture.create_from_image(portrait)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.position = Style.CARD_PIC_RECT.position
	pic.size = Style.CARD_PIC_RECT.size
	root.add_child(pic)
	var frame := NinePatchRect.new()
	frame.texture = load(Style.CARD_FRAME) as Texture2D
	frame.patch_margin_left = Style.CARD_FRAME_MARGIN
	frame.patch_margin_right = Style.CARD_FRAME_MARGIN
	frame.patch_margin_top = Style.CARD_FRAME_MARGIN
	frame.patch_margin_bottom = Style.CARD_FRAME_MARGIN
	frame.draw_center = false
	frame.size = Vector2(Style.CARD_PX)
	root.add_child(frame)
	var name_l := Label.new()
	name_l.text = str(c["name"])
	name_l.theme_type_variation = "CharCardTitle"
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.position = Style.CARD_NAME_RECT.position
	name_l.size = Style.CARD_NAME_RECT.size
	root.add_child(name_l)
	var sigil := TextureRect.new()
	sigil.texture = load(sigil_path(str(c["home"]))) as Texture2D
	sigil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sigil.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sigil.position = Style.CARD_SIGIL_RECT.position
	sigil.size = Style.CARD_SIGIL_RECT.size
	root.add_child(sigil)
	for _i in 3:
		await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	return save_card(roster, uid, img)


## The home world's sigil: one of the kit's medallions, the same one for the same region.
static func sigil_path(region: String) -> String:
	return Style.SIGILS[absi(hash(region)) % Style.SIGILS.size()]


## Saves a card picture for `uid` and points the roster at it. Returns the path ("" on failure).
func save_card(roster: Node, uid: String, img: Image) -> String:
	if img == null or img.is_empty():
		return ""
	DirAccess.make_dir_recursive_absolute(CARD_DIR)
	var path := CARD_DIR + uid + ".png"
	if img.save_png(path) != OK:
		return ""
	roster.call("set_portrait", uid, path)
	return path
