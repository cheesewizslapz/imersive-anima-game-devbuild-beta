extends Node3D
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## Woodland homestead module (build-1-40 A3, 2026-10-20, PROVISIONAL). The family home, its forest patch and the
## starter gathering, ported from the woodland art pilot (anima-visual-pilot scripts/pilot.gd, rev 31 sealed / rev 32
## wrist built; sha256 of every ported pilot file in res://data/homestead/PORT-MANIFEST.json) into the 8 km hub world.
## Mounted once from scripts/hub_main.gd _ready as res://scenes/homestead/homestead.tscn: this root sits at the pilot's
## world origin (-1496, -14.354, 904) (data/homestead/site.json origin_world_xyz, canon terrain_fit frame), so every
## pilot placement keeps its local coordinates under the child "HomesteadWorld".
## Not ported (the game owns it): the pilot ground mesh and its HeightMapShape3D (Terrain3D has the identical heights;
## the home pad and trail are a zone in look/anima_world/terrain3d_toon.gdshader), the pilot WorldEnvironment and sun
## (the hub's Sky/DayNight lights it; the homestead lights join the "lamps" / "night_lights" groups), the pilot player
## and camera (the game Player), its HUD label, the Sonniss forest ambience (licence), the N / M / F6 / F9 / Esc keys,
## the quit handler (auto_accept_quit is never touched) and all capture / verify / review code.
## height_at() still reads data/homestead/terrain.f32 (a 1 m sample of the same ground), so the rng placement
## (seed 412803, same call order) matches the pilot, except where a canopy tree would stand in water.

const SITE_JSON := "res://data/homestead/site.json"
const STARTER_JSON := "res://data/homestead/starter_resources.json"
const PIVOT_JSON := "res://assets/homestead/adapted/thaelun-pivot.json"
const TERRAIN_F32 := "res://data/homestead/terrain.f32"
const WATER_JSON := "res://data/world8k/water_sources.json"
const StarterResources := preload("res://scripts/homestead/starter_resources.gd")
const ForestAccents := preload("res://scripts/homestead/forest_accents.gd")
const OpeningStaging := preload("res://scripts/homestead/opening_staging.gd")   ## build-1-40 C1
const OpeningDirector := preload("res://scripts/campaign/opening_director.gd")  ## build-1-40 C1
## Pilot material folders, listed by name: a DirAccess listing of res:// returns .import entries in exported builds.
const MATERIAL_FILES := {
	"dark_wood": ["dark_wood_diff_2k.jpg", "dark_wood_nor_gl_2k.jpg", "dark_wood_arm_2k.jpg"],
	"bark_brown_02": ["bark_brown_02_diff_2k.jpg", "bark_brown_02_nor_gl_2k.jpg", "bark_brown_02_arm_2k.jpg"],
	"brown_planks_03": ["brown_planks_03_diff_2k.jpg", "brown_planks_03_nor_gl_2k.jpg", "brown_planks_03_arm_2k.jpg"],
	"forest_floor": ["forest_floor_diff_2k.jpg", "forest_floor_nor_gl_2k.jpg", "forest_floor_arm_2k.jpg"],
}

var rng=RandomNumberGenerator.new()
var cfg: Dictionary
var heights: PackedFloat32Array
var n=181
var ground_origin=Vector2(-90,-90)
var world: Node3D
## The game Player (group "player"); starter_resources reaches it through the gathering actor adapter.
var player: Node3D
var floor_y=.229
var wood: StandardMaterial3D
var bark: StandardMaterial3D
var stone: StandardMaterial3D
var bronze: StandardMaterial3D
var roof_mat: StandardMaterial3D
var loaded: Dictionary={}
var mats: Dictionary={}
var leaf_mesh: ArrayMesh
var path_points=[Vector2(0,8),Vector2(8,14),Vector2(21,17),Vector2(32,26),Vector2(40,37),Vector2(55,45)]
## Members the other ported scripts read from their host (kept so they need no pilot-only branches).
var capture_mode=false
var verify_mode=false
var audio_muted=false
var canopy_pivot=Vector3.ZERO
var fan_mesh: ArrayMesh
var interior_fill: OmniLight3D
var foliage_cutout_surfaces=0
var table_triangles={}
var table_contact_records=[]
var cladding_boards=0
var trail_flora_stats={}
var forest_accents={}
var starter_resources: Node
## build-1-40 C1: the opening staging (scripts/homestead/opening_staging.gd) and director (scripts/campaign/opening_director.gd).
var opening_staging: OpeningStaging
var opening_director: OpeningDirector
var resource_dressing_nodes=[]
var resource_rosettes_lowered=0
## Water in this patch (local XZ + radius + 2 m, from data/world8k/water_sources.json): no canopy tree stands in it.
var water_exclusions: Array=[]
## Every light the module made (all in the day/night groups; only KitchenWarmth casts shadows).
var lights: Array[Light3D]=[]
## Draw-call / node batching (A3 fix round, 2026-10-20): the pilot made one MeshInstance3D (and often one material) per
## tube, rosette blade, adapted plant surface and pollen mote: about 2800 nodes. Same rng draws, same geometry, now merged
## per material and 24 m cell (tubes) or a MultiMesh per colour and cell (rosette blades), with shared adapted materials.
const BATCH_CELL := 24.0
var _tube_batches: Dictionary={}
var _blade_batches: Dictionary={}
var _blade_mats: Dictionary={}
var _adapted_mats: Dictionary={}
var _batches_flushed=false
var batch_stats={}


func _ready() -> void:
	rng.seed=412803
	cfg=JSON.parse_string(FileAccess.get_file_as_string(SITE_JSON))
	resource_dressing_nodes=JSON.parse_string(FileAccess.get_file_as_string(STARTER_JSON)).nodes
	if FileAccess.file_exists(PIVOT_JSON):
		var p=JSON.parse_string(FileAccess.get_file_as_string(PIVOT_JSON)).pivot_source_xyz
		canopy_pivot=Vector3(p[0],p[1],p[2])
	heights=FileAccess.get_file_as_bytes(TERRAIN_F32).to_float32_array()
	n=int(cfg.patch_size);ground_origin=Vector2(cfg.patch_origin_local_xz[0],cfg.patch_origin_local_xz[1])
	floor_y=float(cfg.sites[0].proposed_finished_floor_y)-float(cfg.origin_world_xyz[1])
	_load_water()
	player=get_tree().get_first_node_in_group(&"player") as Node3D
	world=Node3D.new();world.name="HomesteadWorld";add_child(world)
	# Same order as the pilot minus _lighting/_terrain/_player/_ui/_ambience/_apply_time (none of them draws from rng).
	_materials();_homestead();_household_detail();_interior_finish();_house_cladding();_forest();_background_forest();_native_layers();_violet_flora();_native_tree_study();_trail_ecology();_dressing();forest_accents=ForestAccents.new().build(self)
	_flush_batches()
	starter_resources=StarterResources.new();starter_resources.name="StarterResources";add_child(starter_resources);starter_resources.setup(self)
	# build-1-40 C1 (2026-10-20): the chapter 55 opening staging (home, trail, camp and road objects; the garden gate) and the
	# opening director (clash, wagon, beat glue, World Tree hide, greybox Old Crown Ford and Dena's inn).
	# Both join the hub (this module's parent), not this node, so the homestead keeps its own four lights and nodes.
	opening_staging=OpeningStaging.new();opening_staging.home_floor=floor_world_y();get_parent().add_child.call_deferred(opening_staging)
	opening_director=OpeningDirector.new();opening_director.staging=opening_staging;get_parent().add_child.call_deferred(opening_director)
	print("HOMESTEAD ready at %s | geometry nodes %d | tubes %d in %d meshes | rosette blades %d in %d multimeshes | shared plant materials %d | lights %d" % [global_position,world.get_child_count(),int(batch_stats.tubes),int(batch_stats.tube_meshes),int(batch_stats.blades),int(batch_stats.blade_multimeshes),int(batch_stats.adapted_materials),lights.size()])


## The pilot origin in world space (site.json origin_world_xyz); the scene places this node there.
func origin_world() -> Vector3:
	return Vector3(float(cfg.origin_world_xyz[0]),float(cfg.origin_world_xyz[1]),float(cfg.origin_world_xyz[2]))


## World-space finished floor height of the house (canon proposed_finished_floor_y).
func floor_world_y() -> float:
	return float(cfg.sites[0].proposed_finished_floor_y)


