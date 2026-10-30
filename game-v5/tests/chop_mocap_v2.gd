extends SceneTree
const Cap = preload("res://tests/capture_lib.gd")
const Meas = preload("res://tests/measure_chop_arm.gd")
class Drive extends SkeletonModifier3D:
 var callback: Callable
 func _process_modification_with_delta(_d: float) -> void:
  if callback.is_valid(): callback.call()
class Record extends SkeletonModifier3D:
 var callback: Callable
 func _process_modification_with_delta(_d: float) -> void:
  if callback.is_valid(): callback.call()
var rig: Skeleton3D
var body: Node3D
var ap: AnimationPlayer
var axe: Node3D
var target: Node3D
var pole: Node3D
var camera: Camera3D
var frame_number := 0
var rows := {}
var grip: Transform3D
var rest: Array
var cap: RefCounted
func _initialize() -> void: _run.call_deferred()
func pt(n: String) -> Vector3: return rig.global_transform * rig.get_bone_global_pose(rig.find_bone(n)).origin
func model_frame() -> Transform3D:
 return rig.global_transform * rig.get_bone_global_pose(rig.find_bone("RightHand")) * grip * Transform3D(Basis.IDENTITY,Vector3(0,-0.35,0))
func drive() -> void:
 var m := model_frame()
 target.global_position = m * Vector3(0,0.08,0)
 # Preserve the mocap elbow side as a pole; use an offset to avoid collinearity.
 pole.global_position = pt("LeftLowerArm") + (pt("LeftLowerArm") - pt("LeftUpperArm")).normalized() * 0.2
func segdist(p1: Vector3,q1: Vector3,p2: Vector3,q2: Vector3) -> float:
 var d1 := q1-p1; var d2 := q2-p2; var r := p1-p2
 var a := d1.dot(d1); var e := d2.dot(d2); var f := d2.dot(r)
 var s := 0.0; var t := 0.0
 if a <= 0.0000001 and e <= 0.0000001: return p1.distance_to(p2)
 if a <= 0.0000001: t = clampf(f/e,0,1)
 else:
  var c := d1.dot(r)
  if e <= 0.0000001: s = clampf(-c/a,0,1)
  else:
   var b := d1.dot(d2); var den := a*e-b*b
   if absf(den)>0.0000001: s = clampf((b*f-c*e)/den,0,1)
   t = (b*s+f)/e
   if t<0: t=0; s=clampf(-c/a,0,1)
   elif t>1: t=1; s=clampf((b-c)/a,0,1)
 return (p1+d1*s).distance_to(p2+d2*t)
func record() -> void:
 var m := model_frame(); var axis := m.basis.y.normalized()
 var hits := []
 # Thin proxies represent shaft and head, not exact mesh geometry.
 var props := [[m*Vector3(0,0.02,0),m*Vector3(0,0.72,0),0.025,"shaft"],[m*Vector3(-0.04,0.72,0),m*Vector3(0.20,0.72,0),0.035,"axe_head"]]
 var bodies := [[pt("Neck"),pt("Head")+Vector3.UP*0.12,0.12,"head"],[pt("Spine"),pt("Chest"),0.19,"torso"]]
 for a in props:
  for b in bodies:
   if segdist(a[0],a[1],b[0],b[1]) < a[2]+b[2]: hits.append(str(a[3])+":"+str(b[3]))
 var angles: Dictionary = Meas.arm_angles(rig,Meas.pack_pose(rig),rest)
 var h: Vector3 = m*Vector3(0.17,0.74,0)
 var shoulder := pt("RightUpperArm")
 rows[frame_number] = {"frame":frame_number,"handle_angle_deg":rad_to_deg(acos(clampf(absf(axis.dot(Vector3.UP)),0,1))),"left_target_error_m":pt("LeftHand").distance_to(target.global_position),"left_elbow_bend_deg":angles.Left.elbow_bend_deg,"left_wrist_bend_deg":angles.Left.wrist_bend_deg,"hits":hits,"axe_head":[h.x,h.y,h.z],"right_shoulder":[shoulder.x,shoulder.y,shoulder.z],"blade_axis":[m.basis.x.x,m.basis.x.y,m.basis.x.z]}
