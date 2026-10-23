extends RefCounted
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## build-1-40 A3 (2026-10-20): the woodland pilot's scripts/forest_accents.gd with res:// paths moved to the homestead folders
## (otherwise unchanged; the pilot's untyped style is kept, so its typing warnings are silenced for this file only).
## Reference-led decorative flora and source-attributed mossy rock outcrops.
var host
var resource_reserves=[]
var random=RandomNumberGenerator.new()
var frond_mesh: ArrayMesh
var green_frond_mesh: ArrayMesh
var flower_mesh: ArrayMesh
var blue: ShaderMaterial
var green: ShaderMaterial
var violet: ShaderMaterial
var stem: StandardMaterial3D
var hulls={}
var moss_materials={}
var stats={"boulders":[],"green_midstory_fronds":0,"blue_fronds":0,"flower_spires":0,"rejected_rocks":0}

func _route_distance(p: Vector2) -> float:
	var distance=host._path_distance(p)
	var route=[Vector2(-10,9),Vector2(-10,-8),Vector2(10,-8),Vector2(10,9),Vector2(0,9),Vector2(0,-1.5)]
	for i in route.size()-1:
		var v=route[i+1]-route[i]
		var closest=route[i]+v*clampf((p-route[i]).dot(v)/v.length_squared(),0,1)
		distance=minf(distance,p.distance_to(closest))
	return distance

func _resource_clear(p: Vector2,radius: float) -> bool:
	for resource in resource_reserves:
		var center=Vector2(resource.xz[0],resource.xz[1])
		if p.distance_to(center)<radius+(1.3 if resource.item=="M_MINING_01" else .55):return false
	return true

func _clear(p: Vector2,radius: float) -> bool:
	if not _resource_clear(p,radius):return false
	if p.length()<14+radius or _route_distance(p)<2.2+radius:return false
	for site in host.cfg.get("future_scene_exclusions",[]):
		if p.distance_to(Vector2(site.local_xz[0],site.local_xz[1]))<site.radius+radius:return false
	return true

func _rock(p: Vector2,index: int,height: float,yaw: float) -> float:
	var path="res://assets/homestead/adapted/moss_boulder_%02d.glb"%index
	if not host.loaded.has(path):host.loaded[path]=load(path)
	var rock=host.loaded[path].instantiate()
	var bounds=AABB();var found=false
	for mi in rock.find_children("*","MeshInstance3D",true,false):
		bounds=bounds.merge(mi.get_aabb()) if found else mi.get_aabb();found=true
	var radius=Vector2(bounds.size.x,bounds.size.z).length()*height*.5+.12
	if not _clear(p,radius):rock.free();stats.rejected_rocks+=1;return 0
	var low=host.height_at(p.x,p.y);var high=low
	for angle in [0,PI*.5,PI,PI*1.5]:
		var sample=p+Vector2(cos(angle),sin(angle))*radius*.7
		var y=host.height_at(sample.x,sample.y);low=minf(low,y);high=maxf(high,y)
	rock.name="MossOutcrop_%02d"%stats.boulders.size();host.world.add_child(rock)
	rock.position=Vector3(p.x,low-height*.12,p.y);rock.scale=Vector3.ONE*height;rock.rotation.y=yaw
	for mi in rock.find_children("*","MeshInstance3D",true,false):
		mi.visibility_range_end=160
		for surface in mi.mesh.get_surface_count():
			var old=mi.get_active_material(surface)
			if old is StandardMaterial3D and old.albedo_texture and old.normal_texture and old.roughness_texture:
				var material_key=old.get_instance_id()
				if not moss_materials.has(material_key):
					var material=ShaderMaterial.new();material.shader=load("res://shaders/homestead/moss_boulder.gdshader")
					material.set_shader_parameter("rock_colour",old.albedo_texture);material.set_shader_parameter("rock_normal",old.normal_texture);material.set_shader_parameter("rock_arm",old.roughness_texture)
					moss_materials[material_key]=material
				mi.set_surface_override_material(surface,moss_materials[material_key])
		var key=mi.mesh.get_instance_id()
		if not hulls.has(key):hulls[key]=mi.mesh.create_convex_shape(true,true)
		var body=StaticBody3D.new();body.name="SeparateSimplifiedRockHull";rock.add_child(body)
		body.transform=rock.global_transform.affine_inverse()*mi.global_transform
		var col=CollisionShape3D.new();col.shape=hulls[key];body.add_child(col)
	stats.boulders.append({"asset":path,"xz":[p.x,p.y],"height_scale_m":height,"footprint_radius_m":radius,"route_center_clearance_m":_route_distance(p),"terrain_relief_m":high-low})
	return radius

