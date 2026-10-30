extends SceneTree
const Lib = preload("res://tests/opening_test_lib.gd")
const Cap = preload("res://tests/capture_lib.gd")
func _initialize(): _run.call_deferred()
func _run():
 var l = Lib.new(self, "FORDV3")
 if not await l.load_scene(): print("FORDV3 RESULT FAIL"); quit(1); return
 await l.choose_origin_first()
 var p = l.player(); p.set_physics_process(false); p.visible = false
 var cap = Cap.new(); cap.settle_frames = 20; cap.hide_hud(self)
 for label in root.find_children("*", "Label3D", true, false): label.visible = false
 var camera = Camera3D.new(); camera.fov = 55; camera.far = 250; root.add_child(camera); camera.current = true
 l.op.set_process(false); l.scene.get_node("OpeningMQ02").set_process(false)
 var c = l.pos("SITE_OPEN_TOWN"); var inn = l.pos("SITE_OPEN_INN")
 var shots = [["arrival",c+Vector3(-25,3,2),c+Vector3(0,1,0)], ["street",c+Vector3(12,3,5),c+Vector3(-6,1,-3)], ["stall",c+Vector3(-4,1.9,-3),c+Vector3(-4,1.2,-9)], ["wagon",c+Vector3(-5,2.4,9),c+Vector3(-9.5,1.15,7)], ["inn",inn+Vector3(-8,2.2,0),c+Vector3(0,1,0)]]
 var out = "C:/LocalStudio/Backups/codex-2026-10-30/ford-v4"
 var suffix = OS.get_environment("FORD_CAPTURE_SUFFIX")
 if suffix == "wagon_before_reconstructed":
  for node in root.find_children("FordProp_*", "Node3D", true, false): node.visible = false
  for node in root.find_children("FordLanternLight", "OmniLight3D", true, false): node.visible = false
  for stall in root.find_children("prp_market_stall_*", "Node3D", true, false):
   for part in stall.find_children("*", "MeshInstance3D", true, false):
    for surface in part.mesh.get_surface_count(): part.set_surface_override_material(surface,null)
 if suffix == "": suffix = "current"
 for s in shots:
  camera.global_position = s[1]; camera.look_at(s[2], Vector3.UP)
  await cap.shot(self, out.path_join(str(s[0])+"_"+suffix+".png"), "")
 print("FORDV3 RESULT PASS"); quit()