func _load_water() -> void:
	if not FileAccess.file_exists(WATER_JSON):return
	var d=JSON.parse_string(FileAccess.get_file_as_string(WATER_JSON))
	if not (d is Dictionary):return
	var o=Vector2(float(cfg.origin_world_xyz[0]),float(cfg.origin_world_xyz[2]))
	for s in d.get("sources",[]):
		if not (s is Dictionary) or not s.has("x"):continue
		var local=Vector2(float(s.x),float(s.z))-o
		if local.length()<400:water_exclusions.append({"local_xz":local,"radius":float(s.get("radius_m",5.0))+2.0})


## A homestead light: in a day/night group, shadows only when asked (the pilot measured shadowed lights as its
## largest GPU cost: 12.8 of 26.5 ms).
func _light(l: OmniLight3D,group: StringName,shadow: bool) -> OmniLight3D:
	l.shadow_enabled=shadow;l.add_to_group(group);lights.append(l)
	return l


func height_at(x: float,z: float) -> float:
	var fx=clampf(x-ground_origin.x,0,n-1.001);var fz=clampf(z-ground_origin.y,0,n-1.001)
	var ix=int(fx);var iz=int(fz);var ax=fx-ix;var az=fz-iz
	return lerpf(lerpf(heights[iz*n+ix],heights[iz*n+ix+1],ax),lerpf(heights[(iz+1)*n+ix],heights[(iz+1)*n+ix+1],ax),az)

func _material(name: String,colour: Color,rough=.85) -> StandardMaterial3D:
	var m=StandardMaterial3D.new();m.resource_name=name;m.albedo_color=colour;m.roughness=rough
	return m

func _textured(name: String,colour: Color,uv_scale=1.0) -> StandardMaterial3D:
	var m=_material(name,colour)
	var folder="res://assets/homestead/materials/"+name+"/"
	for f in MATERIAL_FILES.get(name,[]):
		if not ResourceLoader.exists(folder+f):continue
		if "_diff_" in f:m.albedo_texture=load(folder+f)
		elif "_nor_gl_" in f:m.normal_enabled=true;m.normal_texture=load(folder+f);m.normal_scale=.55
		elif "_arm_" in f:m.roughness_texture=load(folder+f);m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.uv1_scale=Vector3(uv_scale,uv_scale,uv_scale)
	m.uv1_triplanar=true
	return m

func _materials() -> void:
	wood=_textured("dark_wood",Color(.77,.66,.49),.7)
	bark=_textured("bark_brown_02",Color(.65,.74,.57),1.5)
	roof_mat=_textured("brown_planks_03",Color(.32,.44,.33),1.5)
	stone=_textured("forest_floor",Color(.42,.47,.39),1)
	bronze=_material("Weathered native alloy",Color(.23,.29,.25),.44);bronze.metallic=.5


func _path_distance(p: Vector2) -> float:
	var d=10000.0
	for i in range(path_points.size()-1):
		var a=path_points[i];var b=path_points[i+1];var v=b-a
		var q=a+v*clampf((p-a).dot(v)/v.length_squared(),0,1);d=minf(d,p.distance_to(q))
	return d

func _mesh(mesh: Mesh,pos: Vector3,mat: Material,name: String,collision=false) -> MeshInstance3D:
	var mi=MeshInstance3D.new();mi.name=name;mi.mesh=mesh;mi.position=pos;mi.material_override=mat;world.add_child(mi)
	if collision:
		var body=StaticBody3D.new();var col=CollisionShape3D.new();col.shape=mesh.create_trimesh_shape();body.position=pos;body.add_child(col);world.add_child(body)
	return mi

func _box(pos: Vector3,size: Vector3,mat: Material,name="Timber",collision=false) -> MeshInstance3D:
	var mesh=BoxMesh.new();mesh.size=size
	return _mesh(mesh,pos,mat,name,collision)

func _tube(points: Array,radii: Array,mat: Material,name="LivingRoot",sides=10) -> MeshInstance3D:
	# Batched: the tube goes into one merged mesh per material and 24 m cell (no caller uses the returned node).
	if _batches_flushed:
		var single=SurfaceTool.new();single.begin(Mesh.PRIMITIVE_TRIANGLES);_tube_into(single,0,points,radii,sides)
		single.generate_tangents();return _mesh(single.commit(),Vector3.ZERO,mat,name)
	var c=points[0];var cell=Vector2i(floori(c.x/BATCH_CELL),floori(c.z/BATCH_CELL))
	var key="%d:%d:%d"%[mat.get_instance_id(),cell.x,cell.y]
	if not _tube_batches.has(key):
		var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tube_batches[key]={"st":st,"mat":mat,"base":0,"name":name,"count":0,"cell":cell}
	var batch=_tube_batches[key]
	batch.base=batch.base+_tube_into(batch.st,batch.base,points,radii,sides);batch.count=batch.count+1
	return null

## Appends one tube (the pilot's geometry, unchanged) to `st` with indices offset by `base`; returns its vertex count.
func _tube_into(st: SurfaceTool,base: int,points: Array,radii: Array,sides: int) -> int:
	var length=0.0
	for i in points.size():
		if i:length+=points[i].distance_to(points[i-1])
		var tangent=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
		var normal=tangent.cross(Vector3.UP).normalized()
		if normal.length()<.1:normal=Vector3.RIGHT
		var binormal=tangent.cross(normal).normalized()
		for j in sides+1:
			var angle=TAU*j/sides;var radial=normal*cos(angle)+binormal*sin(angle)
			st.set_normal(radial);st.set_uv(Vector2(float(j)/sides,length*.25));st.add_vertex(points[i]+radial*radii[i])
	for i in points.size()-1:
		for j in sides:
			var a=i*(sides+1)+j;var b=a+sides+1
			for q in [a,b,a+1,a+1,b,b+1]:st.add_index(base+q)
	return points.size()*(sides+1)

## Commits the merged tubes and the rosette-blade MultiMeshes (called once, after every builder ran).
func _flush_batches() -> void:
	_batches_flushed=true
	var tubes=0
	for key in _tube_batches:
		var batch=_tube_batches[key];batch.st.generate_tangents()
		var mi=MeshInstance3D.new();mi.name="Tubes_%s_%d_%d"%[batch.name,batch.cell.x,batch.cell.y];mi.mesh=batch.st.commit();mi.material_override=batch.mat;world.add_child(mi)
		tubes+=int(batch.count)
	var blades=0
	for key in _blade_batches:
		var batch=_blade_batches[key];var entries=batch.entries
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_custom_data=true;mm.mesh=leaf_mesh;mm.instance_count=entries.size()
		for i in entries.size():
			mm.set_instance_transform(i,entries[i][0]);mm.set_instance_custom_data(i,Color(entries[i][1],0,0,0))
		var node=MultiMeshInstance3D.new();node.name="NativeCurvedBlades_%s"%key.replace(":","_");node.multimesh=mm;node.material_override=_blade_mats[batch.variant]
		# Each pilot blade faded at 100 m; a cell batch fades at 100 m plus the cell's half diagonal.
		node.visibility_range_end=100+BATCH_CELL*.71;world.add_child(node)
		blades+=entries.size()
	batch_stats={"tubes":tubes,"tube_meshes":_tube_batches.size(),"blades":blades,"blade_multimeshes":_blade_batches.size(),"adapted_materials":_adapted_mats.size()}
	_tube_batches.clear();_blade_batches.clear()

