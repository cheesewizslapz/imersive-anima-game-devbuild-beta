extends Node
## Isolated, catalog-backed gathering study. Not the campaign inventory/HUD.
var host
var catalog: Dictionary
var nodes: Array=[]
var inventory={}
var xp={"SK03":0,"SK08":0}
var levels={"SK03":1,"SK08":1}
var equipment: Dictionary
var owned_tools={}
var equipped_tools={}
var active_tool_instance=""
var require_release=false
var tool_panel: PanelContainer
var tool_selectors={}
var migration_pending=false
var active=""
var progress=0.0
var start_position=Vector3.ZERO
var save_path="user://starter_resources.json"
var depleted={}
var label: Label
var progress_bar: ProgressBar
var message=""
var selected={}
var in_combat=false
## Gather card (2026-10-29, Tyler: click only, NO E): click a node -> scripts/hud/gather_card.gd -> Chop sets chop_id.
## One Chop = one gather of the node's remaining swings; each swing pays 1 item and 15 XP (Tyler 2026-10-28,
## DECISION-LOG 49: 15 XP per timber, 45 per tree; canon 3 yield / 10 s unchanged). Stopping loses the current swing. swings_paid persists per node, so
## stopping and restarting cannot pay a swing twice; the node depletes when all its swings are paid.
var chop_id:=""
var swings_paid:={}
var card=null
## Checkpoint 28 assisted approach ("auto check that tree"): holding Use beside a selected node walks the
## player the last short distance into tool reach and faces the real work face. It never starts or grants
## work by itself; the normal finite hold still owns the reward (chapter 60: no automatic gathering).
var last_block=""
var assist_enabled=true
const ASSIST_MAX_DISTANCE=2.2
const ASSIST_SETTLE_MAX_MS=1200 # matches player.gd's blocked-step give-up

func setup(scene) -> void:
	host=scene;legacy_work_face=OS.get_cmdline_user_args().has("--work-face-legacy");catalog=JSON.parse_string(FileAccess.get_file_as_string("res://data/starter_resources.json"))
	equipment=JSON.parse_string(FileAccess.get_file_as_string("res://data/gathering_equipment.json"))
	owned_tools=equipment.loaned_instances.duplicate(true);equipped_tools=equipment.default_equipped.duplicate(true)
	if not InputMap.has_action("use"):
		InputMap.add_action("use");var event=InputEventKey.new();event.physical_keycode=KEY_E;InputMap.action_add_event("use",event)
	_load_state()
	for entry in catalog.nodes:_make_node(entry)
	var layer=CanvasLayer.new();layer.name="PilotGatheringStudy";add_child(layer);layer.visible=not host.capture_mode
	label=Label.new();label.position=Vector2(22,134);label.add_theme_font_size_override("font_size",16);label.add_theme_color_override("font_shadow_color",Color.BLACK);label.add_theme_constant_override("shadow_outline_size",5);layer.add_child(label)
	progress_bar=ProgressBar.new();progress_bar.position=Vector2(22,226);progress_bar.size=Vector2(420,12);progress_bar.show_percentage=false;progress_bar.max_value=1;progress_bar.visible=false;layer.add_child(progress_bar)
	_tool_ui(layer)
	card=load("res://scripts/hud/gather_card.gd").new(self);layer.add_child(card)
	for node in nodes:_node_interactable(node)
	# Additional nonharvest growth forms belong to the same native species.
	for entry in [[-15,18,2,1.35],[24,36,3,1.6],[51,29,2,1.75],[65,59,3,1.4],[-18,-13,3,1.6]]:
		var tree=load("res://assets/adapted/thaelun_young_%02d.glb"%entry[2]).instantiate()
		host.world.add_child(tree);tree.name="ProtectedMaturingThaelun";tree.position=Vector3(entry[0],host.height_at(entry[0],entry[1])-.05,entry[1]);tree.scale=Vector3.ONE*entry[3];tree.rotation.y=float(entry[0])*.23
		_tree_materials(tree)
		var body=StaticBody3D.new();tree.add_child(body);var col=CollisionShape3D.new();var cylinder=CylinderShape3D.new();cylinder.height=3; cylinder.radius=.24;col.shape=cylinder;col.position.y=1.5;body.add_child(col)


## 2026-10-30 (side quests "Firewood for the inn" / "Ore for the smith"): nodes can also stand on the STANDIN road strip
## near the Ford. OpeningMQ02 sets `strip` and calls add_nodes() once the strip exists; _h() reads it there.
var strip=null
func _h(x: float,z: float) -> float:
	if strip!=null and strip.owns(x,z):return strip.height_at(x,z)
	return host.height_at(x,z)

func _make_node(entry) -> Dictionary:
	var contract=catalog.contracts[entry.item]
	var holder=Node3D.new();holder.name=entry.id;host.world.add_child(holder)
	var p=Vector2(entry.xz[0],entry.xz[1]);holder.position=Vector3(p.x,_h(p.x,p.y),p.y)
	var node={"id":entry.id,"item":entry.item,"contract":contract,"root":holder,"xz":p,"point":holder.position+Vector3.UP,"entry":entry}
	if entry.item=="M_WOODCUTTING_01":_tree(node)
	else:_ore(node)
	nodes.append(node);_set_depleted(node,depleted.has(node.id))
	return node