func _make_frond(arching=false) -> ArrayMesh:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pair in 7:
		var t=.2+float(pair)*.105
		for sign_value in [-1.0,1.0]:
			var growth_t=t+(.025 if sign_value>0 else -.012) if arching else t
			var base=Vector3(.48*growth_t*growth_t,1.7*growth_t-.33*pow(growth_t,3),.16*sin(growth_t*PI)) if arching else Vector3(.12*sin(t*PI),t*1.65,.08*sin(t*PI))
			var length=(.86*pow(sin(t*PI),.72) if arching else .75-.36*t)*(.91 if sign_value<0 else 1.0)
			var begin=pair*2*63+(0 if sign_value<0 else 63)
			for i in 9:
				var q=float(i)/8
				for j in 7:
					var u=float(j)/6;var side=u*2-1
					var width=pow(maxf(.0001,sin(q*PI)),.72)*(.12+.06*(1-t))
					st.set_uv(Vector2(u,q))
					st.add_vertex(base+Vector3(sign_value*length*q,.2*sin(q*PI)-.13*q*q+.035*absf(side)*sin(q*PI),side*width+.16*q*q))
			for i in 8:
				for j in 6:
					var a=begin+i*7+j
					for vertex in [a,a+1,a+7,a+1,a+8,a+7]:st.add_index(vertex)
	st.generate_normals();st.generate_tangents();return st.commit()

func _make_flowers() -> ArrayMesh:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bloom in 15:
		var angle=float(bloom)*2.399963;var y=.48+float(bloom)*.073
		var direction=Vector3(cos(angle),.25,sin(angle)).normalized()
		var right=direction.cross(Vector3.UP).normalized();var up=direction.cross(right).normalized()
		var base=Vector3(.10*sin(y*1.3),y,0)
		var begin=bloom*117
		for i in 9:
			var q=float(i)/8
			for j in 13:
				var a=TAU*float(j)/12
				var radius=(.008+.065*sin(q*PI*.69))*(1+.16*cos(a*5)*pow(q,3))
				st.set_uv(Vector2(float(j)/12,q))
				st.add_vertex(base+direction*q*(.25-.08*float(bloom)/15)+(right*cos(a)+up*sin(a))*radius)
		for i in 8:
			for j in 12:
				var a=begin+i*13+j
				for vertex in [a,a+1,a+13,a+1,a+14,a+13]:st.add_index(vertex)
	st.generate_normals();st.generate_tangents();return st.commit()

func _frond(p: Vector2,size: float,yaw: float,green_variant=false) -> void:
	if not _resource_clear(p,size*.7):return
	if host._path_distance(p)<2.7 or p.length()<12:return
	if green_variant and not _clear(p,size*.8):return
	var base=Vector3(p.x,host.height_at(p.x,p.y),p.y)
	var mesh=host._mesh(green_frond_mesh if green_variant else frond_mesh,base,green if green_variant else blue,"GreenMidstoryFrond" if green_variant else "CyanRibbedCompoundFrond");mesh.scale=Vector3.ONE*size;mesh.rotation.y=yaw;mesh.visibility_range_end=130 if green_variant else 90
	var basis=Basis(Vector3.UP,yaw)
	if green_variant:
		var points=[];var radii=[]
		for i in 9:
			var t=float(i)/8
			points.append(base+basis*Vector3(.48*t*t,1.7*t-.33*pow(t,3),.16*sin(t*PI))*size);radii.append(lerpf(.025,.004,t)*size)
		host._tube(points,radii,stem,"ArchedMidstoryRachis",8)
	else:host._tube([base,base+basis*Vector3(.12,.8,.08)*size,base+Vector3(0,1.8*size,0)],[.025*size,.018*size,.004],stem,"CompoundFrondLivingStem",8)
	if green_variant:stats.green_midstory_fronds+=1
	else:stats.blue_fronds+=1