func _homestead() -> void:
	var f=floor_y
	_box(Vector3(0,f-.22,0),Vector3(12,.44,9),stone,"RaisedStonePlinth",true)
	_box(Vector3(0,f+.02,0),Vector3(11.8,.12,8.8),wood,"HouseholdFloor",true)
	# Board walls leave a real doorway at the front and framed windows.
	for x in [-6.0,6.0]:
		_box(Vector3(x,f+1.9,0),Vector3(.22,3.8,9),wood,"SideWall",true)
		for z in [-4.3,0,4.3]:_tube([Vector3(x,f,z),Vector3(x*.99,f+2,z),Vector3(x*.97,f+4.4,z)],[.22,.20,.15],bark,"CurvedStructuralPost",12)
	# The rear window is a real opening, with solid sill/pier/header collision.
	for side in [-1.0,1.0]:_box(Vector3(side*3.65,f+1.9,-4.5),Vector3(4.7,3.8,.22),wood,"BackWallPier",true)
	_box(Vector3(0,f+.65,-4.5),Vector3(2.6,1.3,.22),wood,"BackWindowSill",true)
	_box(Vector3(0,f+3.4,-4.5),Vector3(2.6,.8,.22),wood,"BackWindowHeader",true)
	var rear_glass=_material("RearWindowGlass",Color(.25,.32,.27,.24),.18);rear_glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_box(Vector3(0,f+2.15,-4.5),Vector3(2.52,1.68,.05),rear_glass,"RearHouseholdWindow",true)
	# Close the curved gable ends, leaving the public doorway below.
	for z in [-4.51,4.51]:
		var g=SurfaceTool.new();g.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 30:
			var x1=-6.0+float(i)*12/30;var x2=-6.0+float(i+1)*12/30
			var y1=f+4.05+3.0*pow(1-absf(x1)/7.65,.72);var y2=f+4.05+3.0*pow(1-absf(x2)/7.65,.72)
			var pp=[Vector3(x1,f+3.8,z),Vector3(x2,f+3.8,z),Vector3(x1,y1,z),Vector3(x2,y2,z)]
			for j in [0,1,2,1,3,2]:g.set_uv(Vector2(pp[j].x*.3,pp[j].y*.3));g.add_vertex(pp[j])
		g.generate_normals();g.generate_tangents();var gm=wood.duplicate();gm.cull_mode=BaseMaterial3D.CULL_DISABLED;_mesh(g.commit(),Vector3.ZERO,gm,"ClosedCurvedGable")
	for x in [-4.0,4.0]:
		_box(Vector3(x,f+.65,4.5),Vector3(4,1.3,.22),wood,"FrontSill",true)
		_box(Vector3(x,f+3.45,4.5),Vector3(4,.7,.22),wood,"WindowHeader",true)
		for dx in [-1.6,1.6]:_box(Vector3(x+dx,f+2.1,4.5),Vector3(.8,1.6,.22),wood,"WindowPier",true)
	_box(Vector3(0,f+3.35,4.5),Vector3(4,.9,.24),wood,"DoorHeader",true)
	for x in [-1.35,1.35]:_box(Vector3(x,f+1.5,4.55),Vector3(.25,3.0,.35),bronze,"DoorJamb",true)
	# Close the unintended narrow bays beside the jambs, preserving the doorway.
	for side in [-1.0,1.0]:_box(Vector3(side*1.74,f+1.5,4.5),Vector3(.53,3.0,.22),wood,"DoorSideInfill",true)
	for x in [-4.0,4.0]:
		var glass=_material("AmberWindow",Color(.25,.32,.27,.24),.18);glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;glass.emission_enabled=true;glass.emission=Color(.8,.38,.08);glass.emission_energy_multiplier=.035
		_box(Vector3(x,f+2.2,4.48),Vector3(2.35,1.75,.05),glass,"WarmHouseholdWindow")
		for dx in [-.78,0,.78]:_box(Vector3(x+dx,f+2.2,4.6),Vector3(.07,1.85,.08),bronze,"WindowMullion")
		_box(Vector3(x,f+2.2,4.61),Vector3(2.4,.08,.08),bronze,"WindowTransom")
	for z in [-4.6,-1.6,1.6,4.6]:
		var pts=[];var rs=[]
		for i in 25:
			var x=-7.4+i*14.8/24;var y=f+4.0+3.0*pow(maxf(0,1-absf(x)/7.4),.72)
			pts.append(Vector3(x,y,z));rs.append(.17)
		_tube(pts,rs,bark,"ArchedRoofRib",10)
	# Thick curved roof strips; varied board tones avoid a flat primitive roof.
	for z_index in 28:
		var z=-5.8+z_index*.43;var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 30:
			var x1=-7.65+i*15.3/30;var x2=-7.65+(i+1)*15.3/30
			var y1=f+4.05+3.0*pow(maxf(0,1-absf(x1)/7.65),.72)
			var y2=f+4.05+3.0*pow(maxf(0,1-absf(x2)/7.65),.72)
			var pts=[Vector3(x1,y1,z),Vector3(x1,y1,z+.45),Vector3(x2,y2,z),Vector3(x2,y2,z+.45)]
			for j in [0,1,2,2,1,3]:st.set_uv(Vector2(pts[j].x*.25,pts[j].z*.25));st.add_vertex(pts[j])
		st.generate_normals();st.generate_tangents();var rm=roof_mat.duplicate();rm.cull_mode=BaseMaterial3D.CULL_DISABLED;rm.albedo_color*=rng.randf_range(.86,1.12)
		_mesh(st.commit(),Vector3.ZERO,rm,"CurvedTimberRoof")
	_box(Vector3(0,f-.07,5.3),Vector3(5,.3,2.9),wood,"CoveredThreshold",true)
	for i in 3:
		_box(Vector3(0,f-.2-float(i)*.12,6.65+float(i)*.42),Vector3(4.8,.18,.45),stone,"ThresholdStep")
	var ramp_body=StaticBody3D.new();ramp_body.name="SmoothThresholdCollision"
	var ramp_col=CollisionShape3D.new();var ramp=ConvexPolygonShape3D.new();var pts=PackedVector3Array()
	for x in [-2.4,2.4]:
		for z in [6.7,8.4]:
			pts.append(Vector3(x,-.6,z));pts.append(Vector3(x,f+.09 if z<7 else height_at(x,z),z))
	ramp.points=pts;ramp_col.shape=ramp;ramp_body.add_child(ramp_col);world.add_child(ramp_body)
	# Useful interior and family staging, with table/keepsake/work areas.
	_model("res://assets/homestead/catalogue/dining_table/dining_table_2k.gltf",Vector3(-2.8,f+.12,-1),Vector3(1,1,1),0,"FamilyTable")
	_box(Vector3(3.7,f+.95,-2.5),Vector3(2.7,.16,1.1),wood,"FamilyWorkbench",true)
	for x in [2.6,4.7]:_box(Vector3(x,f+.45,-2.5),Vector3(.14,.9,.14),bronze,"WorkbenchLeg")
	_box(Vector3(-4.5,f+1.5,-3.8),Vector3(2.2,.13,.6),wood,"KeepsakeShelf")
	for x in [-4.8,-4.2]:_box(Vector3(x,f+1.76,-3.75),Vector3(.28,.4,.3),bronze,"FamilyKeepsake")
	var warmth=OmniLight3D.new();warmth.name="KitchenWarmth";warmth.position=Vector3(-1,f+2.8,1);warmth.light_color=Color(1,.62,.28);warmth.light_energy=2.1;warmth.omni_range=10;_light(warmth,&"lamps",true);world.add_child(warmth)
	# Restrained diffuse-only local fill approximates warm floor bounce; no GI claim.
	interior_fill=OmniLight3D.new();interior_fill.name="HouseholdDiffuseBounceStudy";interior_fill.position=Vector3(-1,f+.55,.4)
	interior_fill.light_color=Color(.78,.65,.46);interior_fill.light_energy=.10;interior_fill.light_specular=0;interior_fill.omni_range=8;_light(interior_fill,&"lamps",false);world.add_child(interior_fill)
	for side in [-1.0,1.0]:
		for i in 4:
			var x=side*(6.9+i*.45);var z=5.3+i*.28
			_box(Vector3(x,height_at(x,z)+.8,z),Vector3(.13,1.6,.13),bark,"GardenFencePost",true)
		_tube([Vector3(side*6.9,height_at(side*6.9,5.3)+1,5.3),Vector3(side*8.3,height_at(side*8.3,6.2)+1,6.2)],[.055,.055],wood,"GardenRail",8)

func _model(path: String,pos: Vector3,scale3: Vector3,yaw: float,name: String) -> Node3D:
	if not ResourceLoader.exists(path):return null
	if not loaded.has(path):loaded[path]=load(path)
	var node=loaded[path].instantiate()
	var wrapper=Node3D.new();wrapper.name=name;world.add_child(wrapper);wrapper.add_child(node)
	var bounds=AABB();var found=false
	for mi in node.find_children("*","MeshInstance3D",true,false):
		var box=(wrapper.global_transform.affine_inverse()*mi.global_transform)*mi.get_aabb()
		bounds=bounds.merge(box) if found else box;found=true
	var target=0.0
	if "island_tree" in path or "thaelun_" in path:target=18.0
	elif "fern_02" in path:target=.85
	elif "coast_land_rocks" in path:target=1.0
	elif "dining_table" in path:target=.88
	if found and target>0:
		if "thaelun_native" in path:node.position.y-=bounds.position.y
		elif "thaelun_" in path:node.position-=canopy_pivot
		else:node.position-=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
		var factor=target/maxf(bounds.size.y,.001);scale3*=factor
		if "coast_land_rocks" in path:node.position.y-=bounds.size.y*.38
	wrapper.position=pos;wrapper.scale=scale3;wrapper.rotation.y=yaw
	for mi in node.find_children("*","MeshInstance3D",true,false):
		mi.visibility_range_end=285;mi.visibility_range_end_margin=20
	return wrapper