func add_nodes(entries: Array, p_strip) -> void:
	strip=p_strip
	for entry in entries:
		var known=false
		for n in nodes:
			if n.id==entry.id:known=true
		if not known:_node_interactable(_make_node(entry))

func _tree_materials(tree) -> void:
	for mi in tree.find_children("*","MeshInstance3D",true,false):
		# 2026-10-29 stump step: the cut face of the real-trunk stump (source/make_thaelun_stumps.py) is light inner
		# wood; its vertex colours draw the cambium edge, growth rings and pith. It must never get the leaf shader.
		if "StumpCap" in mi.name:
			var cap=StandardMaterial3D.new();cap.albedo_color=STUMP_CAP_COLOUR;cap.vertex_color_use_as_albedo=true;cap.roughness=.85
			mi.material_override=cap;mi.visibility_range_end=150;continue
		var mat=ShaderMaterial.new()
		if "Bark" in mi.name:
			mat.shader=load("res://shaders/native_bark.gdshader")
			mat.set_shader_parameter("bark_detail",load("res://assets/materials/bark_brown_02/bark_brown_02_diff_2k.jpg"))
			mat.set_shader_parameter("bark_surface",load("res://assets/materials/bark_brown_02/bark_brown_02_arm_2k.jpg"))
		else:
			mat.shader=load("res://shaders/native_leaf.gdshader");mat.set_shader_parameter("leaf_colour",Color(.10,.34,.16));mat.set_shader_parameter("edge_colour",Color(.28,.48,.21));mat.set_shader_parameter("leaf_roughness",.68);mat.set_shader_parameter("vertex_tint_strength",1.0)
		mi.material_override=mat;mi.visibility_range_end=150

func _tree(node) -> void:
	var e=node.entry;var tree=load("res://assets/adapted/thaelun_young_%02d.glb"%int(e.variant)).instantiate()
	node.root.add_child(tree);tree.scale=Vector3.ONE*float(e.scale);tree.rotation.y=float(e.yaw);_tree_materials(tree);node.growth=tree
	# Checkpoint 28: the young trunks lean and taper, so the visible bark is not centred on the node origin.
	# Measure the real bark cross-sections and put the work face, collision, band and stump on the trunk itself.
	_measure_trunk(node)
	if legacy_work_face:
		var stump0=MeshInstance3D.new();var mesh0=CylinderMesh.new();mesh0.top_radius=.17;mesh0.bottom_radius=.23;mesh0.height=.28;stump0.mesh=mesh0;stump0.position.y=.14;stump0.material_override=host.wood;node.root.add_child(stump0);node.stump=stump0
		var body0=StaticBody3D.new();node.root.add_child(body0);var col0=CollisionShape3D.new();var shape0=CylinderShape3D.new();shape0.radius=.23;shape0.height=2.3;col0.shape=shape0;col0.position.y=1.15;body0.add_child(col0);node.body=body0;node.collision=col0
		var band0=MeshInstance3D.new();var torus0=TorusMesh.new();torus0.inner_radius=.18;torus0.outer_radius=.23;torus0.rings=16;torus0.ring_segments=6;band0.mesh=torus0;band0.position.y=.85;band0.material_override=host.bronze;node.root.add_child(band0);node.marker=band0
		node.erase("trunk");return
	var base=node.trunk[.14];var mid=node.trunk[.6];var ring=node.trunk[.85]
	# 2026-10-29 (research 2026-10-29-gathering-visuals section 3): the depleted stump is the tree's own trunk cut
	# 0.34 m above the node origin (Blender bisect + filled cap), with the tree's scale, yaw and position, so it sits
	# exactly where the trunk stood and shows the same bark. Missing file -> the old cylinder, with a warning.
	var stump_path="res://assets/adapted/thaelun_young_%02d_stump.glb"%int(e.variant)
	if ResourceLoader.exists(stump_path):
		var stump_scene=load(stump_path).instantiate();stump_scene.name="Stump"
		node.root.add_child(stump_scene);stump_scene.position=tree.position;stump_scene.scale=tree.scale;stump_scene.rotation.y=tree.rotation.y
		_tree_materials(stump_scene);node.stump=stump_scene
	else:
		push_warning("starter_resources: missing %s, using the cylinder stump"%stump_path)
		var stump=MeshInstance3D.new();var mesh=CylinderMesh.new();mesh.top_radius=maxf(.08,base.radius*.82);mesh.bottom_radius=maxf(.1,base.radius*1.05);mesh.height=.28;stump.mesh=mesh;stump.position=Vector3(base.center.x,.14,base.center.z);stump.material_override=host.wood;node.root.add_child(stump);node.stump=stump
	_add_stump_chips(node,base,tree)
	var body=StaticBody3D.new();node.root.add_child(body);var col=CollisionShape3D.new();var shape=CylinderShape3D.new();shape.radius=mid.radius+.01;shape.height=2.3;col.shape=shape;col.position=Vector3(mid.center.x,1.15,mid.center.z);body.add_child(col);node.body=body;node.collision=col
	# 2026-10-29 (Tyler: "what is the ring on the tree"; research 2026-10-29-gathering-visuals: WoW, FFXIV and New World
	# mark nodes by hover/tracking, never a prop on the tree): the bronze band is gone; the hover ring and gather card
	# mark harvestable trees. node.marker stays as an empty node so the depleted toggle keeps working.
	var band=Node3D.new();band.name="HarvestMarker";band.position=Vector3(ring.center.x,.85,ring.center.z);node.root.add_child(band);node.marker=band
	if not legacy_work_face:node.point=node.root.position+Vector3(node.trunk[STRIKE_HEIGHT].center.x,1.0,node.trunk[STRIKE_HEIGHT].center.z)

