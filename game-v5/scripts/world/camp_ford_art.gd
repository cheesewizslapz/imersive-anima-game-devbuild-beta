extends RefCounted
## Exterior dressing. Positions remain separate from opening marker and interaction nodes.
const KIT = "res://assets/adapted/camp_kit/"
const CAMP = "res://assets/adapted/camp/"
const FORD = "res://assets/adapted/ford/"
var host: Node
var sites: RefCounted
func setup(h: Node, s: RefCounted) -> RefCounted:
 host = h; sites = s
 return self
func place(parent: Node3D, path: String, x: float, z: float, size: Vector3, angle: float = 0.0, foundation: bool = false) -> Node3D:
 var y: float = sites.call("ground", x, z)
 var low = y; var high = y
 if foundation:
  for ix in range(-2, 3):
   for iz in range(-2, 3):
    var yy: float = sites.call("ground", x + size.x * ix / 4.0, z + size.z * iz / 4.0)
    low = minf(low, yy); high = maxf(high, yy)
  y = high - 0.08
 var root = Node3D.new(); root.name = path.get_file().get_basename(); root.position = Vector3(x,y,z); root.rotation.y = angle; parent.add_child(root)
 var model = (load(path) as PackedScene).instantiate(); root.add_child(model)
 if path.begins_with(KIT):
  for part in model.find_children("*", "MeshInstance3D", true, false):
   var tag = str(part.name).to_lower()
   if "teal" in tag or "lamp" in tag:
    var muted = StandardMaterial3D.new(); muted.roughness = 0.9
    muted.albedo_color = Color(0.26, 0.19, 0.12) if "teal" in tag else Color(0.65, 0.32, 0.09)
    if "lamp" in tag: muted.emission_enabled = true; muted.emission = Color(0.65, 0.22, 0.04); muted.emission_energy_multiplier = 0.5
    part.material_override = muted
 var body = StaticBody3D.new(); root.add_child(body)
 var shape = CollisionShape3D.new(); var box = BoxShape3D.new(); box.size = size; shape.shape = box; shape.position.y = size.y / 2; body.add_child(shape)
 if foundation and high - low > 0.12:
  var foot = MeshInstance3D.new(); var mesh = BoxMesh.new(); mesh.size = Vector3(size.x, high - low + 0.18, size.z); foot.mesh = mesh; foot.position.y = -mesh.size.y / 2 + 0.05
  var mat = StandardMaterial3D.new(); mat.albedo_color = Color(0.31,0.29,0.25); mat.roughness = 1.0; foot.material_override = mat; root.add_child(foot)
 return root
# Lowest sampled height beneath a footprint, in world coordinates.
func footprint_low(x: float, z: float, sx: float, sz: float, angle: float = 0.0) -> float:
 var low = INF
 for ix in range(-2, 3):
  for iz in range(-2, 3):
   var v = Vector3(sx * ix / 4.0, 0, sz * iz / 4.0).rotated(Vector3.UP, angle)
   low = minf(low, float(sites.call("ground", x + v.x, z + v.z)))
 return low