func _lathe(profile: Array,pos: Vector3,mat: Material,name: String) -> MeshInstance3D:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var sides=32
	for i in profile.size():
		for j in sides+1:
			var angle=TAU*float(j)/sides;var p=profile[i]
			st.set_uv(Vector2(float(j)/sides,p.y));st.add_vertex(Vector3(cos(angle)*p.x,p.y,sin(angle)*p.x))
	for i in profile.size()-1:
		for j in sides:
			var a=i*(sides+1)+j;var b=a+sides+1
			for q in [a,a+1,b,a+1,b+1,b]:st.add_index(q)
	st.generate_normals();st.generate_tangents();return _mesh(st.commit(),pos,mat,name)


func _seat_on_table(object: MeshInstance3D) -> void:
	var table=world.get_node("FamilyTable")
	var highest=-INF
	for mi in table.find_children("*","MeshInstance3D",true,false):
		var key=mi.mesh.get_instance_id()
		if not table_triangles.has(key):table_triangles[key]=mi.mesh.generate_triangle_mesh()
		# A3: in the world-local frame (the pilot's root sat at the origin, so it used global transforms here)
		var xf=world.global_transform.affine_inverse()*mi.global_transform
		var inv=xf.affine_inverse()
		var hit=table_triangles[key].intersect_segment(inv*Vector3(object.position.x,floor_y+4,object.position.z),inv*Vector3(object.position.x,floor_y-.1,object.position.z))
		if not hit.is_empty():highest=maxf(highest,(xf*hit.position).y)
	if not is_finite(highest):push_error("No table contact surface for "+object.name);return
	var old_base=object.position.y+object.mesh.get_aabb().position.y
	object.position.y=highest-object.mesh.get_aabb().position.y+.002
	table_contact_records.append({"object":object.name,"xz":[object.position.x,object.position.z],"old_gap_m":old_base-highest,"surface_y":highest,"new_base_y":object.position.y+object.mesh.get_aabb().position.y,"seating_gap_m":.002})


func _household_detail() -> void:
	var f=floor_y
	# Slightly varied face boards and deep, useful window trim.
	for side in [-1.0,1.0]:
		for i in 16:
			var x=side*4.0-1.9+float(i)*.25
			var m=wood.duplicate();m.albedo_color*=rng.randf_range(.82,1.10)
			_box(Vector3(x,f+.63,4.64),Vector3(.235,1.22,.055),m,"HandFittedFaceBoard")
		var cx=side*4.0
		for z in [4.68,4.76]:
			_box(Vector3(cx,f+1.31,z),Vector3(2.75,.14,.15),bark,"CarvedWindowSill")
			_box(Vector3(cx,f+3.12,z),Vector3(2.75,.14,.15),bark,"CarvedWindowLintel")
		for dx in [-1.3,1.3]:
			_box(Vector3(cx+dx,f+2.2,4.73),Vector3(.12,1.75,.16),bronze,"WindowFrameDepth")
		# Open shutters sit outside the passage and retain a practical hand-built scale.
		for dx in [-1.8,1.8]:
			for j in 7:_box(Vector3(cx+dx,f+1.48+j*.22,4.7),Vector3(.75,.17,.08),wood,"SlattedShutter")
		var clay=_material("Vey-clay fired vessel",Color(.16,.27,.25) if side>0 else Color(.36,.22,.16),.83)
		var x=side*4.2;var z=6.6;var y=height_at(x,z)
		_lathe([Vector2(.18,0),Vector2(.30,.07),Vector2(.40,.32),Vector2(.36,.61),Vector2(.32,.69),Vector2(.27,.69),Vector2(.30,.58)],Vector3(x,y,z),clay,"HouseholdHerbVessel")
		_native_rosette(Vector3(x,y+.55,z),.3,int(side)+2)
		var lantern=_material("Warm seed-glass",Color(.35,.21,.08),.34);lantern.emission_enabled=true;lantern.emission=Color(.9,.45,.12);lantern.emission_energy_multiplier=.7
		_lathe([Vector2(.02,0),Vector2(.16,.10),Vector2(.21,.35),Vector2(.13,.56),Vector2(.03,.64)],Vector3(side*1.7,f+2.4,4.96),lantern,"NativeSeedLantern")
		var lamp=OmniLight3D.new();lamp.name="PorchSeedLight";lamp.position=Vector3(side*1.7,f+2.75,5.18);lamp.light_color=Color(1,.60,.27);lamp.light_energy=.7;lamp.omni_range=4.5;_light(lamp,&"night_lights",false);world.add_child(lamp)
		for j in 5:
			var a=TAU*j/5;var xx=side*1.7+cos(a)*.19;var zz=4.96+sin(a)*.19
			_tube([Vector3(xx,f+2.47,zz),Vector3(xx,f+2.92,zz)],[.012,.012],bronze,"LanternRib",6)
	# A fixed-open door makes the opening legible; future interaction is separate.
	var hinge=Node3D.new();hinge.name="OpenFamilyDoor";hinge.position=Vector3(-1.25,0,4.8);hinge.rotation.y=-PI*.48;world.add_child(hinge)
	for i in 9:
		var door=_box(Vector3(.14+float(i)*.25,f+1.45,0),Vector3(.235,2.8,.14),wood,"DoorBoard")
		world.remove_child(door);hinge.add_child(door)
	var handle=MeshInstance3D.new();var sphere=SphereMesh.new();sphere.radius=.075;sphere.height=.15
	handle.mesh=sphere;handle.material_override=bronze;handle.position=Vector3(1.95,f+1.4,.13);hinge.add_child(handle)
	# Domestic objects give the kitchen/work area its first personal details.
	var ceramic=_material("Aunali household glaze",Color(.13,.22,.24),.38)
	for i in 3:
		var vessel=_lathe([Vector2(.10,0),Vector2(.16,.08),Vector2(.15,.23),Vector2(.12,.29),Vector2(.09,.29),Vector2(.10,.23)],Vector3(-3.1+i*.37,f+1.02,-1.2),ceramic,"FamilyDrinkingVessel_"+str(i))
		_seat_on_table(vessel)
	var bowl=_lathe([Vector2(.04,0),Vector2(.17,.06),Vector2(.23,.14),Vector2(.24,.22),Vector2(.21,.22),Vector2(.18,.15)],Vector3(-2.5,f+1.02,-.8),wood,"SharedTableBowl")
	_seat_on_table(bowl)
	var cloth=_material("Packed woven travel cloth",Color(.23,.28,.18),.97)
	var pack=SphereMesh.new();pack.radius=.36;pack.height=.70;pack.radial_segments=24;pack.rings=12
	var bag=_mesh(pack,Vector3(3.3,f+1.36,-2.5),cloth,"HalfPackedTravelBag");bag.scale=Vector3(.85,1,.55)
	for dx in [-.13,.13]:_tube([Vector3(3.3+dx,f+1.1,-2.7),Vector3(3.3+dx,f+1.68,-2.7)],[.025,.025],wood,"PackBinding",6)
	for side in [-1.0,1.0]:
		var points=[];var radii=[]
		for j in 15:
			var t=float(j)/14;points.append(Vector3(side*(1.6+5.7*t),f+6.25-1.8*t+sin(t*PI)*.25,5.74));radii.append(.055)
		_tube(points,radii,bronze,"EaveCraftTrim",8)

