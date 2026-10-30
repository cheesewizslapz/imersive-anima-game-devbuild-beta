extends SceneTree
const Lib = preload("res://tests/opening_test_lib.gd")
const Cap = preload("res://tests/capture_lib.gd")
func _initialize(): _run.call_deferred()
func _run():
 var l = Lib.new(self, "CFREVIEW")
 if not await l.load_scene(): print("CFREVIEW RESULT FAIL"); quit(1); return
 await l.choose_origin_first()
 var p = l.player(); p.set_physics_process(false)
 var cap = Cap.new(); cap.settle_frames = 12; cap.hide_hud(self)
 for label in root.find_children("*", "Label3D", true, false): label.visible = false
 var camera = Camera3D.new(); camera.fov = 55; camera.far = 250; root.add_child(camera); camera.current = true
 l.op.set_process(false); l.scene.get_node("OpeningMQ02").set_process(false)
 var camp = l.pos("SITE_OPEN_CAMP"); var town = l.pos("SITE_OPEN_TOWN"); var inn = l.pos("SITE_OPEN_INN")
 var shots = [["camp_close",camp+Vector3(3,0,3),camp+Vector3(7,3.2,9),camp+Vector3(0,1,-2)], ["camp_approach",camp+Vector3(0,0,3),camp+Vector3(-10,3,-10),camp+Vector3(0,1,-2)], ["camp_log_fire",camp+Vector3(3,0,3),camp+Vector3(2.7,1.15,3.5),camp+Vector3(0,.45,0)]]
 shots.append(["camp_shelter_back",camp+Vector3(3,0,3),camp+Vector3(-6,2.2,-10),camp+Vector3(0,1,-5)])
 var out = "C:/LocalStudio/Backups/codex-2026-10-30/camp-ford-review"
 DirAccess.make_dir_recursive_absolute(out)
 var suffix = "v4"
 for s in shots:
  p.global_position = s[1]; p.visible = str(s[0]) != "camp_log_fire"; camera.global_position = s[2]; camera.look_at(s[3], Vector3.UP)
  await cap.shot(self, out.path_join(str(s[0])+"_"+suffix+".png"), "")
 print("CFREVIEW RESULT PASS"); quit()