# 2026-10-30 (Tyler rejected the box chips: "look nothing like the tree and are square blocks"): the chips are real
# slivers cut from the same trunk mesh (source/make_thaelun_chips.py), bark on the outside and cut wood inside, with
# the tree's own materials and scale. Hidden while standing and restored with the stump.
const CHIPS_PATH="res://assets/adapted/thaelun_chips.glb"
func _add_stump_chips(node,base,tree) -> void:
	if not ResourceLoader.exists(CHIPS_PATH):return
	var source=load(CHIPS_PATH).instantiate();var meshes=source.find_children("*","MeshInstance3D",true,false)
	var chips=Node3D.new();chips.name="StumpChips";node.root.add_child(chips);node.chips=chips
	var rng=RandomNumberGenerator.new();rng.seed=hash(str(node.id))
	var count=9
	for i in count:
		var chip=meshes[i%meshes.size()].duplicate();chip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var angle=TAU*(float(i)+rng.randf_range(-.3,.3))/float(count)
		var radius=base.radius+rng.randf_range(.10,.45)
		var x=base.center.x+cos(angle)*radius;var z=base.center.z+sin(angle)*radius
		var y=_h(node.root.position.x+x,node.root.position.z+z)-node.root.position.y+.005
		chip.transform=Transform3D(Basis(Vector3.UP,rng.randf_range(0,TAU))*Basis(Vector3.RIGHT,rng.randf_range(-.25,.25)),Vector3(x,y,z))
		chip.scale=tree.scale*1.8;chips.add_child(chip)  # real axe chips are ~10-16 cm; the raw trunk slivers read too small
	source.free()
	# Each chip mesh has two surfaces: 0 = bark (same shader as the tree), 1 = cut wood (the stump cap tone).
	var bark=ShaderMaterial.new();bark.shader=load("res://shaders/native_bark.gdshader")
	bark.set_shader_parameter("bark_detail",load("res://assets/materials/bark_brown_02/bark_brown_02_diff_2k.jpg"))
	bark.set_shader_parameter("bark_surface",load("res://assets/materials/bark_brown_02/bark_brown_02_arm_2k.jpg"))
	var wood=StandardMaterial3D.new();wood.albedo_color=STUMP_CAP_COLOUR;wood.roughness=.85
	for chip in chips.get_children():
		chip.set_surface_override_material(0,bark)
		if chip.mesh.get_surface_count()>1:chip.set_surface_override_material(1,wood)
		chip.visibility_range_end=60

## Warm weathered inner-wood tone of the stump's cut face (same value as source/make_thaelun_stumps.py CAP_COLOUR).
const STUMP_CAP_COLOUR=Color(.55,.37,.22)
## Strike height above the node's ground point; the checkpoint-24..27 working face used the same height.
const STRIKE_HEIGHT=1.15
## Run with "-- --work-face-legacy" to restore the checkpoint-27 origin-centred work face for comparison.
var legacy_work_face=false

func _measure_trunk(node) -> void:
	var faces=[]
	for mi in node.growth.find_children("*","MeshInstance3D",true,false):
		if "Bark" in mi.name:faces.append({"mesh":mi.mesh.generate_triangle_mesh(),"xf":node.root.global_transform.affine_inverse()*mi.global_transform})
	node.bark_faces=faces;node.trunk={}
	for h in [.14,.6,.85,STRIKE_HEIGHT]:node.trunk[h]=_trunk_section(faces,h)

func _trunk_section(faces: Array,height: float) -> Dictionary:
	# Two passes of 16 inward horizontal rays: centre = mean hit point, radius = mean hit distance.
	var center=Vector3(0,height,0);var radius=.23;var hits=[]
	for attempt in 2:
		hits=[]
		for k in 16:
			var a=TAU*k/16.0;var dir=Vector3(cos(a),0,sin(a))
			var hit=_bark_hit(faces,center+dir*1.2,-dir,1.2)
			if not hit.is_empty():hits.append(hit.position)
		if hits.size()<8:break
		var sum=Vector3.ZERO
		for p in hits:sum+=p
		center=sum/hits.size();center.y=height
		radius=0.0
		for p in hits:radius+=Vector2(p.x-center.x,p.z-center.z).length()
		radius/=hits.size()
	if hits.size()<8:return {"center":Vector3(0,height,0),"radius":.23,"measured":false}
	return {"center":center,"radius":radius,"measured":true}

