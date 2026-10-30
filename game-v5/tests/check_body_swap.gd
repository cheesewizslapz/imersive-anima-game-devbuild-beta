extends SceneTree
func _initialize():
 call_deferred("check")
func check():
 var lib=load("res://assets/character/ual1_lib.res")
 var clips=["Idle","Walk","Jog_Fwd","Sprint","Jump_Start","Jump","Jump_Land","Sword_Attack"]
 var missing=[]
 for c in clips:
  print("CLIP ",c," ",lib.has_animation(c))
  if not lib.has_animation(c):missing.append("clip "+c)
 for path in ["res://assets/character/standin_body.glb","res://assets/characters/mannequin/mannequin_grey.glb"]:
  var obj=load(path).instantiate();root.add_child(obj)
  var rigs=obj.find_children("*","Skeleton3D",true,false)
  if rigs.is_empty():print("NO RIG ",path);missing.append("rig "+path);continue
  var rig=rigs[0];var bones={}
  for c in clips:
   if not lib.has_animation(c):continue
   var anim=lib.get_animation(c)
   for t in anim.get_track_count():
    var p=anim.track_get_path(t);var b=str(p).get_slice(":",1)
    if b!="":bones[b]=true
    if not obj.has_node(NodePath(str(p).get_slice(":",0))):missing.append(path+" track node "+str(p))
  for b in ["Hips","Spine","Chest","UpperChest","Head","RightShoulder","LeftUpperArm","RightUpperArm","RightHand","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot"]:bones[b]=true
  for f in ["Index","Middle","Ring","Little"]:
   for part in ["Proximal","Intermediate","Distal"]:bones["Right"+f+part]=true
  for b in ["RightThumbMetacarpal","RightThumbProximal","RightThumbDistal"]:bones[b]=true
  var names=bones.keys();names.sort();print("TRACK AND REQUIRED BONES ",names)
  var absent=[]
  for b in bones:
   if rig.find_bone(b)<0:absent.append(b)
  print("BODY ",path," root_scale=",obj.scale," rig=",rig.get_path()," bones=",rig.get_bone_count()," missing=",absent)
  var box=AABB();var first=true
  for m in obj.find_children("*","MeshInstance3D",true,false):
   var wb=obj.global_transform.affine_inverse()*m.global_transform*m.get_aabb()
   box=wb if first else box.merge(wb);first=false
  print("BODY AABB ",box)
  if path.contains("mannequin_grey") and not absent.is_empty():missing.append_array(absent)
  obj.queue_free()
 print("MISSING ",missing)
 print("BODY CHECK RESULT ","PASS" if missing.is_empty() else "FAIL")
 quit(0 if missing.is_empty() else 1)