func _interior_finish() -> void:
	var f=floor_y
	# Rear elevation and side framing remain practical, maintained household construction.
	for x in [-1.4,1.4]:_box(Vector3(x,f+2.15,-4.68),Vector3(.15,1.9,.20),bark,"RearWindowFrame")
	for y in [1.25,3.06]:_box(Vector3(0,f+y,-4.68),Vector3(2.95,.15,.23),bark,"RearWindowTrim")
	for x in [-.43,.43]:_box(Vector3(x,f+2.15,-4.7),Vector3(.06,1.7,.08),bronze,"RearWindowMullion")
	_box(Vector3(0,f+2.13,-4.71),Vector3(2.7,.06,.08),bronze,"RearWindowTransom")
	for x in [-5.5,-3.6,3.6,5.5]:_box(Vector3(x,f+1.9,-4.66),Vector3(.15,3.8,.15),bark,"RearWallUpright")
	_box(Vector3(0,f+3.8,-4.65),Vector3(12,.18,.18),bark,"RearWallPlate")
	_box(Vector3(0,f+5.15,-4.65),Vector3(.16,2.65,.18),bark,"RearGableUpright")
	for side in [-1.0,1.0]:
		_tube([Vector3(side*5.8,f+3.75,-4.65),Vector3(side*3,f+4.4,-4.65),Vector3(0,f+6.45,-4.65)],[.13,.12,.1],bark,"RearGableBrace",10)
		_tube([Vector3(side*6.18,f+.65,3.4),Vector3(side*6.18,f+2.2,.5),Vector3(side*6.18,f+3.75,-3.4)],[.11,.12,.11],bark,"SideWallBrace",10)
	# Infill the real gap between the side wall tops and curved roof undersides.
	for side in [-1.0,1.0]:
		_box(Vector3(side*6.0,f+4.48,0),Vector3(.24,1.40,9.0),wood,"UpperSideWallInfill")
		_box(Vector3(side*5.85,f+3.84,0),Vector3(.18,.22,8.9),bark,"InteriorWallPlate")
	for z in [-3.0,0.0,3.0]:
		var pts=[];var radii=[]
		for i in 25:
			var x=-5.95+float(i)*11.9/24
			pts.append(Vector3(x,f+3.87+3*pow(maxf(0,1-absf(x)/7.65),.72),z));radii.append(.11)
		_tube(pts,radii,bark,"ExposedInteriorRafter",10)
	# Seats and storage leave the central doorway-to-room route clear.
	for z in [-2.15,.15]:
		_box(Vector3(-2.8,f+.55,z),Vector3(2.3,.12,.42),wood,"FamilyBenchSeat")
		for x in [-3.65,-1.95]:_box(Vector3(x,f+.27,z),Vector3(.14,.54,.32),bark,"BenchLeg")
	var woven=_material("Household woven fibre",Color(.28,.23,.15),.98)
	_lathe([Vector2(.34,0),Vector2(.42,.08),Vector2(.46,.65),Vector2(.43,.73),Vector2(.38,.73),Vector2(.39,.63)],Vector3(4.9,f+.1,-3.6),woven,"FamilyStorageHamper")
	for j in 10:
		var a=TAU*j/10;var x=4.9+cos(a)*.44;var z=-3.6+sin(a)*.44
		_tube([Vector3(x,f+.18,z),Vector3(x,f+.79,z)],[.018,.018],wood,"HamperWeaveRib",6)
	var roll=CapsuleMesh.new();roll.radius=.22;roll.height=1.25
	var bedroll=_mesh(roll,Vector3(4.4,f+.35,2.8),woven,"RolledTravelBedding");bedroll.rotation.z=PI*.5


func _cladding_board(st: SurfaceTool,origin: Vector3,horizontal: Vector3,outward: Vector3,left: float,right: float,y: float,h: float,random: RandomNumberGenerator,vertical=Vector3.UP,depth=.032) -> void:
	var bevel=minf(.024,h*.17)
	var profile=[Vector2(-h*.5,0),Vector2(-h*.5+bevel,depth),Vector2(h*.5-bevel,depth),Vector2(h*.5,0)]
	var offset=Vector2(random.randf_range(0,17),random.randf_range(0,17))
	var tint=random.randf_range(.82,1.14)
	for i in 3:
		var bottom=profile[i];var top=profile[i+1]
		var points=[origin+horizontal*left+vertical*(y+bottom.x)+outward*bottom.y,origin+horizontal*right+vertical*(y+bottom.x)+outward*bottom.y,origin+horizontal*left+vertical*(y+top.x)+outward*top.y,origin+horizontal*right+vertical*(y+top.x)+outward*top.y]
		var uv=[Vector2(0,bottom.x*.7),Vector2((right-left)*.4,bottom.x*.7),Vector2(0,top.x*.7),Vector2((right-left)*.4,top.x*.7)]
		for index in [0,1,2,2,1,3]:
			st.set_color(Color(tint,tint*random.randf_range(.985,1.0),tint*.97,1));st.set_uv(uv[index]+offset);st.add_vertex(points[index])
	cladding_boards+=1

func _cladding_span(st: SurfaceTool,origin: Vector3,horizontal: Vector3,outward: Vector3,left: float,right: float,y: float,h: float,random: RandomNumberGenerator,vertical=Vector3.UP,depth=.032) -> void:
	var x=left
	while x<right-.04:
		var end=minf(right,x+random.randf_range(1.8,3.65))
		_cladding_board(st,origin,horizontal,outward,x+.006,end-.006,y,h,random,vertical,depth)
		x=end

func _house_cladding() -> void:
	# A single original surface adds dimensional boards over existing wall/collision
	# panels. All openings remain explicit; random joints are construction detail.
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random=RandomNumberGenerator.new();random.seed=130124
	var spacing=.245;var height=.233
	for face in 4:
		var sign_value=1.0 if face%2==0 else -1.0
		var inward=-1.0 if face>=2 else 1.0
		var origin=Vector3(0,floor_y,sign_value*(4.365 if face>=2 else 4.635))
		var horizontal=Vector3.RIGHT*sign_value*inward;var outward=Vector3.BACK*sign_value*inward
		for row in 28:
			var y=.14+float(row)*spacing;var top=y+height*.5;var spans=[]
			if y<3.08:
				if face%2==0:
					if top<1.3:spans=[Vector2(-6,-1.5),Vector2(1.5,6)]
					elif y-height*.5>2.99:spans=[Vector2(-6,-1.5),Vector2(1.5,6)]
					else:spans=[Vector2(-6,-5.22),Vector2(-2.78,-1.5),Vector2(1.5,2.78),Vector2(5.22,6)]
				else:
					if top<1.3:spans=[Vector2(-6,6)]
					else:spans=[Vector2(-6,-1.43),Vector2(1.43,6)]
			elif top<3.8:spans=[Vector2(-6,6)]
			else:
				var half_width=6.0 if top<4.05 else minf(6,7.65*(1-pow(clampf((top-4.05)/3,0,1),1/.72)))
				if half_width>.12:spans=[Vector2(-half_width,half_width)]
			for span in spans:_cladding_span(st,origin,horizontal,outward,span.x,span.y,y,height,random)
	for inside in 2:
		for side in [-1.0,1.0]:
			var inward=-1.0 if inside else 1.0
			var origin=Vector3(side*(5.865 if inside else 6.135),floor_y,0)
			for row in 20:_cladding_span(st,origin,Vector3(0,0,-side*inward),Vector3(side*inward,0,0),-4.32 if inside else -4.48,4.32 if inside else 4.48,.14+float(row)*spacing,height,random)
	for row in 24:
		_cladding_span(st,Vector3(0,floor_y+.074,0),Vector3.RIGHT,Vector3.UP,-5.84,5.84,-4.14+float(row)*.36,.348,random,Vector3.FORWARD,.012)
	st.generate_normals();st.generate_tangents()
	var mat=ShaderMaterial.new();mat.shader=load("res://shaders/homestead/house_cladding.gdshader")
	mat.set_shader_parameter("wood_colour",load("res://assets/homestead/materials/dark_wood/dark_wood_diff_2k.jpg"))
	mat.set_shader_parameter("wood_normal",load("res://assets/homestead/materials/dark_wood/dark_wood_nor_gl_2k.jpg"))
	mat.set_shader_parameter("wood_arm",load("res://assets/homestead/materials/dark_wood/dark_wood_arm_2k.jpg"))
	_mesh(st.commit(),Vector3.ZERO,mat,"CraftedHomesteadCladding")