func _bark_hit(faces: Array,origin: Vector3,direction: Vector3,length: float) -> Dictionary:
	var best={};var best_d=INF
	for f in faces:
		var inv=f.xf.affine_inverse()
		var hit=f.mesh.intersect_segment(inv*origin,inv*(origin+direction*length))
		if not hit.is_empty():
			var p=f.xf*hit.position;var d=p.distance_to(origin)
			if d<best_d:best_d=d;best={"position":p}
	return best

func _ore(node) -> void:
	var e=node.entry;var rock=load("res://assets/adapted/moss_boulder_%02d.glb"%int(e.variant)).instantiate()
	node.root.add_child(rock);rock.position.y=-float(e.scale)*.12;rock.scale=Vector3.ONE*float(e.scale);rock.rotation.y=float(e.yaw)
	var surfaces=[]
	var body=StaticBody3D.new();node.root.add_child(body);node.body=body
	for mi in rock.find_children("*","MeshInstance3D",true,false):
		surfaces.append({"mesh":mi.mesh.generate_triangle_mesh(),"transform":node.root.global_transform.affine_inverse()*mi.global_transform})
		var col=CollisionShape3D.new();col.shape=mi.mesh.create_convex_shape(true,true);col.transform=node.root.global_transform.affine_inverse()*mi.global_transform;body.add_child(col)
	var seam=MeshInstance3D.new();node.root.add_child(seam);node.growth=seam
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Branching ribbons conform to the actual imported rock surface, not its AABB.
	for branch in 4:
		for segment in 14:
			if sin(float(branch*113+segment*27))*.5+.5<.14:continue
			var points=[]
			for corner in [Vector2(0,-1),Vector2(1,-1),Vector2(1,1),Vector2(0,1)]:
				var t=(float(segment)+corner.x)/14.0;var center=_vein_point(branch,t)
				var tangent=(_vein_point(branch,t+.002)-_vein_point(branch,t-.002)).normalized()
				var width=.015*(.78+.30*sin(t*31.0+branch*7.0))
				var p=(center+Vector2(-tangent.y,tangent.x)*corner.y*width)*float(e.scale)
				var hit=_rock_hit(surfaces,p.x,p.y)
				if hit.is_empty():points.clear();break
				points.append(hit.position+hit.normal*.014)
			if points.size()==4:
				for j in [0,2,1,0,3,2]:st.set_uv(Vector2([0,0,1,1][j],points[j].length()*3));st.add_vertex(points[j])
	# Angular inclusions sit partly proud of the fracture, giving it mineral faces
	# rather than a continuous painted stripe. All contact follows the host mesh.
	var mineral_rng=RandomNumberGenerator.new();mineral_rng.seed=21861+int(e.variant)
	for i in 26:
		var center=_vein_point(i%4,mineral_rng.randf_range(.06,.95))*float(e.scale)
		center+=Vector2(mineral_rng.randf_range(-.045,.045),mineral_rng.randf_range(-.045,.045))
		var contact=_rock_hit(surfaces,center.x,center.y)
		if contact.is_empty():continue
		var points=[];var radius=mineral_rng.randf_range(.036,.075)*float(e.scale)
		var angle=mineral_rng.randf()*TAU
		for corner in 5:
			var a=angle+TAU*float(corner)/5;var offset=Vector2(cos(a),sin(a))*radius*mineral_rng.randf_range(.7,1.2)
			var hit=_rock_hit(surfaces,center.x+offset.x,center.y+offset.y)
			if hit.is_empty():points.clear();break
			points.append(hit.position+hit.normal*.01)
		if points.size()!=5:continue
		var peak=contact.position+contact.normal*mineral_rng.randf_range(.025,.052)
		for j in 5:
			for vertex in [points[j],points[(j+1)%5],peak]:
				st.set_uv(Vector2(.25 if vertex!=peak else .5,float(i)*.13));st.add_vertex(vertex)
	st.generate_normals();seam.mesh=st.commit()
	var material=ShaderMaterial.new();material.shader=load("res://shaders/veyrite_seam.gdshader");seam.material_override=material
	var hit=_rock_hit(surfaces,0,0)
	if not hit.is_empty():node.point=node.root.position+hit.position+Vector3.UP*.05

func _vein_point(branch: int,t: float) -> Vector2:
	if branch==0:return Vector2((t-.5)*1.05,sin(t*8)*.11+.025*sin(t*39))
	var fork=.19+float(branch-1)*.24
	var origin=_vein_point(0,fork)
	var side=-1.0 if branch==2 else 1.0
	return origin+Vector2(t*.32,side*t*.34+sin(t*13.0)*.025)