# Place a scanned prop with its visible lowest point on the sampled ground.
func scanned(parent: Node3D, name_: String, x: float, z: float, size: Vector3, angle: float = 0.0, only: String = "") -> Node3D:
 var root = Node3D.new(); root.name = name_; root.position = Vector3(x, footprint_low(x,z,maxf(size.x,0.4),maxf(size.z,0.4),angle), z); root.rotation.y = angle; parent.add_child(root)
 var model = (load(CAMP+name_+"/"+name_+".gltf") as PackedScene).instantiate(); root.add_child(model)
 if only != "":
  for child in model.get_children():
   if child.name != only: child.free()
 var bounds = AABB(); var found = false
 for part in model.find_children("*", "MeshInstance3D", true, false):
  var box = (root.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
  bounds = bounds.merge(box) if found else box; found = true
 if found: model.position -= Vector3(bounds.get_center().x, bounds.position.y, bounds.get_center().z)
 if size != Vector3.ZERO:
  var body = StaticBody3D.new(); root.add_child(body)
  var col = CollisionShape3D.new(); var box = BoxShape3D.new(); box.size = size; col.shape = box; col.position.y = size.y*0.5; body.add_child(col)
 return root

# Each source object is a trunk section, with its underside at the local origin.
func camp_log(parent: Node3D, part_name: String, x: float, z: float, angle: float, stacked: float = 0.0) -> void:
 var source = (load("res://assets/adapted/thaelun_logs.glb") as PackedScene).instantiate()
 var part = source.find_child(part_name, true, false) as MeshInstance3D
 if part == null:
  push_error("Missing camp log " + part_name); source.free(); return
 var mesh = part.duplicate() as MeshInstance3D
 mesh.transform = Transform3D.IDENTITY
 var root = Node3D.new(); root.name = part_name; parent.add_child(root)
 var half_len = .6 if part_name.begins_with("LOG_SEAT") else .20
 var dx = cos(angle)*half_len; var dz = -sin(angle)*half_len
 var y0: float = sites.call("ground",x-dx,z-dz); var y1: float = sites.call("ground",x+dx,z+dz)
 root.position = Vector3(x,footprint_low(x,z,half_len*2.0,.32,angle)+stacked,z)
 root.basis = Basis(Vector3.UP,angle) * Basis(Vector3.FORWARD,-atan2(y1-y0,2.0*half_len))
 mesh.scale = Vector3.ONE * 0.95; root.add_child(mesh)
 var bark = ShaderMaterial.new(); bark.shader = load("res://shaders/native_bark.gdshader")
 bark.set_shader_parameter("bark_detail",load("res://assets/materials/bark_brown_02/bark_brown_02_diff_2k.jpg"))
 bark.set_shader_parameter("bark_surface",load("res://assets/materials/bark_brown_02/bark_brown_02_arm_2k.jpg"))
 var wood = StandardMaterial3D.new(); wood.albedo_color = Color(.42,.29,.18); wood.roughness = .85
 mesh.set_surface_override_material(0,bark)
 if mesh.mesh.get_surface_count() > 1: mesh.set_surface_override_material(1,wood)
 var body = StaticBody3D.new(); root.add_child(body)
 var col = CollisionShape3D.new(); var box = BoxShape3D.new()
 box.size = Vector3(1.25,.38,.38) if part_name.begins_with("LOG_SEAT") else Vector3(.45,.19,.35)
 col.shape = box; col.position.y = box.size.y/2.0; body.add_child(col)
 source.free()

func camp() -> void:
 var root = Node3D.new(); root.name = "CampExterior"; host.world.add_child(root)
 var c: Vector3 = sites.call("pos", "SITE_OPEN_CAMP")
 var pit = scanned(root,"stone_fire_pit",c.x,c.z,Vector3(1.2,0.25,1.2))
 fire_particles(pit, "Flames", "flame_01.png", 92, 0.85, Color(1.0,0.35,0.035,0.75), true, 0.34, 1.2)
 fire_particles(pit, "Embers", "spark_01.png", 12, 1.5, Color(1.0,0.36,0.03,0.8), true, 0.07, 1.5)
 fire_particles(pit, "Smoke", "whitePuff00.png", 22, 2.5, Color(0.25,0.25,0.25,0.13), false, 0.42, 0.65)
 var light = OmniLight3D.new(); light.position.y = 0.8; light.light_color = Color(1.0,0.43,0.12); light.light_energy = 0.7; light.omni_range = 6.0; light.set_script(load("res://scripts/world/camp_fire_light.gd")); pit.add_child(light)
 # Radial positions at 120 degrees; each log axis is tangent to its circle.
 for i in 3:
  var a = -PI/2.0 + TAU * float(i)/3.0
  camp_log(root,"LOG_SEAT_"+str(i+1),c.x+1.8*cos(a),c.z+1.8*sin(a),-a-PI/2.0)
 # Shelter is behind the north seat, with the low roof edge on the ground.
 scanned_shelter(root,"homestead_roof_half.glb",c.x,c.z-6.6)
 # Bark-covered trunk sections used as thin support poles.
 for dx in [-2.15,2.15]:
  camp_pole(root,c.x+dx,c.z-5.35,1.95,false)
 camp_pole(root,c.x,c.z-5.35,4.4,true)
 # Supply interaction remains accessible at its original marker.
 scanned(root,"wooden_crate_01",c.x-2.9,c.z+.7,Vector3(.8,.34,.42))
 for dx in [-1.3,1.3]:
  scanned(root,"wooden_barrels_01",c.x+dx,c.z-6.15,Vector3(.74,.92,.74),0.0,"wooden_barrels_01_barrel01")
 scanned(root,"wooden_crate_01",c.x+.35,c.z-6.3,Vector3(.8,.34,.42))
 scanned(root,"wicker_basket_01",c.x-.45,c.z-6.15,Vector3.ZERO)
 scanned(root,"wooden_bucket_01",c.x+2.0,c.z-6.3,Vector3(.35,.35,.35))
 # Two closely stacked tiers of split wood; pieces retain their bark surface.
 for i in 6:
  camp_log(root,"LOG_SPLIT_"+str(i%3+1),c.x+3.3,c.z-6.85+float(i%3)*.27+(0.13 if i >= 3 else 0.0),0.0,0.0 if i < 3 else .17)
 camp_forest(c)

func fire_particles(parent: Node3D, label: String, texture: String, count: int, life: float, tint: Color, additive: bool, size: float, speed: float) -> void:
 var particles = GPUParticles3D.new(); particles.name = label; particles.amount = count; particles.lifetime = life; particles.preprocess = life; particles.position.y = .25
 particles.visibility_aabb = AABB(Vector3(-3,-1,-3),Vector3(6,8,6)); particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var process = ParticleProcessMaterial.new(); process.direction = Vector3.UP; process.spread = 18.0; process.gravity = Vector3(0,.25,0); process.initial_velocity_min = speed*.65; process.initial_velocity_max = speed
 process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; process.emission_sphere_radius = .25
 process.scale_min = .65; process.scale_max = 1.1
 var curve = Curve.new(); curve.add_point(Vector2(0,1)); curve.add_point(Vector2(1,.05)); var curve_tex = CurveTexture.new(); curve_tex.curve = curve; process.scale_curve = curve_tex
 particles.process_material = process
 var quad = QuadMesh.new(); quad.size = Vector2(size,size)
 var material = StandardMaterial3D.new(); material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; material.albedo_texture = load(CAMP+"particles/"+texture); material.albedo_color = tint; material.vertex_color_use_as_albedo = true
 if additive: material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
 quad.material = material; particles.draw_pass_1 = quad; parent.add_child(particles)

func camp_pole(parent: Node3D, x: float, z: float, length: float, horizontal: bool) -> void:
 var source = (load("res://assets/adapted/thaelun_logs.glb") as PackedScene).instantiate()
 var part = source.find_child("LOG_SEAT_1",true,false) as MeshInstance3D
 var mesh = part.duplicate() as MeshInstance3D; mesh.transform = Transform3D.IDENTITY
 var box = mesh.get_aabb(); var node = Node3D.new(); node.name = "BarkPole"; parent.add_child(node)
 var bark = ShaderMaterial.new(); bark.shader = load("res://shaders/native_bark.gdshader"); bark.set_shader_parameter("bark_detail",load("res://assets/materials/bark_brown_02/bark_brown_02_diff_2k.jpg")); bark.set_shader_parameter("bark_surface",load("res://assets/materials/bark_brown_02/bark_brown_02_arm_2k.jpg")); mesh.set_surface_override_material(0,bark)
 mesh.scale = Vector3(length/box.size.x,.12/box.size.y,.12/box.size.z)
 if horizontal:
  node.position = Vector3(x,float(sites.call("ground",x,z))+1.95,z)
 else:
  node.position = Vector3(x,float(sites.call("ground",x,z))+length*.5,z); node.rotation.z = PI/2.0
 node.add_child(mesh); source.free()

func camp_forest(c: Vector3) -> void:
 for i in 48:
  var a = TAU*float(i)/48.0; var radius = 22.0 + 2.0*sin(float(i)*2.3)
  var x = c.x+cos(a)*radius; var z = c.z+sin(a)*radius
  var tree: Node3D = host.call("_model", "res://assets/adapted/thaelun_background.glb", Vector3(x,float(sites.call("ground",x,z))-.1,z), Vector3.ONE*1.1,float(i)*1.7,"CampForestTree")
  if tree != null:
   host.call("_adapt_plant",tree,Color(.64,.85,.66))
   for part in tree.find_children("*", "MeshInstance3D", true, false): part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 for i in 24:
  var a = TAU*float(i)/24.0; var x = c.x+cos(a)*19.0; var z = c.z+sin(a)*19.0
  var fern: Node3D = host.call("_model","res://assets/catalogue/fern_02/fern_02_1k.gltf",Vector3(x,float(sites.call("ground",x,z)),z),Vector3.ONE*1.25,float(i)*1.3,"CampUnderstory")
  if fern != null: host.call("_adapt_plant",fern,Color(.65,.85,.65))

func scanned_shelter(parent: Node3D, file: String, x: float, z: float) -> Node3D:
 var root = Node3D.new(); root.name = "HomesteadLeanTo"; parent.add_child(root)
 root.position = Vector3(x,float(sites.call("ground",x,z)),z)
 var model = (load(CAMP+file) as PackedScene).instantiate(); root.add_child(model)
 # The exported roof includes pale plaster end triangles and a pale ridge.
 for part in model.find_children("*", "MeshInstance3D", true, false):
  for surface in part.mesh.get_surface_count():
   var old = part.mesh.surface_get_material(surface)
   if old == null: continue
   var mat_name = str(old.resource_name)
   if "Plaster" in mat_name:
    var canvas = StandardMaterial3D.new(); canvas.albedo_color = Color(.12,.10,.07); canvas.roughness = 1.0; part.set_surface_override_material(surface,canvas)
   elif "ThaelunPost" in mat_name:
    var bark = ShaderMaterial.new(); bark.shader = load("res://shaders/native_bark.gdshader"); bark.set_shader_parameter("bark_detail",load("res://assets/materials/bark_brown_02/bark_brown_02_diff_2k.jpg")); bark.set_shader_parameter("bark_surface",load("res://assets/materials/bark_brown_02/bark_brown_02_arm_2k.jpg")); part.set_surface_override_material(surface,bark)
 return root

func ford(parent: Node3D) -> void:
 var c: Vector3 = sites.call("pos", "SITE_OPEN_TOWN")
 # Use the same pivot, sizing and material adaptation as the homestead forest.
 var spots = []
 for i in range(-4,5):
  spots.append(Vector2(i*11.0,-46.0)); spots.append(Vector2(i*11.0,46.0))
 for i in range(-3,4):
  spots.append(Vector2(-49.0,i*12.0)); spots.append(Vector2(49.0,i*12.0))
 spots.append_array([Vector2(-36,-37),Vector2(-25,-38),Vector2(-14,-40),Vector2(0,-40),Vector2(14,-40),Vector2(25,-38),Vector2(36,-37),Vector2(-36,37),Vector2(-25,38),Vector2(-14,40),Vector2(0,40),Vector2(14,40),Vector2(25,38),Vector2(36,37)])
 spots.append_array([Vector2(-26,-27),Vector2(-27,29),Vector2(32,-30),Vector2(33,29)])
 for i in spots.size():
  var p: Vector2 = spots[i]; var x = c.x+p.x; var z = c.z+p.y
  var giant = i >= spots.size()-4
  var tree: Node3D = host.call("_model", "res://assets/adapted/thaelun_high_crown.glb" if giant else "res://assets/adapted/thaelun_background.glb", Vector3(x,float(sites.call("ground",x,z))-0.1,z), Vector3.ONE * (1.8 if giant else 1.1), float(i)*1.7, "FordForestTree")
  if tree != null:
   host.call("_adapt_plant",tree,Color(.64,.85,.66))
   for part in tree.find_children("*", "MeshInstance3D", true, false): part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if giant:
    var body = StaticBody3D.new(); tree.add_child(body); var col = CollisionShape3D.new(); var shape = CylinderShape3D.new(); shape.radius = 0.5; shape.height = 3.0; col.shape = shape; col.position.y = 1.5; body.add_child(col)
 # The same fern asset and tint as the homestead understory, outside the street.
 for i in 16:
  var x = c.x - 39.0 + float(i % 8) * 11.0
  var z = c.z + (-34.0 if i < 8 else 34.0)
  var fern: Node3D = host.call("_model", "res://assets/catalogue/fern_02/fern_02_1k.gltf", Vector3(x,float(sites.call("ground",x,z)),z), Vector3.ONE * 1.25, float(i)*1.3, "FordUnderstory")
  if fern != null: host.call("_adapt_plant",fern,Color(.65,.85,.65))
 var rows = [
  ["bld_ocf_home_a.glb",-12,-16,Vector3(5.3,4.2,9.0)],
  ["bld_ocf_home_b.glb",0,-17,Vector3(9.0,4.0,6.0)],
  ["bld_ocf_civic_room.glb",15,-17,Vector3(12.5,5.0,9.4)],
  ["bld_ocf_river_store.glb",-11,17,Vector3(8.8,4.0,10.2)],
  ["bld_ocf_workshop.glb",4,18,Vector3(9.0,4.0,10.2)] ]
 for row in rows: place(parent,FORD+row[0],c.x+row[1],c.z+row[2],row[3],0.0,true)
 for row in [["prp_market_stall_ochre.glb",-7,-8],["prp_market_stall_rust.glb",-3,-9],["prp_market_stall_teal.glb",1,-9]]:
  place(parent,FORD+row[0],c.x+row[1],c.z+row[2],Vector3(2.5,1.1,1.6))
 place(parent,FORD+"prp_wagon_bartle.glb",c.x-9,c.z+7,Vector3(4.5,1.2,1.5))
 for p in [Vector2(-15,7),Vector2(11,8)]: place(parent,KIT+"kit_lantern_post.glb",c.x+p.x,c.z+p.y,Vector3(0.25,2.8,0.25))
 place(parent,KIT+"kit_signpost.glb",c.x-14,c.z-3,Vector3(0.3,2.0,0.3))
 for x in [-15.0,-12.2,-9.4]: place(parent,KIT+"kit_fence.glb",c.x+x,c.z+10,Vector3(2.5,1.1,0.2))