func _native_layers() -> void:
	var local_rng=RandomNumberGenerator.new();local_rng.seed=781236
	# Original pleated, upright fans add a second native silhouette.
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var t=float(i)/24
		for j in 33:
			var u=float(j)/32;var angle=(u-.5)*2.1
			var radius=t*(1.0+.07*cos(u*TAU*7))
			st.set_uv(Vector2(u,t));st.add_vertex(Vector3(sin(angle)*radius,cos(angle)*radius,.19*sin(t*PI)+.035*sin(u*TAU*9)*t))
	for i in 24:
		for j in 32:
			var a=i*33+j
			for q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)
	st.generate_normals();st.generate_tangents();fan_mesh=st.commit()
	var fanmat=ShaderMaterial.new();fanmat.shader=load("res://shaders/homestead/native_leaf.gdshader")
	fanmat.set_shader_parameter("leaf_colour",Color(.06,.21,.19));fanmat.set_shader_parameter("edge_colour",Color(.15,.33,.28))
	for p in [Vector2(-12,17),Vector2(14,25),Vector2(30,14),Vector2(33,37),Vector2(47,29),Vector2(57,51),Vector2(-22,-7),Vector2(20,-17),Vector2(-26,46)]:
		var y=height_at(p.x,p.y);var h=local_rng.randf_range(1.7,2.8)
		_tube([Vector3(p.x,y,p.y),Vector3(p.x+.14,y+h*.65,p.y),Vector3(p.x+.25,y+h,p.y)],[.11,.08,.025],bark,"VeylithFanStalk",9)
		for j in 3:
			var blade=_mesh(fan_mesh,Vector3(p.x+.15,y+h*.72+float(j)*.13,p.y),fanmat,"VeylithPleatedFan")
			blade.scale=Vector3.ONE*local_rng.randf_range(1.2,1.7);blade.rotation=Vector3(-.25+float(j)*.19,local_rng.randf_range(-.45,.45)+float(j)*.8,-.55+float(j)*.48)
	# Instanced low leaves fill irregular islands of ground instead of a planted grid.
	var low=SurfaceTool.new();low.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var t=float(i)/4;var w=sin(t*PI)*.4
		for j in 3:
			var u=float(j)/2
			low.set_uv(Vector2(u,t));low.add_vertex(Vector3((u*2-1)*w,sin(t*PI)*.32-.1*t,t))
	for i in 4:
		for j in 2:
			var a=i*3+j
			for q in [a,a+1,a+3,a+1,a+4,a+3]:low.add_index(q)
	low.generate_normals();low.generate_tangents();var low_leaf=low.commit()
	for group in 2:
		var transforms: Array[Transform3D]=[]
		for i in 1800:
			var p=Vector2(local_rng.randf_range(-42,77),local_rng.randf_range(-27,75))
			if p.length()<11 or _path_distance(p)<2.55:continue
			var patch=sin(p.x*.19+sin(p.y*.13)*2)+cos(p.y*.24-p.x*.07)
			if patch<-.15:continue
			var center=Vector3(p.x,height_at(p.x,p.y)+.03,p.y)
			for j in 4:
				var s=local_rng.randf_range(.16,.36)
				var basis=Basis.from_euler(Vector3(local_rng.randf_range(-.15,.15),local_rng.randf()*TAU,0)).scaled(Vector3(s,s*.8,s*1.5))
				transforms.append(Transform3D(basis,center+Vector3(0,.07,0)))
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=low_leaf;mm.instance_count=transforms.size()
		for i in transforms.size():mm.set_instance_transform(i,transforms[i])
		var mat=ShaderMaterial.new();mat.shader=load("res://shaders/homestead/native_leaf.gdshader")
		mat.set_shader_parameter("leaf_colour",Color(.065,.16,.105) if group==0 else Color(.09,.14,.15))
		mat.set_shader_parameter("edge_colour",Color(.14,.27,.15) if group==0 else Color(.17,.23,.20))
		var leaves=MultiMeshInstance3D.new();leaves.name="IrregularNativeGroundcover";leaves.multimesh=mm;leaves.material_override=mat;leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;world.add_child(leaves)


func _trail_ecology() -> void:
	# Original low folded blades: scattered by irregular ecology fields, batched
	# spatially for culling. Batch cells do not determine plant locations.
	var random=RandomNumberGenerator.new();random.seed=120781
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var t=float(i)/8
		for j in 5:
			var u=float(j)/4;var side=u*2-1
			var width=pow(maxf(.0001,sin(t*PI)),.75)*.32
			st.set_uv(Vector2(u,t))
			st.add_vertex(Vector3(side*width,.32*sin(t*PI)+t*.18+.055*absf(side)*sin(t*PI),t))
	for i in 8:
		for j in 4:
			var a=i*5+j
			for index in [a,a+1,a+5,a+1,a+6,a+5]:st.add_index(index)
	st.generate_normals();st.generate_tangents();var blade=st.commit()
	var groups={};var accepted=0;var rejected_clearance=0;var closest=1000.0
	for i in 2600:
		var p=Vector2(random.randf_range(-8,68),random.randf_range(9,60))
		var distance=_path_distance(p)
		var boundary=2.15+.35*sin(p.x*.37+p.y*.13)
		if p.length()<12 or distance<boundary or distance>8.5:rejected_clearance+=1;continue
		var field=sin(p.x*.43+sin(p.y*.19)*2.1)+cos(p.y*.31-p.x*.14)
		if field<-.45 or random.randf()>lerpf(.95,.25,clampf((distance-3)/5.5,0,1)):continue
		var excluded=false
		for site in cfg.get("future_scene_exclusions",[]):
			if p.distance_to(Vector2(site.local_xz[0],site.local_xz[1]))<site.radius:excluded=true
		if excluded:continue
		var center=Vector3(p.x,height_at(p.x,p.y)+.015,p.y)
		var normal=Vector3(height_at(p.x-.3,p.y)-height_at(p.x+.3,p.y),.6,height_at(p.x,p.y-.3)-height_at(p.x,p.y+.3)).normalized()
		var slope=Basis(Quaternion(Vector3.UP,normal))
		var dry=i%5==0
		var key=str(floori(p.x/12))+":"+str(floori(p.y/12))+":"+str(int(dry))
		if not groups.has(key):groups[key]=[]
		var count=1 if dry else random.randi_range(3,5)
		for j in count:
			var scale_value=random.randf_range(.4,.85) if not dry else random.randf_range(.3,.65)
			var basis=slope*Basis.from_euler(Vector3(0,random.randf()*TAU,0))
			basis=basis.scaled(Vector3(scale_value,scale_value*(.08 if dry else 1),scale_value*random.randf_range(.85,1.3)))
			var colour=Color(.19,.15,.075) if dry else Color(.08,.24,.145).lerp(Color(.21,.35,.20),random.randf())
			if not dry and i%11==0:colour=Color(.16,.115,.22)
			groups[key].append([Transform3D(basis,center),colour,Color(random.randf(),0,0,1)])
		accepted+=1;closest=minf(closest,distance)
	var blades=0
	for key in groups:
		var entries=groups[key];var dry=key.ends_with(":1")
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=blade;mm.instance_count=entries.size()
		for i in entries.size():
			mm.set_instance_transform(i,entries[i][0]);mm.set_instance_color(i,entries[i][1].srgb_to_linear());mm.set_instance_custom_data(i,entries[i][2])
		var mat=ShaderMaterial.new();mat.shader=load("res://shaders/homestead/trail_flora.gdshader");mat.set_shader_parameter("dry_leaf",1.0 if dry else 0.0);mat.set_shader_parameter("wind_strength",0.0 if dry else .035)
		var batch=MultiMeshInstance3D.new();batch.name="TrailEcology_"+key.replace(":","_");batch.multimesh=mm;batch.material_override=mat;batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;batch.visibility_range_end=80;world.add_child(batch)
		blades+=entries.size()
	trail_flora_stats={"clusters":accepted,"blades":blades,"batches":groups.size(),"triangles_per_blade":64,"nearest_center_to_path_m":closest,"rejected_clearance_or_range":rejected_clearance,"scope":"Decorative original foliage/litter; no resources or harvesting; center exclusions retain route and future sites."}