func _rock_hit(surfaces: Array,x: float,z: float) -> Dictionary:
	var best={};var top=-1000.0
	for surface in surfaces:
		var tr: Transform3D=surface.transform
		var hit=surface.mesh.intersect_segment(tr.affine_inverse()*Vector3(x,6,z),tr.affine_inverse()*Vector3(x,-3,z))
		if not hit.is_empty():
			var p=tr*hit.position;var normal=(tr.basis.inverse().transposed()*hit.normal).normalized()
			if p.y>top:best={"position":p,"normal":normal};top=p.y
	return best

func _set_depleted(node,value: bool) -> void:
	node.growth.visible=not value
	if node.has("stump"):
		node.stump.visible=value;node.marker.visible=not value
		if node.has("chips"):node.chips.visible=value
		node.collision.shape.height=.28 if value else 2.3;node.collision.position.y=.14 if value else 1.15
		if node.has("trunk"):
			var c=node.trunk[.14 if value else .6];node.collision.position.x=c.center.x;node.collision.position.z=c.center.z
			node.collision.shape.radius=(node.trunk[.14].radius*1.05 if value else c.radius+.01)

func _tool_ui(layer: CanvasLayer) -> void:
	var button=Button.new();button.text="Tools / profession gear";button.position=Vector2(22,248);layer.add_child(button)
	button.pressed.connect(_toggle_tools)
	tool_panel=PanelContainer.new();tool_panel.position=Vector2(22,290);tool_panel.custom_minimum_size=Vector2(440,0);tool_panel.visible=false;layer.add_child(tool_panel)
	var style=StyleBoxFlat.new();style.bg_color=Color(.035,.07,.055,.97);style.content_margin_left=16;style.content_margin_right=16;style.content_margin_top=12;style.content_margin_bottom=12;style.corner_radius_top_left=7;style.corner_radius_top_right=7;style.corner_radius_bottom_left=7;style.corner_radius_bottom_right=7;tool_panel.add_theme_stylebox_override("panel",style)
	var column=VBoxContainer.new();column.add_theme_constant_override("separation",9);tool_panel.add_child(column)
	var title=Label.new();title.text="Profession tool belt Ã‚Â· pilot loan equipment";column.add_child(title)
	for family in equipment.slots:
		var row=HBoxContainer.new();column.add_child(row)
		var name_label=Label.new();name_label.text=equipment.slots[family].label;name_label.custom_minimum_size.x=150;row.add_child(name_label)
		var picker=OptionButton.new();picker.custom_minimum_size.x=260;row.add_child(picker);picker.add_item("[Empty]");picker.set_item_metadata(0,"")
		for instance in owned_tools:
			var definition=equipment.definitions.get(owned_tools[instance],{})
			if _family(definition)==family:
				picker.add_item(definition.name);picker.set_item_metadata(picker.item_count-1,instance)
		picker.item_selected.connect(_pick_tool.bind(family,picker));tool_selectors[family]=picker
	var hint=Label.new();hint.text="The resource selects its equipped tool.\nCombat weapon and ability slots stay unchanged.\nEsc releases the mouse so you can use this panel.";column.add_child(hint)
	var close=Button.new();close.text="Close tool belt";close.pressed.connect(_toggle_tools);column.add_child(close)
	_refresh_tools()

func _refresh_tools() -> void:
	for family in tool_selectors:
		var picker=tool_selectors[family];picker.select(0)
		for i in range(1,picker.item_count):
			if picker.get_item_metadata(i)==equipped_tools.get(family,""):picker.select(i);break

func _toggle_tools() -> void:
	tool_panel.visible=not tool_panel.visible;cancel_for_combat_or_ui()
	if tool_panel.visible:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _pick_tool(index: int,family: String,picker: OptionButton) -> void:
	set_equipped_tool(family,picker.get_item_metadata(index));_refresh_tools()

func _family(definition: Dictionary) -> String:
	var parts=str(definition.get("id","")).split("_",false,2)
	return parts[2] if parts.size()==3 else ""

func _resolve_slot(family: String) -> Dictionary:
	var instance=str(equipped_tools.get(family,""))
	if instance.is_empty() or not owned_tools.has(instance):return {}
	var definition=equipment.definitions.get(owned_tools[instance],{})
	if definition.is_empty() or _family(definition)!=family:return {}
	var skill=str(equipment.slots[family].skill) if equipment.slots.has(family) else ""
	if int(levels.get(skill,0))<int(definition.equip_level):return {}
	return {"instance":instance,"definition":definition,"band":int(definition.material_band)}

func set_equipped_tool(family: String,instance: String) -> bool:
	if not equipment.slots.has(family):return false
	if not instance.is_empty():
		if not owned_tools.has(instance):return false
		var definition=equipment.definitions.get(owned_tools[instance],{})
		if definition.is_empty() or _family(definition)!=family or int(levels[equipment.slots[family].skill])<int(definition.equip_level):return false
	equipped_tools[family]=instance;cancel_for_combat_or_ui();_save_state();return true

