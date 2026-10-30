extends SceneTree
const Lib=preload("res://tests/opening_test_lib.gd")
const Cap=preload("res://tests/capture_lib.gd")
func _initialize(): run.call_deferred()
func run():
 var L=Lib.new(self,"BODYCAP")
 if not await L.load_scene():quit(1);return
 var p=L.player();p.set_physics_process(false);p.set_process(false)
 var cap=Cap.new();cap.hide_hud(self)
 p.visual.rotation.y=PI;p.call("_shoulder_camera")
 var cam=p.camera
 var newer=p.visual
 var older=load("res://assets/character/standin_body.glb").instantiate();p.add_child(older);older.rotation.y=PI
 var ap=AnimationPlayer.new();older.add_child(ap);ap.root_node=ap.get_path_to(older);ap.add_animation_library("ual1",load("res://assets/character/ual1_lib.res").duplicate(true))
 var shots=[]
 for clip in ["Idle","Jog_Fwd"]:
  for old in [true,false]:
   older.visible=old;newer.visible=not old
   var anim=ap if old else p.animator
   anim.play("ual1/"+clip);anim.seek(0.2 if clip=="Jog_Fwd" else 0.0,true);anim.speed_scale=0
   await process_frame
   cap.clear_line(cam,Cap.world_aabb([older if old else newer]),[p])
   shots.append(await cap.shot(self,"",("OLD stand-in" if old else "NEW mannequin v5")+" | "+("idle" if clip=="Idle" else "run, sampled pose")+" | "+cap.describe()))
   cap.restore()
 var top=Cap.side_by_side(shots[0],shots[1]);var bottom=Cap.side_by_side(shots[2],shots[3])
 var result=Image.create_empty(top.get_width(),top.get_height()+bottom.get_height()+8,false,Image.FORMAT_RGBA8)
 result.fill(Color(0.05,0.05,0.05));result.blit_rect(top,Rect2i(Vector2i.ZERO,top.get_size()),Vector2i.ZERO);result.blit_rect(bottom,Rect2i(Vector2i.ZERO,bottom.get_size()),Vector2i(0,top.get_height()+8))
 var out=ProjectSettings.globalize_path("res://evidence/body_swap_standin_vs_v5.jpg");result.save_jpg(out,.85)
 print("BODYCAP saved ",out);print("BODYCAP RESULT PASS");quit()
