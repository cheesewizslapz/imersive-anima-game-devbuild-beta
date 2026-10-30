extends SceneTree
const Lib = preload("res://tests/opening_test_lib.gd")
const Cap = preload("res://tests/capture_lib.gd")
func _initialize(): _run.call_deferred()
func _run():
 var l = Lib.new(self, "FORDV5")
 if not await l.load_scene(): print("FORDV5 RESULT FAIL"); quit(1); return
 await l.choose_origin_first()
 var p = l.player(); p.set_physics_process(false); p.visible = false
 var cap = Cap.new(); cap.settle_frames = 20; cap.hide_hud(self)
 for label in root.find_children("*", "Label3D", true, false): label.visible = false
 var camera = Camera3D.new(); camera.fov = 55; camera.far = 250; root.add_child(camera); camera.current = true
 l.op.set_process(false); l.op2().set_process(false)
 l.op.get("interaction").set_process(false)
 for ring in root.find_children("HoverRing", "MeshInstance3D", true, false): ring.visible = false
 var c = l.pos("SITE_OPEN_TOWN"); var home = l.pos("SITE_OPEN_HOME")
 var npc = l.op2().get("npcs")["OPEN_KETTA"] as Node3D
 var n = npc.global_position
 var shots = [["arrival",c+Vector3(-25,3,2),c+Vector3(0,1,0)], ["street",c+Vector3(12,3,5),c+Vector3(-6,1,-3)], ["stall",c+Vector3(-7,1.8,-4.8),c+Vector3(-7,1.2,-8)], ["npc",n+Vector3(0,1.35,3.2),n+Vector3(0,1.05,0)], ["family",home+Vector3(0,1.45,3),home+Vector3(0,1.15,-2)]]
 var out = "C:/LocalStudio/Backups/codex-2026-10-30/ford-v5"
 var suffix = OS.get_environment("FORD_CAPTURE_SUFFIX")
 for s in shots:
  camera.global_position = s[1]; camera.look_at(s[2], Vector3.UP)
  await cap.shot(self, out.path_join(str(s[0])+"_"+suffix+".png"), "")
 print("FORDV5 RESULT PASS"); quit()