func _tool_for(node: Dictionary) -> Dictionary:
	return _resolve_slot(node.contract.tool_rule.required_family)

func _use_label() -> String:
	var events=InputMap.action_get_events("use")
	if events.is_empty():return "Use (unbound)"
	var event=events[0]
	if event is InputEventKey:
		var code=event.physical_keycode if event.physical_keycode!=0 else event.keycode
		var modifiers=("Ctrl+" if event.ctrl_pressed else "")+("Alt+" if event.alt_pressed else "")+("Shift+" if event.shift_pressed else "")
		return modifiers+OS.get_keycode_string(code)
	return event.as_text()

func _save_state() -> void:
	var destination=ProjectSettings.globalize_path(save_path)
	if migration_pending and FileAccess.file_exists(save_path) and not FileAccess.file_exists(save_path+".schema1-backup"):
		if DirAccess.copy_absolute(destination,destination+".schema1-backup")!=OK:message="Cannot preserve old gathering save; save deferred.";return
	var temporary=save_path+".tmp"
	var file=FileAccess.open(temporary,FileAccess.WRITE)
	if not file:message="Cannot save gathering state.";return
	file.store_string(JSON.stringify({"schema":2,"inventory":inventory,"xp":xp,"depleted":depleted,"swings_paid":swings_paid,"owned_tools":owned_tools,"equipped_tools":equipped_tools},"\t"));file.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary),destination)==OK:migration_pending=false
	else:message="Cannot commit gathering save; prior snapshot retained."

func _load_state() -> void:
	migration_pending=false
	if not FileAccess.file_exists(save_path):return
	var data=JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if data is Dictionary and int(data.get("schema",0)) in [1,2]:
		inventory=data.get("inventory",{});xp=data.get("xp",{"SK03":0,"SK08":0});depleted=data.get("depleted",{});swings_paid=data.get("swings_paid",{})
		if int(data.schema)==2:
			owned_tools=data.get("owned_tools",{});equipped_tools=data.get("equipped_tools",{})
		else:
			owned_tools=equipment.loaned_instances.duplicate(true);equipped_tools=equipment.default_equipped.duplicate(true);migration_pending=true

## Click targets for the gather card (story mode's interaction.gd picks them; inert elsewhere).
func _node_interactable(node) -> void:
	var I=load("res://scripts/quest/interaction.gd")
	var tree=str(node.item)=="M_WOODCUTTING_01"
	var it=I.Interactable.new("GATHER_"+str(node.id),"chop" if tree else "mine",str(catalog.names[node.item].name))
	it.chest=true;it.range_m=20.0
	var n=node
	it.on_use=func(_p): card.open(n)
	node.root.add_child(it)

func start_chop(node: Dictionary) -> void:
	if depleted.has(node.id):return
	chop_id=str(node.id);require_release=false;message=""

func stop_chop() -> void:
	chop_id="";_reset_action()

func gather_duration(node: Dictionary) -> float:
	var implement=_tool_for(node)
	if implement.is_empty():return 0.0
	return float(node.contract.seconds)*(1.0-minf(.30,maxi(0,int(implement.band)-1)*.02))

func _reset_action() -> void:
	active="";progress=0;active_tool_instance=""
	if host and host.player and host.player.gathering_visual:host.player.gathering_visual.stop()

func cancel_for_combat_or_ui() -> void:
	_reset_action();require_release=true;chop_id=""

func _working_surface(node: Dictionary,position: Vector3) -> Dictionary:
	# Selection remains 2.8m; finite work requires a surface within real tool reach.
	if node.is_empty():return {}
	if node.item=="M_WOODCUTTING_01":
		if not node.has("trunk"):
			var normal=position-node.root.position;normal.y=0;normal=normal.normalized()
			return {"position":node.root.position+normal*.23+Vector3.UP*1.15,"normal":normal}
		# Checkpoint 28: the face is the real bark point on the line from the player to the trunk axis at strike height.
		var section=_strike_section(node,position)
		var axis=node.root.position+section.center
		var n=position-axis;n.y=0
		if n.length()<.001:n=Vector3.FORWARD
		n=n.normalized()
		var hit=_bark_hit(node.bark_faces,section.center+n*1.2,-n,1.2)
		var local=hit.position if not hit.is_empty() else section.center+n*section.radius
		return {"position":node.root.position+local,"normal":n,"axis":axis}
	var from=position+Vector3.UP*1.1
	var query=PhysicsRayQueryParameters3D.create(from,node.point-Vector3.UP*.12)
	query.exclude=[host.player.get_rid()]
	var hit=host.world.get_world_3d().direct_space_state.intersect_ray(query)
	return {"position":hit.position,"normal":hit.normal} if not hit.is_empty() and hit.collider==node.body else {}