func _native_tree_study() -> void:
	var path="res://assets/homestead/adapted/thaelun_native_specimen.glb"
	if not ResourceLoader.exists(path):return
	var y=height_at(72,53)
	var tree=_model(path,Vector3(72,y-.08,53),Vector3(1.4,1.4,1.4),.35,"OriginalNativeTreeStudy")
	for mi in tree.find_children("*","MeshInstance3D",true,false):
		var mat=ShaderMaterial.new()
		if "Bark" in mi.name:
			mat.shader=load("res://shaders/homestead/native_bark.gdshader")
			mat.set_shader_parameter("bark_detail",load("res://assets/homestead/materials/bark_brown_02/bark_brown_02_diff_2k.jpg"))
			mat.set_shader_parameter("bark_surface",load("res://assets/homestead/materials/bark_brown_02/bark_brown_02_arm_2k.jpg"))
		else:
			mat.shader=load("res://shaders/homestead/native_leaf.gdshader");mat.set_shader_parameter("leaf_colour",Color(.095,.37,.235));mat.set_shader_parameter("edge_colour",Color(.25,.49,.31))
			mat.set_shader_parameter("leaf_roughness",.64);mat.set_shader_parameter("backlight_strength",.52)
			mat.set_shader_parameter("vertex_tint_strength",1.0)
		mi.material_override=mat
	var body=StaticBody3D.new();body.name="NativeSpecimenTrunkCollision";body.position=Vector3(72,y+4,53)
	var col=CollisionShape3D.new();var shape=CylinderShape3D.new();shape.height=8;shape.radius=1.45;col.shape=shape;body.add_child(col);world.add_child(body)

func _violet_flora() -> void:
	# Decorative cup-flower study, not a gathering node or a canonical resource assignment.
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 25:
		var t=float(i)/24;var radius=.065+.51*pow(t,1.65)
		for j in 33:
			var u=float(j)/32;var a=TAU*u;var r=radius*(1+.035*sin(a*9)*t)
			var y=t*1.15+sin(a*4)*.12*pow(t,5)
			st.set_uv(Vector2(u,t));st.add_vertex(Vector3(cos(a)*r+.27*t*t,y,sin(a)*r))
	for i in 24:
		for j in 32:
			var a=i*33+j
			for q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)
	st.generate_normals();st.generate_tangents();var cup_mesh=st.commit()
	var local_rng=RandomNumberGenerator.new();local_rng.seed=9183
	var leaf_mat=ShaderMaterial.new();leaf_mat.shader=load("res://shaders/homestead/native_leaf.gdshader")
	leaf_mat.set_shader_parameter("leaf_colour",Color(.10,.08,.16));leaf_mat.set_shader_parameter("edge_colour",Color(.22,.18,.27))
	var stem_mat=_material("Violet study fleshy stalk",Color(.16,.13,.23),.61)
	for entry in [Vector3(-10,0,5),Vector3(-9,0,2.5),Vector3(11,0,19),Vector3(16,0,29),Vector3(28,0,34),Vector3(31,0,41),Vector3(46,0,32),Vector3(57,0,58),Vector3(-18,0,27)]:
		var ground=height_at(entry.x,entry.z);var small=entry.x<0 and entry.z<10
		for j in 3:
			var a=float(j)*TAU/3+local_rng.randf_range(-.4,.4);var reach=.2+float(j)*.25
			var base=Vector3(entry.x+cos(a)*reach,ground,entry.z+sin(a)*reach)
			base.y=height_at(base.x,base.z)
			var h=local_rng.randf_range(.65,1.55)*(.6 if small else 1.0)
			var tip=base+Vector3(cos(a)*.28,h,sin(a)*.28)
			_tube([base,base+Vector3(0,h*.5,0),tip],[.075,.052,.035],stem_mat,"VioletCupStudyStalk",9)
			var mat=ShaderMaterial.new();mat.shader=load("res://shaders/homestead/violet_cup.gdshader");mat.set_shader_parameter("phase",local_rng.randf()*TAU)
			var cup=_mesh(cup_mesh,tip,mat,"VioletCupStudy")
			cup.scale=Vector3.ONE*local_rng.randf_range(.7,1.2)*(.65 if small else 1.0);cup.rotation=Vector3(.17,local_rng.randf()*TAU,.12)
			for k in 3:
				var leaf=_mesh(leaf_mesh,base+Vector3(0,h*.3,0),leaf_mat,"VioletStudyBasalLeaf")
				leaf.scale=Vector3(.5,.5,1.1)*(.65 if small else 1.0);leaf.rotation=Vector3(-.3,float(k)*TAU/3+a,0)

func _background_forest() -> void:
	var path="res://assets/homestead/adapted/thaelun_background.glb"
	if not ResourceLoader.exists(path):return
	var placed=[];var attempts=0
	while placed.size()<190 and attempts<2400:
		attempts+=1;var p=Vector2(rng.randf_range(-122,160),rng.randf_range(-122,160))
		if p.x>-30 and p.x<70 and p.y>-22 and p.y<65:continue
		var blocked=false
		for other in placed:
			if p.distance_to(other)<8.5:blocked=true;break
		for site in cfg.get("future_scene_exclusions",[]):
			if p.distance_to(Vector2(site.local_xz[0],site.local_xz[1]))<site.radius:blocked=true
		# A3: the 8 km world has a spring pond in this band (pilot-local about (-102, 86)); keep canopy trees out of water.
		for water in water_exclusions:
			if p.distance_to(water.local_xz)<water.radius:blocked=true
		if blocked:continue
		placed.append(p);var s=rng.randf_range(.8,1.55)
		var chosen="res://assets/homestead/adapted/thaelun_high_crown.glb" if placed.size()%7==0 and p.length()<100 else path
		var node=_model(chosen,Vector3(p.x,height_at(p.x,p.y)-.1,p.y),Vector3(s,s*rng.randf_range(1.05,1.35),s),rng.randf()*TAU,"DistantNativeCanopy")
		_adapt_plant(node,Color(.64,.85,.66))
		if p.length()>120:
			for mi in node.find_children("*","MeshInstance3D",true,false):mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Foreground layers frame the route without covering its walking clearance.
	for i in 90:
		var p=Vector2(rng.randf_range(-47,79),rng.randf_range(-20,77))
		if p.length()<12 or _path_distance(p)<4:continue
		_native_rosette(Vector3(p.x,height_at(p.x,p.y),p.y),rng.randf_range(.3,.75),i)
	for entry in [Vector3(13,0,24),Vector3(28,0,38),Vector3(42,0,16),Vector3(54,0,57)]:
		if _path_distance(Vector2(entry.x,entry.z))>5:
			_native_rosette(Vector3(entry.x,height_at(entry.x,entry.z),entry.z),2.0,int(entry.x))

func _adapt_plant(node: Node3D,tint: Color,wind=.06) -> void:
	if node==null:return
	for mi in node.find_children("*","MeshInstance3D",true,false):
		for i in mi.mesh.get_surface_count():
			var old=mi.get_active_material(i)
			if old is StandardMaterial3D:
				# Shared per source material + tint + wind (the pilot duplicated one per instance: same look, many draws).
				var cache_key="%d|%s|%s|%s"%[old.get_instance_id(),tint,wind,"native" in node.scene_file_path]
				if "leaves" in old.resource_name.to_lower():foliage_cutout_surfaces+=1
				if _adapted_mats.has(cache_key):
					mi.set_surface_override_material(i,_adapted_mats[cache_key]);continue
				var mat=old.duplicate();mat.albedo_color*=tint;mat.roughness=.72;mat.metallic=0
				mat.cull_mode=BaseMaterial3D.CULL_DISABLED
				# Scanned leaf cards were imported as BLEND, which dithered their shadows.
				# Treat their alpha as cutout coverage while retaining the original source.
				if "leaves" in old.resource_name.to_lower():
					mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;mat.alpha_scissor_threshold=.35
				var final_mat: Material=mat
				if old.albedo_texture and "native" in node.scene_file_path:
					var sm=ShaderMaterial.new();sm.shader=load("res://shaders/homestead/foliage.gdshader");sm.set_shader_parameter("leaf_texture",old.albedo_texture);sm.set_shader_parameter("tint",tint);sm.set_shader_parameter("wind_strength",wind);final_mat=sm
				_adapted_mats[cache_key]=final_mat;mi.set_surface_override_material(i,final_mat)

