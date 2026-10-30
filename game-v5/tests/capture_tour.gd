extends SceneTree
## Fixed, staged visual checkpoints. This is not a human playthrough.
const Lib = preload("res://tests/opening_test_lib.gd")
const Cap = preload("res://tests/capture_lib.gd")
class Dummy extends Node3D:
 var id = "tour_target"
 var display_name = "Tour target"
 var hp = 9999
 var max_hp = 9999
 var level = 1
 var state = "idle"
 func targetable(): return true
 func take_hit(amount, _attacker): return amount
 func stagger(_duration): pass
var L
var cap
var cam
var out
var metadata = []
func _initialize(): _run.call_deferred()
func _run():
 L = Lib.new(self, "TOUR")
 if not await L.load_scene():
  print("TOUR RESULT FAIL"); quit(1); return
 await L.choose_origin_first()
 var p = L.player()
 var sr = L.scene.starter_resources
 var tree = {}
 for n in sr.nodes:
  if str(n.item) == "M_WOODCUTTING_01": tree = n; break
 if tree.is_empty():
  print("TOUR FAIL no gather tree"); quit(1); return
 out = OS.get_environment("ANIMA_TOUR_DIR")
 if out.is_empty():
  print("TOUR FAIL missing output directory"); quit(1); return
 DirAccess.make_dir_recursive_absolute(out)
 cap = Cap.new(); cap.settle_frames = 4
 cap.hide_hud(self)
 for label in root.find_children("*", "Label3D", true, false): label.visible = false
 L.op.get("interaction").set_process(false)
 for ring in root.find_children("HoverRing", "MeshInstance3D", true, false): ring.visible = false
 cam = Camera3D.new(); cam.name = "TourCamera"; cam.fov = 65; cam.far = 250
 root.add_child(cam); cam.current = true
 p.set_physics_process(false)
 var idle_clip = p.animator.current_animation
 p.animator.pause()
 L.op.set_process(false); L.scene.get_node("OpeningMQ02").set_process(false)
 var home = L.pos("SITE_OPEN_HOME")
 await capture("01_home_interior", home + Vector3(0,0,0), Vector3(0,1.45,3), Vector3(0,1.15,-2), true)
 await capture("02_front_door", home + Vector3(0,0,3), Vector3(2,1.6,-2), Vector3(0,1.1,0), true)
 var yard = L.pos("OPEN_HOME_GATE")
 await capture("03_farm_yard", yard, Vector3(5,3,8), Vector3(0,1,0), true)
 var tp = tree.root.global_position
 sr.call("_set_depleted", tree, false)
 await capture("04_tree_standing", tp + Vector3(1.4,0,0.5), Vector3(2.8,2.0,3.0), Vector3(-1.0,0.6,-0.5), true, "tree", tree)
 sr.call("_set_depleted", tree, true)
 await capture("05_tree_chopped", tp + Vector3(1.4,0,0.5), Vector3(2.8,2.0,3.0), Vector3(-1.0,0.6,-0.5), true, "tree", tree)
 sr.call("_set_depleted", tree, false)
 var trail = L.pos("SITE_OPEN_TRAIL")
 await capture("06_forest_path", trail, Vector3(-3,2.5,-4), Vector3(0,1,0), true)
 var camp = L.pos("SITE_OPEN_CAMP")
 await capture("07_camp", camp + Vector3(2,0,2), Vector3(6,3,8), Vector3(-2,1,-2), true)
 var m = L.melee()
 var dummy = Dummy.new(); L.scene.add_child(dummy); dummy.global_position = trail + Vector3(0,0,2)
 p.global_position = trail; m.select(dummy)
 m.set_physics_process(false)
 var result = m.try_use("CL01_A01")
 if bool(result.get("ok", false)):
  p.set_physics_process(true)
  await L.frames(2)
  p.set_physics_process(false)
  var clip = p.animator.current_animation
  if clip != "":
   var len = p.animator.get_animation(clip).length
   p.animator.stop(); p.animator.play(clip, 0.0); p.animator.seek(len * 0.5, true); p.animator.pause()
 else: L.check(false, "Warrior ability could not start: " + str(result))
 await capture("08_warrior_ability", trail, Vector3(-3,1.5,3), Vector3(0,1,0), true, "combat")
 if idle_clip != "":
  p.animator.play(idle_clip); p.animator.seek(0.0, true); p.animator.pause()
 var inn = L.pos("SITE_OPEN_INN")
 await capture("09_ford_inn_exterior", inn + Vector3(-10,0,0), Vector3(-8,3,8), Vector3(10,2,0), true)
 await capture("10_inn_interior", inn + Vector3(-2,0.54,-1), Vector3(-1,1.7,2), Vector3(2,1,0), true)
 await capture("11_gather_card", tp + Vector3(2,0,1), Vector3(5,2.4,6), Vector3(-2,1.6,-1), true, "gather", tree)
 await capture("12_dialogue", home, Vector3(0,1.45,3), Vector3(0,1.15,-2), true, "dialogue")
 var f = FileAccess.open(out.path_join("capture.json"), FileAccess.WRITE)
 f.store_string(JSON.stringify({"shots":metadata, "failures":Array(L.fails)}, "\t")); f.close()
 print("TOUR RESULT ", "PASS" if L.fails.is_empty() else "FAIL")
 quit(0 if L.fails.is_empty() else 1)
func capture(name, at, eye_offset, look_offset, expect_player, mode = "", tree = {}):
 var p = L.player()
 p.global_position = at; p.velocity = Vector3.ZERO
 cam.global_position = at + eye_offset; cam.look_at(at + look_offset, Vector3.UP)
 if mode in ["gather", "dialogue"]: cap.restore_hud()
 if mode == "gather":
  tree.root.get_node("Use_GATHER_" + str(tree.id)).call("act", p)
  L.check(bool(L.scene.starter_resources.card.visible), "gather card open")
 if mode == "dialogue":
  L.dialogue().call("bark", "JOURNAL", "The journey begins.")
  L.check(bool(L.dialogue().call("busy")), "dialogue open")
 await L.frames(2)
 var label = ""
 if mode == "tree":
  var keep = [p, tree.root]
  for hit in cap.line_hits(cam, AABB(tree.root.global_position + Vector3(-0.5,0,-0.5), Vector3(1,1.5,1)), keep):
   var g = hit.node
   var key = (str(g.name) + " " + str(g.get_path())).to_lower()
   if not (g is MultiMeshInstance3D or "leaf" in key or "foliage" in key or "plant" in key or "grass" in key): keep.append(g)
  cap.clear_line(cam, AABB(tree.root.global_position + Vector3(-0.5,0,-0.5), Vector3(1,1.5,1)), keep)
  label = cap.describe()
 var visible = await cap.visible_fraction(self, cam, [p]) if expect_player else {"fraction":1.0, "mask_px":0, "visible_px":0}
 var equipment = {}
 if mode == "combat":
  for key in ["combat_sword", "combat_shield"]:
   var item = p.get(key)
   if item != null and item.is_visible_in_tree():
    equipment[key] = await cap.visible_fraction(self, cam, [item])
   else:
    equipment[key] = {"mask_px":0, "visible_px":0, "fraction":0.0}
 await cap.shot(self, out.path_join(name + ".png"), label)
 metadata.append({"name":name, "player_expected":expect_player, "player":visible, "equipment":equipment, "clearing":label if label != "" else "none", "hidden":cap.hidden_summary()})
 cap.restore()
 if mode in ["gather", "dialogue"]:
  if mode == "gather": L.scene.starter_resources.card.visible = false
  cap.hide_hud(self)
 print("TOUR shot ",name," player=",visible)