## Checkpoint 28 slope fix: on sloped ground you chop the trunk at your own waist height, not a fixed
## height above the tree's root. Flat ground (within 10cm) keeps the exact STRIKE_HEIGHT face.
func _strike_section(node: Dictionary,position: Vector3) -> Dictionary:
	var dy=position.y-node.root.position.y
	if absf(dy)<.1:return node.trunk[STRIKE_HEIGHT]
	var h=snappedf(clampf(STRIKE_HEIGHT+dy,.6,1.6),.05)
	if not node.trunk.has(h):node.trunk[h]=_trunk_section(node.bark_faces,h)
	return node.trunk[h]

func _within_work_reach(surface: Dictionary,position: Vector3) -> bool:
	return not surface.is_empty() and (position+Vector3.UP*1.1).distance_to(surface.position)<=.95

func _step(node: Dictionary,held: bool,delta: float,now: float,position: Vector3,clear=true) -> bool:
	last_block=""
	if not held:
		_reset_action();require_release=false;return false
	if require_release:return false
	if node.is_empty() or not clear or in_combat:
		if not active.is_empty() or in_combat:require_release=true
		_reset_action();return false
	var c=node.contract
	var implement=_tool_for(node)
	if depleted.has(node.id) or position.distance_to(node.root.position)>2.8 or implement.is_empty() or int(implement.band)<int(c.tool_rule.minimum_band) or int(levels[c.gathering_skill])<int(c.minimum_skill_level):
		if not active.is_empty():require_release=true
		_reset_action();return false
	var surface=_working_surface(node,position)
	if not _within_work_reach(surface,position):
		if not active.is_empty():require_release=true
		elif not surface.is_empty():last_block="reach"
		_reset_action();return false
	# While the assisted step-in is still settling, wait for it before pinning the start position.
	# The wait is bounded here, not only by the player's physics timeout: a paused/physics-off player must never stall work.
	if active.is_empty() and host and host.player and host.player.get("assist_active"):
		if Time.get_ticks_msec()-int(host.player.assist_started_ms)<=ASSIST_SETTLE_MAX_MS:last_block="settling";return false
		host.player.assist_cancel()
	if active.is_empty():active=node.id;start_position=position;progress=0;active_tool_instance=implement.instance
	if active!=node.id or active_tool_instance!=implement.instance or position.distance_to(start_position)>.3:
		cancel_for_combat_or_ui();return false
	progress+=delta
	if host and host.player and host.player.gathering_visual:host.player.gathering_visual.update_work(delta,node,implement,surface)
	var duration=float(c.seconds)*(1.0-minf(.30,maxi(0,int(implement.band)-1)*.02))
	var total=int(c.yield_count)
	var per=duration/float(total)
	if progress<per:return false
	# one swing done: +1 item and a third of the XP, then the next swing starts from 0
	progress-=per
	var paid=int(swings_paid.get(node.id,0))+1
	swings_paid[node.id]=paid
	# Tyler 2026-10-28 (DECISION-LOG 49): Woodcutting XP is 15 per timber = 15 per swing, 45 per tree (c.xp is 15).
	var gain_xp=int(c.xp)
	inventory[node.item]=int(inventory.get(node.item,0))+1
	xp[c.gathering_skill]=int(xp.get(c.gathering_skill,0))+gain_xp
	var item_name=str(catalog.names[node.item].name)+(" Wood" if str(node.item)=="M_WOODCUTTING_01" else "")
	var skill_name="Woodcutting" if c.gathering_skill=="SK08" else "Mining"
	message="+1 %s Ã‚Â· +%d %s XP"%[item_name,gain_xp,skill_name]
	if card:card.show_gain("+1 %s   +%d %s XP"%[item_name,gain_xp,skill_name])
	if paid>=total:
		swings_paid.erase(node.id)
		depleted[node.id]=now;_set_depleted(node,true);cancel_for_combat_or_ui()
		message="Collected %d %s Ã‚Â· +%d %s XP"%[total,item_name,int(c.xp)*total,skill_name]
	_save_state()
	return paid>=total

## Chopping stance distances (feet to the work face, horizontal). The axe stands a step back so the arm can
## extend into the chop; the 0.95m reach rule still applies. Only nudges when outside the comfortable band.
## Checkpoint 32: the diagonal chop holds the hand out to the side of the face instead of in line with it, so the
## axe stance comes in (0.82 -> 0.56m) and the arm still extends. "-- --wrist-legacy" keeps checkpoint 31's 0.82m.
var ASSIST_STANCE={"M_WOODCUTTING_01":.82 if OS.get_cmdline_user_args().has("--wrist-legacy") else .56}
const ASSIST_STANCE_DEFAULT=.72
func assist_stance_for(node: Dictionary) -> float:return float(ASSIST_STANCE.get(node.item,ASSIST_STANCE_DEFAULT))
var assist_tried_id=""
func _assist(node: Dictionary,held: bool,position: Vector3) -> void:
	var player=host.player if host else null
	if not player or not player.has_method("assist_to"):return
	if not held:assist_tried_id=""
	if not held or not assist_enabled or in_combat or require_release or node.is_empty() or not active.is_empty():
		if player.assist_active and (not held or node.is_empty()):player.assist_cancel()
		return
	if node.id==assist_tried_id:return # one step-in per press, so a blocked stance can never loop
	if player.assist_active or position.distance_to(node.root.position)>ASSIST_MAX_DISTANCE:return
	var surface=_working_surface(node,position)
	if surface.is_empty():return
	var d=position-surface.position;d.y=0
	if d.length()<.05:return
	var ideal=assist_stance_for(node)
	if absf(d.length()-ideal)<=.08 and _within_work_reach(surface,position):return
	var stand=surface.position+d.normalized()*ideal;stand.y=position.y
	assist_tried_id=node.id;player.assist_to(stand,surface.position)