func _tree(x: float,z: float,scale_value: float,index: int) -> void:
	var y=height_at(x,z)
	var path="res://assets/homestead/adapted/thaelun_canopy.glb"   # A3: the pilot's island_tree_02 fallback is not copied
	if index%4==1 and ResourceLoader.exists("res://assets/homestead/adapted/thaelun_high_crown.glb"):path="res://assets/homestead/adapted/thaelun_high_crown.glb"
	var tree=_model(path,Vector3(x,y-.12,z),Vector3(scale_value,scale_value*1.3,scale_value),rng.randf()*TAU,"ThaelunCanopy_"+str(index))
	_adapt_plant(tree,Color(.70,.91,.76))
	# Added original buttress roots change the silhouette and seat the adapted trunk.
	for j in 5:
		var a=TAU*j/5+rng.randf_range(-.2,.2);var length=scale_value*rng.randf_range(1.4,2.1)
		var end=Vector3(x+cos(a)*length,0,z+sin(a)*length);end.y=height_at(end.x,end.z)-.05
		_tube([Vector3(x,y+3.5,z),Vector3(x+cos(a)*length*.35,y+.9,z+sin(a)*length*.35),end],[.7,.5,.03],bark,"NativeButtress",12)
	var body=StaticBody3D.new();body.position=Vector3(x,y+3,z);var c=CollisionShape3D.new();var shape=CylinderShape3D.new();shape.radius=1.8*scale_value;shape.height=6;c.shape=shape;body.add_child(c);world.add_child(body)
	for j in 3:
		var xx=x+rng.randf_range(-4,4);var zz=z+rng.randf_range(-4,4)
		var top=y+15+rng.randf()*5;var length=rng.randf_range(4,8)
		_tube([Vector3(xx,top,zz),Vector3(xx+.3,top-length*.4,zz+.4),Vector3(xx-.2,top-length,zz+.6)],[.05,.035,.008],bark,"HangingVine",7)

func _resource_footing(pos: Vector3,size_value: float) -> float:
	# Flatten existing low foliage softly, instead of cutting circular bare holes.
	if pos.y-height_at(pos.x,pos.z)>.25:return 0.0
	var influence=0.0
	for entry in resource_dressing_nodes:
		var offset=Vector2(pos.x-entry.xz[0],pos.z-entry.xz[1])
		var edge=.95+size_value*.85+.14*sin(atan2(offset.y,offset.x)*3+float(entry.xz[0])*.1)
		influence=maxf(influence,1.0-smoothstep(edge-.45,edge+.2,offset.length()))
	return influence

func _native_rosette(pos: Vector3,s: float,seed_index: int) -> void:
	var footing=_resource_footing(pos,s)
	if footing>.15:resource_rosettes_lowered+=1
	if leaf_mesh==null:
		var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 33:
			var t=float(i)/32;var width=pow(maxf(sin(PI*t),.001),.72)*.42
			for j in 17:
				var u=float(j)/16;var x=(u*2-1)*width
				var y=.46*sin(t*PI)-.18*t*t+.08*pow(absf(u*2-1),1.4)*sin(t*PI)+.025*sin(t*TAU*1.5)*(u*2-1)
				st.set_uv(Vector2(u,t));st.add_vertex(Vector3(x,y,t))
		for i in 32:
			for j in 16:
				var a=i*17+j
				for k in [a,a+1,a+17,a+1,a+18,a+17]:st.add_index(k)
		st.generate_normals();st.generate_tangents();leaf_mesh=st.commit()
	# One shared material per colour variant; the per-rosette sway phase rides in the MultiMesh custom data.
	var variant="green" if seed_index%4 else "violet"
	if not _blade_mats.has(variant):
		var mat=ShaderMaterial.new();mat.shader=load("res://shaders/homestead/native_leaf.gdshader")
		mat.set_shader_parameter("leaf_colour",Color(.045,.18,.15) if seed_index%4 else Color(.13,.07,.19))
		mat.set_shader_parameter("edge_colour",Color(.12,.32,.23) if seed_index%4 else Color(.24,.14,.29))
		mat.set_shader_parameter("instance_phase",true)
		_blade_mats[variant]=mat
	var phase=rng.randf()*TAU
	var center=pos+Vector3(0,s*.65*lerpf(1.0,.1,footing),0)
	var key="%s:%d:%d"%[variant,floori(center.x/BATCH_CELL),floori(center.z/BATCH_CELL)]
	if not _blade_batches.has(key):_blade_batches[key]={"variant":variant,"entries":[]}
	for i in 5:
		var scale3=Vector3(s*.9,s,s*1.9);var rot=Vector3(rng.randf_range(-.65,-.15),float(i)*TAU/5+rng.randf_range(-.2,.2),0)
		# Preserve all original RNG draws and XZ anchors; adjust dressing height only.
		scale3*=Vector3(lerpf(1.0,.6,footing),lerpf(1.0,.15,footing),lerpf(1.0,.6,footing));rot.x*=lerpf(1.0,.12,footing)
		# The same transform a Node3D builds from rotation (YXZ) and scale.
		_blade_batches[key].entries.append([Transform3D(Basis.from_euler(rot)*Basis.from_scale(scale3),center),phase])
	_tube([pos,center],[s*.09*lerpf(1.0,.5,footing),s*.035],bark,"NativeLeafStalk",8)

func _forest() -> void:
	var trunks=[Vector3(-16,0,-14),Vector3(17,0,-12),Vector3(-18,0,12),Vector3(27,0,-3),Vector3(-9,0,29),Vector3(25,0,3),Vector3(9,0,37),Vector3(35,0,9),Vector3(24,0,40),Vector3(48,0,19),Vector3(44,0,55),Vector3(63,0,35),Vector3(65,0,65),Vector3(18,0,65),Vector3(-32,0,39),Vector3(-35,0,-30),Vector3(43,0,-23),Vector3(-15,0,66),Vector3(78,0,5),Vector3(-45,0,65),Vector3(38,0,80),Vector3(78,0,72)]
	for i in trunks.size():_tree(trunks[i].x,trunks[i].z,rng.randf_range(1.2,1.9),i)
	for i in 230:
		var x=rng.randf_range(-52,80);var z=rng.randf_range(-35,77)
		if Vector2(x,z).length()<10 or _path_distance(Vector2(x,z))<2.8:continue
		var scale_value=rng.randf_range(.85,1.9)
		var fern=_model("res://assets/homestead/catalogue/fern_02/fern_02_1k.gltf",Vector3(x,height_at(x,z),z),Vector3(scale_value,scale_value,scale_value),rng.randf()*TAU,"NativeUnderstory")
		_adapt_plant(fern,Color(.58,.83,.65) if i%4 else Color(.64,.61,.87))
	for i in 80:
		var t=rng.randf_range(0,1);var p=Vector2(8,14).lerp(Vector2(59,52),t)+Vector2(rng.randf_range(-15,15),rng.randf_range(-15,15))
		if _path_distance(p)<3 or p.length()<12:continue
		var s=rng.randf_range(.65,1.4)
		_native_rosette(Vector3(p.x,height_at(p.x,p.y),p.y),s,i)

func _dressing() -> void:
	for i in 55:
		var x=rng.randf_range(-43,75);var z=rng.randf_range(-30,75)
		if _path_distance(Vector2(x,z))<3.3 or Vector2(x,z).length()<12:continue
		var s=rng.randf_range(.25,1.3)
		var rock=_model("res://assets/homestead/catalogue/coast_land_rocks_02/coast_land_rocks_02_2k.gltf",Vector3(x,height_at(x,z)-.1,z),Vector3(s,s*.7,s),rng.randf()*TAU,"MossboundStone")
		if rock:
			for mi in rock.find_children("*","MeshInstance3D",true,false):
				for j in mi.mesh.get_surface_count():
					var m=mi.get_active_material(j)
					if m is StandardMaterial3D:
						var rock_key="rock|%d"%m.get_instance_id()
						if not _adapted_mats.has(rock_key):
							var mm=m.duplicate();mm.albedo_color*=Color(.65,.80,.67);_adapted_mats[rock_key]=mm
						mi.set_surface_override_material(j,_adapted_mats[rock_key])
	for i in 14:
		var x=-8.0+rng.randf_range(-1,1);var z=10+i*.55
		_native_rosette(Vector3(x,height_at(x,z),z),rng.randf_range(.25,.45),i)
	# Warm air motes are restrained environmental FX, not bright combat particles.
	var mote=_material("Pollen",Color(.92,.87,.53));mote.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mote.emission_enabled=true;mote.emission=Color(.7,.65,.32)
	var s=SphereMesh.new();s.radius=.012;s.height=.024;s.radial_segments=6;s.rings=3   # one shared mesh
	for i in 65:
		var pos=Vector3(rng.randf_range(-12,60),rng.randf_range(1.8,8),rng.randf_range(8,55));_mesh(s,pos,mote,"CanopyPollen")

