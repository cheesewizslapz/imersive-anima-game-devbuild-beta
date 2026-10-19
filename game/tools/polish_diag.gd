extends SceneTree
## Speed diagnosis (hub_polish, Oct 11, 2026): where do the triangles and draw calls of one view come from?
## Loads the hub (no static batching, so every group can be hidden on its own), puts a camera at a tour view
## and measures the visible pass and the shadow passes with everything on, then with one group hidden at a time.
## The drop when a group is hidden = what that group costs in this view.
## Run (needs a renderer, not --headless):
##   godot --path . --script res://tools/polish_diag.gd -- --view=door_inside --night [--density=1.0] [--batch]

const HUB := "res://scenes/hub/hub_main.tscn"
const VIEWS := {
	"door_inside": [Vector3(0.6, 1.75, 11.6), Vector3(-0.5, 2.2, -4.0), 70.0],
	"clearing": [Vector3(2.0, 1.8, 41.0), Vector3(-1.0, 4.4, 8.0), 64.0],
	"pit_terminal": [Vector3(4.6, 2.5, 6.2), Vector3(0.0, -0.2, 1.0), 62.0],
}

var hub: Node3D
var cam: Camera3D
var vp: RID


func _initialize() -> void:
	_main.call_deferred()


func _info(kind: int, what: int) -> int:
	return RenderingServer.viewport_get_render_info(vp, kind, what)


func _measure(label: String) -> Dictionary:
	for _i in 3:
		await process_frame
	var acc := [0, 0, 0, 0, 0, 0]
	var n := 2
	for _i in n:
		await process_frame
		acc[0] += _info(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		acc[1] += _info(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		acc[2] += _info(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME)
		acc[3] += _info(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME)
		acc[4] += _info(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME)
		acc[5] += _info(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME)
	var r := {"label": label, "vis_tris_k": acc[0] / n / 1000, "vis_draws": acc[1] / n, "vis_objs": acc[2] / n,
		"sh_tris_k": acc[3] / n / 1000, "sh_draws": acc[4] / n, "sh_objs": acc[5] / n}
	print("DIAG %s" % JSON.stringify(r))
	return r


func _main() -> void:
	var view := "door_inside"
	var night := false
	var dens := 1.0
	var batch := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--view="):
			view = a.trim_prefix("--view=")
		elif a == "--night":
			night = true
		elif a.begins_with("--density="):
			dens = a.trim_prefix("--density=").to_float()
		elif a == "--batch":
			batch = true
	var ps: PackedScene = load(HUB)
	hub = ps.instantiate() as Node3D
	hub.set_meta(&"flora_density", dens)
	hub.set_meta(&"flora_reach", 1200.0)
	if not batch:
		hub.set_meta(&"no_batching", true)
	root.add_child(hub)
	for _i in 20:
		await process_frame
	var player := hub.get_node_or_null(^"Player") as Node3D
	if player:
		player.visible = false
		player.set_physics_process(false)
	var hud := hub.get_node_or_null(^"Hud") as CanvasLayer
	if hud:
		hud.visible = false
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 2200.0
	hub.add_child(cam)
	cam.make_current()
	if hub.has_method("set_terrain_camera"):
		hub.call("set_terrain_camera", cam)
	var v: Array = VIEWS[view]
	cam.fov = v[2]
	cam.look_at_from_position(v[0], v[1], Vector3.UP)
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	if dn:
		dn.call("snap_to", 1.0 if night else 0.0)
	vp = root.get_viewport_rid()
	print("DIAG view=%s night=%s density=%.2f batch=%s" % [view, night, dens, batch])
	var base := await _measure("ALL")
	var groups: Array[String] = ["Terrain/Terrain3D", "Terrain/Water", "Garage/Building", "Garage/Stations", "Garage/Props",
		"Garage/PitBench", "Garage/Batched", "Outdoor", "Flora/Near", "Flora/Jungle", "Life", "Sky"]
	for c: Node in hub.get_node(^"Garage/Building").get_children():
		groups.append("Garage/Building/" + String(c.name))
	for c: Node in hub.get_node(^"Life").get_children():
		groups.append("Life/" + String(c.name))
	for c: Node in hub.get_node(^"Flora/Near").get_children():
		groups.append("Flora/Near/" + String(c.name))
	for c: Node in hub.get_node(^"Flora/Jungle").get_children():
		groups.append("Flora/Jungle/" + String(c.name))
	var rows: Array = []
	for p: String in groups:
		var n := hub.get_node_or_null(NodePath(p)) as Node3D
		if n == null or not n.visible:
			continue
		n.visible = false
		var r := await _measure(p)
		n.visible = true
		var d := {"group": p, "vis_tris_k": base["vis_tris_k"] - r["vis_tris_k"], "vis_draws": base["vis_draws"] - r["vis_draws"],
			"sh_tris_k": base["sh_tris_k"] - r["sh_tris_k"], "sh_draws": base["sh_draws"] - r["sh_draws"]}
		rows.append(d)
	# lights: sun shadows off, lamp shadows off
	var sun := hub.get_node_or_null(^"Sky/Sun") as DirectionalLight3D
	if sun:
		sun.shadow_enabled = false
		var r := await _measure("sun_shadow_off")
		rows.append({"group": "(sun shadows)", "vis_tris_k": base["vis_tris_k"] - r["vis_tris_k"], "vis_draws": base["vis_draws"] - r["vis_draws"],
			"sh_tris_k": base["sh_tris_k"] - r["sh_tris_k"], "sh_draws": base["sh_draws"] - r["sh_draws"]})
		sun.shadow_enabled = true
	var lamps: Array[Light3D] = []
	for l: Node in hub.find_children("*", "Light3D", true, false):
		if l is OmniLight3D or l is SpotLight3D:
			if (l as Light3D).shadow_enabled:
				lamps.append(l)
	for l: Light3D in lamps:
		l.shadow_enabled = false
	var r2 := await _measure("lamp_shadows_off")
	rows.append({"group": "(lamp shadows x%d)" % lamps.size(), "vis_tris_k": base["vis_tris_k"] - r2["vis_tris_k"], "vis_draws": base["vis_draws"] - r2["vis_draws"],
		"sh_tris_k": base["sh_tris_k"] - r2["sh_tris_k"], "sh_draws": base["sh_draws"] - r2["sh_draws"]})
	for l: Light3D in lamps:
		l.shadow_enabled = true
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["vis_tris_k"]) + int(a["sh_tris_k"]) > int(b["vis_tris_k"]) + int(b["sh_tris_k"]))
	print("DIAG TABLE base vis %dk tris %d draws | shadow %dk tris %d draws" % [base["vis_tris_k"], base["vis_draws"], base["sh_tris_k"], base["sh_draws"]])
	for d: Dictionary in rows:
		if int(d["vis_tris_k"]) + int(d["sh_tris_k"]) == 0 and int(d["vis_draws"]) + int(d["sh_draws"]) == 0:
			continue
		print("DIAG ROW %-48s vis %6dk %5d draws | shadow %6dk %5d draws" % [d["group"], d["vis_tris_k"], d["vis_draws"], d["sh_tris_k"], d["sh_draws"]])
	quit(0)