func _renew(now: float,position: Vector3) -> void:
	if in_combat:return
	for node in nodes:
		if depleted.has(node.id) and now-float(depleted[node.id])>=float(node.contract.renewal_seconds) and position.distance_to(node.root.position)>20:
			depleted.erase(node.id);_set_depleted(node,false);_save_state()

func _line_clear(node) -> bool:
	var query=PhysicsRayQueryParameters3D.create(host.player.position+Vector3.UP*1.1,node.point)
	query.exclude=[host.player.get_rid()]
	var hit=host.world.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider==node.body

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		# Reserve combat inputs; never consume, bind or change equipment with them.
		# The main game's authoritative cast/attack pipeline must call the same cancel hook.
		if event.physical_keycode in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_MINUS,KEY_EQUAL,KEY_T]:cancel_for_combat_or_ui()
		for action in ["attack","special","skill_1","skill_2","skill_3","skill_4","skill_5","skill_6","skill_7","skill_8","skill_9","skill_10","hud_slot_11","hud_slot_12"]:
			if InputMap.has_action(action) and event.is_action_pressed(action):cancel_for_combat_or_ui()

func _process(delta: float) -> void:
	if not host or host.capture_mode or host.verify_mode:return
	var now=Time.get_unix_time_from_system();var position=host.player.position
	_renew(now,position);selected={};var closest=2.8
	for node in nodes:
		var distance=position.distance_to(node.root.position)
		if distance<closest and _line_clear(node):selected=node;closest=distance
	# Tyler 2026-10-29: no E. The work runs while Chop is on for the node in reach; walking away stops it.
	if chop_id!="" and (selected.is_empty() or str(selected.id)!=chop_id):
		var target=nodes.filter(func(n): return str(n.id)==chop_id)
		if target.is_empty() or position.distance_to(target[0].root.position)>3.2:stop_chop()
	var held=chop_id!="" and not selected.is_empty() and str(selected.id)==chop_id
	_assist(selected,held,position)
	if tool_panel.visible or get_viewport().gui_get_focus_owner() is LineEdit or get_viewport().gui_get_focus_owner() is TextEdit:cancel_for_combat_or_ui()
	else:_step(selected,held,delta,now,position)
	var prompt="Approach a marked young Thaelun or exposed Veyrite seam."
	if not selected.is_empty():
		var c=selected.contract;prompt=catalog.names[selected.item].name
		if depleted.has(selected.id):prompt+=" Ã‚Â· depleted (5-minute renewal, away from site)"
		else:
			var implement=_tool_for(selected)
			if implement.is_empty():prompt+=" Ã‚Â· equip an owned %s in Tools"%c.tool_rule.required_family
			elif int(levels[c.gathering_skill])<int(c.minimum_skill_level):prompt+=" Ã‚Â· requires skill level %d (current %d)"%[c.minimum_skill_level,levels[c.gathering_skill]]
			elif int(implement.band)<int(c.tool_rule.minimum_band):prompt+=" Ã‚Â· requires tool band %d"%c.tool_rule.minimum_band
			elif not _within_work_reach(_working_surface(selected,position),position):prompt+=" Ã‚Â· step closer to the exposed surface"
			else:prompt+=" Ã‚Â· Auto: %s Ã‚Â· click it, then Chop"%implement.definition.name
	progress_bar.visible=not active.is_empty()
	if not active.is_empty() and not selected.is_empty():
		var implement=_tool_for(selected)
		if not implement.is_empty():progress_bar.value=progress/(float(selected.contract.seconds)*(1.0-minf(.30,maxi(0,int(implement.band)-1)*.02)))
	var axe=_resolve_slot("AXE");var pick=_resolve_slot("PICK")
	label.text="TOOL BELT Ã‚Â· Woodcutting: %s Ã‚Â· Mining: %s\n%s\nThaelun: %d Ã‚Â· Veyrite Ore: %d  |  Woodcutting XP: %d Ã‚Â· Mining XP: %d\n%s"%[axe.definition.name if not axe.is_empty() else "[Empty]",pick.definition.name if not pick.is_empty() else "[Empty]",prompt,inventory.get("M_WOODCUTTING_01",0),inventory.get("M_MINING_01",0),xp.SK08,xp.SK03,message]