func _spire(p: Vector2,size: float) -> void:
	if not _resource_clear(p,size*.6):return
	if host._path_distance(p)<2.8 or p.length()<12:return
	var base=Vector3(p.x,host.height_at(p.x,p.y),p.y)
	var mesh=host._mesh(flower_mesh,base,violet,"VioletHoodFlowerSpire");mesh.scale=Vector3.ONE*size;mesh.visibility_range_end=75
	host._tube([base,base+Vector3(.08,.8,0)*size,base+Vector3(.09,1.7,0)*size],[.017*size,.012*size,.003],stem,"FlowerSpireStem",7)
	stats.flower_spires+=1


func _carpet() -> void:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var t=float(i)/8
		for j in 7:
			var u=float(j)/6;var side=u*2-1
			var width=pow(maxf(.0001,sin(t*PI)),.72)*.32
			st.set_uv(Vector2(u,t));st.add_vertex(Vector3(side*width,.32*sin(t*PI)+.12*t+.025*cos(side*PI*3)*sin(t*PI),t))
	for i in 8:
		for j in 6:
			var a=i*7+j
			for vertex in [a,a+1,a+7,a+1,a+8,a+7]:st.add_index(vertex)
	st.generate_normals();st.generate_tangents();var mesh=st.commit()
	var rng=RandomNumberGenerator.new();rng.seed=1806318
	var batches={};var clusters=0;var leaves=0
	for i in 13000:
		var p=Vector2(rng.randf_range(-7,71),rng.randf_range(9,65))
		var distance=host._path_distance(p)
		if p.length()<14 or distance<1.8+.2*sin(p.x*.3+p.y*.2) or distance>13:continue
		var field=sin(p.x*.37+sin(p.y*.17)*1.8)+cos(p.y*.41-p.x*.14)
		if field<-.5 or rng.randf()<.16:continue
		var excluded=not _resource_clear(p,.45)
		for site in host.cfg.get("future_scene_exclusions",[]):
			if p.distance_to(Vector2(site.local_xz[0],site.local_xz[1]))<site.radius+1:excluded=true
		for rock in stats.boulders:
			if p.distance_to(Vector2(rock.xz[0],rock.xz[1]))<rock.footprint_radius_m*.45:excluded=true;break
		if excluded:continue
		var key=Vector2i(floori(p.x/12),floori(p.y/12))
		if not batches.has(key):batches[key]=[]
		var center=Vector3(p.x,host.height_at(p.x,p.y)+.02,p.y)
		var normal=Vector3(host.height_at(p.x-.3,p.y)-host.height_at(p.x+.3,p.y),.6,host.height_at(p.x,p.y-.3)-host.height_at(p.x,p.y+.3)).normalized()
		var slope=Basis(Quaternion(Vector3.UP,normal));var angle=rng.randf()*TAU
		var count=rng.randi_range(4,6)
		for j in count:
			var size=rng.randf_range(.42,.8)
			var basis=(slope*Basis(Vector3.UP,angle+TAU*float(j)/count+rng.randf_range(-.2,.2))).scaled(Vector3(size,size*.85,size*1.25))
			var colour=Color(.08,.22,.12).lerp(Color(.24,.40,.16),rng.randf())
			if i%23==0:colour=Color(.23,.14,.31)
			batches[key].append([Transform3D(basis,center),colour.srgb_to_linear(),Color(rng.randf(),0,0,1)])
			leaves+=1
		clusters+=1
	var material=ShaderMaterial.new();material.shader=load("res://shaders/homestead/trail_flora.gdshader");material.set_shader_parameter("wind_strength",.025)
	for key in batches:
		var data=batches[key];var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=mesh;mm.instance_count=data.size()
		for i in data.size():mm.set_instance_transform(i,data[i][0]);mm.set_instance_color(i,data[i][1]);mm.set_instance_custom_data(i,data[i][2])
		var node=MultiMeshInstance3D.new();node.name="OverlappingUnderstory_%d_%d"%[key.x,key.y];node.multimesh=mm;node.material_override=material;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;node.visibility_range_end=90;host.world.add_child(node)
	stats["understory_carpet"]={"clusters":clusters,"leaves":leaves,"batches":batches.size(),"triangles_per_leaf":96,"placement":"Irregular patch fields and radial clumps; centers retain route/house/future-site exclusions. Decorative only."}