func _run() -> void:
 var world := Node3D.new(); root.add_child(world)
 var env := WorldEnvironment.new(); env.environment=Environment.new(); env.environment.background_mode=Environment.BG_COLOR; env.environment.background_color=Color(0.34,0.39,0.42); env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color=Color(0.75,0.75,0.75); world.add_child(env)
 var sun := DirectionalLight3D.new(); sun.rotation_degrees=Vector3(-48,-35,0); world.add_child(sun)
 var ground := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size=Vector2(20,20); ground.mesh=plane; var mat := StandardMaterial3D.new(); mat.albedo_color=Color(0.12,0.14,0.15); ground.material_override=mat; world.add_child(ground)
 body=load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate(); world.add_child(body); rig=body.find_children("*","Skeleton3D",true,false)[0]
 for child in body.find_children("*","AnimationPlayer",true,false): child.active=false
 ap=AnimationPlayer.new(); body.add_child(ap); ap.root_node=ap.get_path_to(body); var lib:=AnimationLibrary.new(); lib.add_animation("chop",load("res://assets/characters/mannequin/chop_two_hand_mocap.res")); ap.add_animation_library("mocap",lib)
 rest=Meas.globals(rig,Meas.rest_pose(rig))
 var idx:=rig.get_bone_rest(rig.find_bone("RightIndexProximal")).origin; var little:=rig.get_bone_rest(rig.find_bone("RightLittleProximal")).origin; var middle:=rig.get_bone_rest(rig.find_bone("RightMiddleProximal")).origin
 var shaft: Vector3=(idx-little).normalized(); var forward: Vector3=(middle-shaft*middle.dot(shaft)).normalized()
 grip=Transform3D(Basis(forward,shaft,forward.cross(shaft)).orthonormalized(),middle.normalized()*0.055)
 var att:=BoneAttachment3D.new(); att.bone_name="RightHand"; rig.add_child(att)
 axe=load("res://assets/adapted/woodland_gather_axe.glb").instantiate(); att.add_child(axe)
 var model:=axe.get_node("GatherAxe_Woodland_ROOT") as Node3D
 axe.transform=grip * Transform3D(Basis.IDENTITY,Vector3(0,-0.35,0)) * model.transform.affine_inverse()
 target=Node3D.new(); target.name="LeftGripTarget"; world.add_child(target); pole=Node3D.new(); pole.name="LeftElbowPole"; world.add_child(pole)
 var driver:=Drive.new(); driver.callback=drive; rig.add_child(driver)
 var ik:=TwoBoneIK3D.new(); rig.add_child(ik); ik.setting_count=1; ik.set_root_bone_name(0,"LeftUpperArm"); ik.set_middle_bone_name(0,"LeftLowerArm"); ik.set_end_bone_name(0,"LeftHand"); ik.set_target_node(0,ik.get_path_to(target)); ik.set_pole_node(0,ik.get_path_to(pole))
 var recorder:=Record.new(); recorder.callback=record; rig.add_child(recorder)
 camera=Camera3D.new(); camera.fov=46; camera.near=0.05; world.add_child(camera); camera.current=true; cap=Cap.new(); cap.settle_frames=3
 ap.play("mocap/chop"); ap.pause()
 for f in 127:
  frame_number=f; ap.seek(float(f)/60.0,true); await process_frame; await process_frame
 var samples:=[]; for f in 127: samples.append(rows.get(f,{}))
 var out:=FileAccess.open("res://evidence/chop_mocap_v2_measurements.json",FileAccess.WRITE); out.store_string(JSON.stringify({"samples":samples,"proxies":"shaft r0.025 m, head r0.035 m, skull r0.12 m, torso r0.19 m; approximate"},"  ")); out.close()
 var sheet:=Image.create_empty(2000,900,false,Image.FORMAT_RGBA8); var frames:=[0,72,89,101,113]; var labels:=["READY","WIND-UP TOP","DOWNSWING","IMPACT","FOLLOW-THROUGH"]; var views:=["GAMEPLAY","SIDE","FRONT 3/4"]
 for view in 3:
  var look:=Vector3(0,1.05,0.15)
  if view==0: camera.global_position=Vector3(-0.4,1.7,-2.8); camera.look_at(look)
  elif view==1: Cap.frame(camera,look,Vector3(1,0,0),3.0,0.35)
  else: Cap.frame(camera,look,Vector3(-1,0,1),3.0,0.35)
  for col in 5:
   frame_number=frames[col]; ap.seek(float(frame_number)/60.0,true); await process_frame; await process_frame
   var im: Image=await cap.shot(self,"","MOCAP V2 | %s | %s | f%d" % [views[view],labels[col],frame_number]); im.resize(400,300,Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGBA8); sheet.blit_rect(im,Rect2i(Vector2i.ZERO,Vector2i(400,300)),Vector2i(col*400,view*300))
 var err:=sheet.save_jpg(ProjectSettings.globalize_path("res://evidence/chop_mocap_v2_sheet.jpg"),0.84)
 if err!=OK or rows.size()!=127: print("CHOPV2 RESULT FAIL ",err," rows ",rows.size()); quit(1); return
 print("CHOPV2 RESULT PASS"); quit(0)
