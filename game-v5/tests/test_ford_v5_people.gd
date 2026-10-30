extends SceneTree
const Lib = preload("res://tests/opening_test_lib.gd")
const Cap = preload("res://tests/capture_lib.gd")
func _initialize(): _run.call_deferred()
func _run():
 var l = Lib.new(self,"FORDPEOPLE")
 if not await l.load_scene(): print("FORDPEOPLE RESULT FAIL"); quit(1); return
 await l.choose_origin_first()
 var family: Dictionary = l.op.get("npcs")
 var town: Dictionary = l.op2().get("npcs")
 for group in [family,town]:
  for id in group:
   var actor: Node = group[id]
   var aps = actor.find_children("*", "AnimationPlayer", true, false)
   l.check(aps.size() == 1, str(id)+" has one animation player")
   if aps.size() == 1:
    var ap: AnimationPlayer = aps[0]
    l.check(ap.current_animation == "ual1/Idle" and ap.is_playing(), str(id)+" plays idle")
    l.check(ap.get_animation("ual1/Idle").loop_mode == Animation.LOOP_LINEAR, str(id)+" idle loops")
 var first: Node = family["ROLE_PARENT_A"]
 var anim: AnimationPlayer = first.find_children("*","AnimationPlayer",true,false)[0]
 var initial = anim.current_animation_position
 await l.frames(30)
 l.check(anim.current_animation_position != initial, "idle advances")
 await l.use_at("ROLE_PARENT_A")
 var body: Node3D = first.get("body")
 var dir: Vector3 = l.player().global_position - first.global_position; dir.y = 0
 l.check(Vector3(sin(body.global_rotation.y),0,cos(body.global_rotation.y)).dot(dir.normalized()) > .99, "speaker faces player on use")
 l.check(l.busy(), "real family dialogue opens")
 var cap = Cap.new(); cap.settle_frames = 8
 await cap.shot(self,"C:/LocalStudio/Backups/codex-2026-10-30/ford-v5/real_dialogue.png", "")
 print("FORDPEOPLE RESULT ", "PASS" if l.fails.is_empty() else "FAIL")
 quit(0 if l.fails.is_empty() else 1)