func build(scene) -> Dictionary:
	host=scene;random.seed=1706318
	resource_reserves=JSON.parse_string(FileAccess.get_file_as_string("res://data/homestead/starter_resources.json")).nodes
	frond_mesh=_make_frond();green_frond_mesh=_make_frond(true);flower_mesh=_make_flowers()
	blue=ShaderMaterial.new();blue.shader=load("res://shaders/homestead/native_leaf.gdshader");blue.set_shader_parameter("leaf_colour",Color(.055,.27,.34));blue.set_shader_parameter("edge_colour",Color(.14,.43,.49));blue.set_shader_parameter("leaf_roughness",.60);blue.set_shader_parameter("position_phase_strength",1.0)
	green=blue.duplicate();green.set_shader_parameter("leaf_colour",Color(.085,.26,.135));green.set_shader_parameter("edge_colour",Color(.24,.43,.18));green.set_shader_parameter("backlight_strength",.46)
	violet=ShaderMaterial.new();violet.shader=load("res://shaders/homestead/flower_spire.gdshader")
	stem=StandardMaterial3D.new();stem.albedo_color=Color(.12,.22,.15);stem.roughness=.86
	var anchors=[[Vector2(22,26),4,2.8],[Vector2(34,19),7,2.5],[Vector2(30,34),1,1.5],[Vector2(45,31),4,2.3],[Vector2(42,47),3,1.6],[Vector2(57,38),2,1.7],[Vector2(12,29),5,1.3],[Vector2(-18,18),6,1.8],[Vector2(20,-20),3,1.8],[Vector2(-20,-14),4,2.2]]
	for index in anchors.size():
		var anchor=anchors[index];var p=anchor[0]
		var radius=_rock(p,anchor[1],anchor[2],random.randf()*TAU)
		if radius==0:continue
		for j in random.randi_range(2,4):
			var angle=random.randf()*TAU;var satellite=p+Vector2(cos(angle),sin(angle))*radius*random.randf_range(.8,1.55)
			_rock(satellite,random.randi_range(1,6),random.randf_range(.4,.95),random.randf()*TAU)
		for j in 4:
			var angle=random.randf()*TAU;var plant=p+Vector2(cos(angle),sin(angle))*radius*random.randf_range(.8,1.4)
			_frond(plant,random.randf_range(.8,1.5),random.randf()*TAU)
			if j%2==0:_spire(plant+Vector2(.45,-.4),random.randf_range(.75,1.2))
	# Narrow upright blooms and compound fronds also form asymmetric trail pockets.
	for p in [Vector2(16,23),Vector2(28,17),Vector2(29,30),Vector2(39,26),Vector2(38,42),Vector2(51,39)]:
		for j in 3:
			_spire(p+Vector2(random.randf_range(-.6,.6),random.randf_range(-.6,.6)),random.randf_range(.75,1.15))
		_frond(p+Vector2(.6,.8),random.randf_range(.9,1.45),random.randf()*TAU)
	var midstory_rng=RandomNumberGenerator.new();midstory_rng.seed=1906318
	for p in [Vector2(8,31),Vector2(26,40),Vector2(37,51),Vector2(52,57),Vector2(65,52),Vector2(64,28),Vector2(34,5),Vector2(-22,26)]:
		_frond(p,midstory_rng.randf_range(2.5,3.6),midstory_rng.randf()*TAU,true)
	for i in 90:
		var p=Vector2(midstory_rng.randf_range(-65,115),midstory_rng.randf_range(-55,120))
		if p.length()<34 or host._path_distance(p)<10:continue
		for j in midstory_rng.randi_range(1,3):
			_frond(p+Vector2(midstory_rng.randf_range(-2,2),midstory_rng.randf_range(-2,2)),midstory_rng.randf_range(1.8,3.4),midstory_rng.randf()*TAU,true)
	_carpet()
	stats["moss_material_resources"]=moss_materials.size()
	stats["scope"]="Reference-led decorative flora; no harvest IDs/lore changes. Adapted CC0 rocks have independent simplified convex collision."
	return stats
