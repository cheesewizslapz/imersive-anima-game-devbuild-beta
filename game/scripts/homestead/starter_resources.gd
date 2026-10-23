extends Node
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## Homestead starter gathering (build-1-40 A3, 2026-10-20, PROVISIONAL): the woodland pilot's chapter-60 gathering
## (anima-visual-pilot/scripts/starter_resources.gd, latest master) on the game Player. Rules kept exactly: hold Use for
## one finite yield (10 s, 3 items, 15 XP), only the EQUIPPED tool of the node's family counts (never an unequipped
## higher tool), 0.95 m work reach / 2.8 m selection with line of sight, release Use after an interruption, 300 s
## renewal away from the node, cancel on attack / special / ability slots, the assisted step into the chopping stance.
## Game changes:
##  - world positions throughout (the module root sits at (-1496, -14.354, 904); the pilot mixed local and global);
##  - the player is the gathering actor adapter (scripts/gathering_motion/gathering_actor.gd) over the game Player;
##  - yields go into Inventory (M_WOODCUTTING_01 "Thaelun", M_MINING_01 "Veyrite Ore"): inside an adventure through
##    Campaign.submit (a "grant" with one receipt per depletion, so a yield is never paid twice), outside through
##    Inventory.add;
##  - tools are owned when they are in the bag (TOOL_01_AXE / TOOL_01_PICK, ...); the belt only chooses which owned
##    tool fills each family slot. An EMPTY slot that was never set fills itself with the lowest-band owned tool
##    (PROVISIONAL); a slot the player emptied stays empty;
##  - XP (SK08 Woodcutting / SK03 Mining): inside an adventure it goes to Campaign.add_general_skill_xp right after the
##    yield's grant (receipt HOMESTEAD:<node>:<ms>:xp, build-1-40 B9), so a checkpoint load rolls it back with the
##    rest of the story; `xp` is then only a read-only mirror of Campaign.general_skill. Outside an adventure it stays in
##    this module's state file (no Campaign track there);
##  - inside an adventure the depletion clock is Campaign state (cooldown_ready_utc_ms "homestead:<node>"); the belt
##    (and, outside an adventure, everything) is in homestead_gathering.json in the adventure's profile folder;
##  - prompt via the HUD hint line, progress via the HUD cast bar, results via hud.flash; no pilot labels;
##  - the pilot's KEY_1..= / T reservation list is gone: cancels come from the game's actions (attack, special,
##    skill_1..10, hud_slot_11/12) and from cancel_for_combat_or_ui(), which other systems may call.
const GatheringActor := preload("res://scripts/gathering_motion/gathering_actor.gd")
const Interaction := preload("res://scripts/campaign/interaction.gd")
const CATALOG_JSON := "res://data/homestead/starter_resources.json"
const EQUIPMENT_JSON := "res://data/homestead/gathering_equipment.json"
const SKILLS_JSON := "res://data/campaign/catalog/general_skills.json"
const STATE_FILE := "homestead_gathering.json"
const COOLDOWN_PREFIX := "homestead:"
const SKILL_NAMES := {"SK08": "Woodcutting", "SK03": "Mining"}
var host
var actor
var catalog: Dictionary
var nodes: Array=[]
## Items paid by this module this session (diagnostics; the real store is Inventory).
var paid={}
var xp={"SK03":0,"SK08":0}
var levels={"SK03":1,"SK08":1}
var curve: Array=[]
var equipment: Dictionary
var owned_tools={}
var equipped_tools={}
## Families the player set on purpose (an emptied slot is never auto-filled again).
var belt_set={}
var active_tool_instance=""
var require_release=false
var tool_panel: PanelContainer
var tool_button: Button
var tool_selectors={}
var active=""
var progress=0.0
var start_position=Vector3.ZERO
## "" = the profile folder (or user:// outside an adventure); tests point it at a scratch file.
var save_path=""
var depleted={}
var message=""
var selected={}
var in_combat=false
var last_grant: Dictionary={}
var _hint_shown=false
var _cast_shown=false
var _cast_key=""
var _cast_progress=0.0
var _just_completed=false
## Checkpoint 28 assisted approach ("auto check that tree"): holding Use beside a selected node walks the
## player the last short distance into tool reach and faces the real work face. It never starts or grants
## work by itself; the normal finite hold still owns the reward (chapter 60: no automatic gathering).
var last_block=""
var assist_enabled=true
const ASSIST_MAX_DISTANCE=2.2
const ASSIST_SETTLE_MAX_MS=1200

func setup(scene) -> void:
	host=scene;catalog=JSON.parse_string(FileAccess.get_file_as_string(CATALOG_JSON))
	equipment=JSON.parse_string(FileAccess.get_file_as_string(EQUIPMENT_JSON))
	_load_curve()
	add_to_group(&"use_priority")
	if not InputMap.has_action("use"):
		InputMap.add_action("use");var event=InputEventKey.new();event.physical_keycode=KEY_E;InputMap.action_add_event("use",event)
	actor=GatheringActor.new();actor.name="GatheringActor";add_child(actor)
	if host.player:actor.setup(host.player,host)
	for entry in catalog.nodes:
		var contract=catalog.contracts[entry.item]
		var holder=Node3D.new();holder.name=entry.id;host.world.add_child(holder)
		var p=Vector2(entry.xz[0],entry.xz[1]);holder.position=Vector3(p.x,host.height_at(p.x,p.y),p.y)
		var node={"id":entry.id,"item":entry.item,"contract":contract,"root":holder,"xz":p,"point":holder.global_position+Vector3.UP,"entry":entry}
		if entry.item=="M_WOODCUTTING_01":_tree(node)
		else:_ore(node)
		nodes.append(node)
	reload_state()
	var layer=CanvasLayer.new();layer.name="HomesteadToolBelt";add_child(layer)
	_tool_ui(layer)
	var inv=_inventory()
	if inv and inv.has_signal("inventory_changed"):inv.inventory_changed.connect(func(_uid): _refresh_owned())
	var camp=_campaign()
	if camp and camp.has_signal("profile_entered"):camp.profile_entered.connect(func(_p): reload_state())
	if camp and camp.has_signal("profile_left"):camp.profile_left.connect(func(_p): reload_state())
	# Additional nonharvest growth forms belong to the same native species.
	for entry in [[-15,18,2,1.35],[24,36,3,1.6],[51,29,2,1.75],[65,59,3,1.4],[-18,-13,3,1.6]]:
		var tree=load("res://assets/homestead/adapted/thaelun_young_%02d.glb"%entry[2]).instantiate()
		host.world.add_child(tree);tree.name="ProtectedMaturingThaelun";tree.position=Vector3(entry[0],host.height_at(entry[0],entry[1])-.05,entry[1]);tree.scale=Vector3.ONE*entry[3];tree.rotation.y=float(entry[0])*.23
		_tree_materials(tree)
		var body=StaticBody3D.new();tree.add_child(body);var col=CollisionShape3D.new();var cylinder=CylinderShape3D.new();cylinder.height=3; cylinder.radius=.24;col.shape=cylinder;col.position.y=1.5;body.add_child(col)

func _tree_materials(tree) -> void:
	for mi in tree.find_children("*","MeshInstance3D",true,false):
		var mat=ShaderMaterial.new()
		if "Bark" in mi.name:
			mat.shader=load("res://shaders/homestead/native_bark.gdshader")
			mat.set_shader_parameter("bark_detail",load("res://assets/homestead/materials/bark_brown_02/bark_brown_02_diff_2k.jpg"))
			mat.set_shader_parameter("bark_surface",load("res://assets/homestead/materials/bark_brown_02/bark_brown_02_arm_2k.jpg"))
		else:
			mat.shader=load("res://shaders/homestead/native_leaf.gdshader");mat.set_shader_parameter("leaf_colour",Color(.10,.34,.16));mat.set_shader_parameter("edge_colour",Color(.28,.48,.21));mat.set_shader_parameter("leaf_roughness",.68);mat.set_shader_parameter("vertex_tint_strength",1.0)
		mi.material_override=mat;mi.visibility_range_end=150

func _tree(node) -> void:
	var e=node.entry;var tree=load("res://assets/homestead/adapted/thaelun_young_%02d.glb"%int(e.variant)).instantiate()
	node.root.add_child(tree);tree.scale=Vector3.ONE*float(e.scale);tree.rotation.y=float(e.yaw);_tree_materials(tree);node.growth=tree
	# Checkpoint 28: the young trunks lean and taper, so the visible bark is not centred on the node origin.
	# Measure the real bark cross-sections and put the work face, collision, band and stump on the trunk itself.
	_measure_trunk(node)
	var base=node.trunk[.14];var mid=node.trunk[.6];var ring=node.trunk[.85]
	var stump=MeshInstance3D.new();var mesh=CylinderMesh.new();mesh.top_radius=maxf(.08,base.radius*.82);mesh.bottom_radius=maxf(.1,base.radius*1.05);mesh.height=.28;stump.mesh=mesh;stump.position=Vector3(base.center.x,.14,base.center.z);stump.material_override=host.wood;node.root.add_child(stump);node.stump=stump
	var body=StaticBody3D.new();node.root.add_child(body);var col=CollisionShape3D.new();var shape=CylinderShape3D.new();shape.radius=mid.radius+.01;shape.height=2.3;col.shape=shape;col.position=Vector3(mid.center.x,1.15,mid.center.z);body.add_child(col);node.body=body;node.collision=col
	# Small physical marker, rather than a glowing resource outline. It hugs the bark instead of floating around the origin.
	var band=MeshInstance3D.new();var torus=TorusMesh.new();torus.inner_radius=ring.radius-.004;torus.outer_radius=ring.radius+.03;torus.rings=20;torus.ring_segments=6;band.mesh=torus;band.position=Vector3(ring.center.x,.85,ring.center.z);band.material_override=host.bronze;node.root.add_child(band);node.marker=band
	node.point=node.root.global_position+Vector3(node.trunk[STRIKE_HEIGHT].center.x,1.0,node.trunk[STRIKE_HEIGHT].center.z)

## Strike height above the node's ground point; the checkpoint-24..27 working face used the same height.
const STRIKE_HEIGHT=1.15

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
	var e=node.entry;var rock=load("res://assets/homestead/adapted/moss_boulder_%02d.glb"%int(e.variant)).instantiate()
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
	var material=ShaderMaterial.new();material.shader=load("res://shaders/homestead/veyrite_seam.gdshader");seam.material_override=material
	var hit=_rock_hit(surfaces,0,0)
	if not hit.is_empty():node.point=node.root.global_position+hit.position+Vector3.UP*.05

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
		node.collision.shape.height=.28 if value else 2.3;node.collision.position.y=.14 if value else 1.15
		if node.has("trunk"):
			var c=node.trunk[.14 if value else .6];node.collision.position.x=c.center.x;node.collision.position.z=c.center.z
			node.collision.shape.radius=(node.trunk[.14].radius*1.05 if value else c.radius+.01)

# --- tool belt ---------------------------------------------------------------------------------------------------

func _tool_ui(layer: CanvasLayer) -> void:
	tool_button=Button.new();tool_button.text="Tool belt";tool_button.position=Vector2(22,248);tool_button.visible=false;layer.add_child(tool_button)
	tool_button.pressed.connect(_toggle_tools)
	tool_panel=PanelContainer.new();tool_panel.position=Vector2(22,290);tool_panel.custom_minimum_size=Vector2(440,0);tool_panel.visible=false;layer.add_child(tool_panel)
	var style=StyleBoxFlat.new();style.bg_color=Color(.035,.07,.055,.97);style.content_margin_left=16;style.content_margin_right=16;style.content_margin_top=12;style.content_margin_bottom=12;style.corner_radius_top_left=7;style.corner_radius_top_right=7;style.corner_radius_bottom_left=7;style.corner_radius_bottom_right=7;tool_panel.add_theme_stylebox_override("panel",style)
	var column=VBoxContainer.new();column.name="Column";column.add_theme_constant_override("separation",9);tool_panel.add_child(column)
	var title=Label.new();title.text="Profession tool belt";column.add_child(title)
	for family in equipment.slots:
		var row=HBoxContainer.new();column.add_child(row)
		var name_label=Label.new();name_label.text=equipment.slots[family].label;name_label.custom_minimum_size.x=150;row.add_child(name_label)
		var picker=OptionButton.new();picker.custom_minimum_size.x=260;row.add_child(picker)
		picker.item_selected.connect(_pick_tool.bind(family,picker));tool_selectors[family]=picker
	var hint=Label.new();hint.text="The resource uses the tool equipped for its family.\nCombat weapon and ability slots stay unchanged.";column.add_child(hint)
	var close=Button.new();close.text="Close tool belt";close.pressed.connect(_toggle_tools);column.add_child(close)
	_refresh_tools()

func _refresh_tools() -> void:
	for family in tool_selectors:
		var picker=tool_selectors[family];picker.clear();picker.add_item("[Empty]");picker.set_item_metadata(0,"")
		for instance in owned_tools:
			var definition=equipment.definitions.get(owned_tools[instance],{})
			if _family(definition)==family:
				picker.add_item(definition.name);picker.set_item_metadata(picker.item_count-1,instance)
		picker.select(0)
		for i in range(1,picker.item_count):
			if picker.get_item_metadata(i)==equipped_tools.get(family,""):picker.select(i);break

func _toggle_tools() -> void:
	tool_panel.visible=not tool_panel.visible;cancel_for_combat_or_ui()

func _pick_tool(index: int,family: String,picker: OptionButton) -> void:
	set_equipped_tool(family,picker.get_item_metadata(index));_refresh_tools()

func _family(definition: Dictionary) -> String:
	var parts=str(definition.get("id","")).split("_",false,2)
	return parts[2] if parts.size()==3 else ""

## Owned tools = tool items in the active character's bag (instance id = item id). An equipped tool that left the bag
## is unequipped; a never-set empty slot takes the lowest-band owned tool of its family.
func _refresh_owned() -> void:
	var owned={}
	var inv=_inventory()
	if inv:
		for e in inv.call("bag"):
			var id=str(e.get("id",""))
			if equipment.definitions.has(id) and not _family(equipment.definitions[id]).is_empty():owned[id]=id
	owned_tools=owned
	for family in equipment.slots:
		var cur=str(equipped_tools.get(family,""))
		if not cur.is_empty() and not owned_tools.has(cur):equipped_tools[family]=""
		if str(equipped_tools.get(family,"")).is_empty() and not belt_set.get(family,false):
			var best="";var best_band=1000
			for inst in owned_tools:
				var d=equipment.definitions[owned_tools[inst]]
				if _family(d)==family and int(d.material_band)<best_band:best=inst;best_band=int(d.material_band)
			if not best.is_empty():equipped_tools[family]=best
	if tool_panel:_refresh_tools()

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
	equipped_tools[family]=instance;belt_set[family]=true;cancel_for_combat_or_ui();_save_state();return true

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

# --- state: inventory, XP, depletion -------------------------------------------------------------------------------

func _inventory() -> Node:
	return get_node_or_null(^"/root/Inventory")

func _campaign() -> Node:
	return get_node_or_null(^"/root/Campaign")

func campaign_active() -> bool:
	var camp=_campaign()
	return camp!=null and bool(camp.call("is_active"))

func state_path() -> String:
	if not save_path.is_empty():return save_path
	var camp=_campaign()
	if campaign_active():return str(camp.call("profile_dir","")).path_join(STATE_FILE)
	return "user://"+STATE_FILE

func _load_curve() -> void:
	curve=[]
	if not FileAccess.file_exists(SKILLS_JSON):return
	var d=JSON.parse_string(FileAccess.get_file_as_string(SKILLS_JSON))
	if d is Dictionary:
		for lv in (d.get("curve",{}) as Dictionary).get("levels",[]):curve.append(int(lv.cumulative_xp))

func level_for_xp(amount: int) -> int:
	var lv=1
	for i in curve.size():
		if amount>=curve[i]:lv=i+1
	return maxi(lv,1)

func _skill_xp(skill: String) -> int:
	var camp=_campaign()
	if campaign_active() and camp.has_method("general_skill"):return int((camp.call("general_skill",skill) as Dictionary).get("xp",0))
	return int(xp.get(skill,0))

## B9: inside an adventure the XP shown here mirrors the Campaign general skills (never written back to Campaign).
func _mirror_campaign_xp() -> void:
	if not campaign_active():return
	for skill in ["SK03","SK08"]:xp[skill]=_skill_xp(skill)

func _refresh_levels() -> void:
	for skill in ["SK03","SK08"]:levels[skill]=level_for_xp(_skill_xp(skill))

## The depletion clock: Campaign state inside an adventure (cooldown_ready_utc_ms), this module's file outside.
func _set_depleted_state(node,now,value: bool) -> void:
	if value:depleted[node.id]=now
	else:depleted.erase(node.id)
	_set_depleted(node,value)
	var camp=_campaign()
	if campaign_active():
		var ready_ms=null if not value else int((float(now)+float(node.contract.renewal_seconds))*1000.0)
		camp.call("submit_now","homestead-%s-%s-%d"%["deplete" if value else "renew",node.id,int(float(now)*1000.0)],{"type":"set","section":"cooldown_ready_utc_ms","key":COOLDOWN_PREFIX+node.id,"value":ready_ms,"save":false})

func reload_state() -> void:
	xp={"SK03":0,"SK08":0};depleted={};equipped_tools={};belt_set={}
	var path=state_path()
	if FileAccess.file_exists(path):
		var data=JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary and int(data.get("schema",0))==3:
			xp=data.get("xp",xp);equipped_tools=data.get("equipped_tools",{});belt_set=data.get("belt_set",{})
			if not campaign_active():depleted=data.get("depleted",{})
	var camp=_campaign()
	if campaign_active():
		var cd: Dictionary=(camp.get("state") as Dictionary).get("cooldown_ready_utc_ms",{})
		for node in nodes:
			var key=COOLDOWN_PREFIX+node.id
			if cd.has(key):depleted[node.id]=float(cd[key])/1000.0-float(node.contract.renewal_seconds)
	for node in nodes:_set_depleted(node,depleted.has(node.id))
	_mirror_campaign_xp()
	_refresh_levels();_refresh_owned()

func _save_state() -> void:
	var path=state_path()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var temporary=path+".tmp"
	var file=FileAccess.open(temporary,FileAccess.WRITE)
	if not file:message="Cannot save gathering state.";return
	var data={"schema":3,"xp":xp,"equipped_tools":equipped_tools,"belt_set":belt_set}
	if not campaign_active():data["depleted"]=depleted
	file.store_string(JSON.stringify(data,"\t"));file.close()
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary),ProjectSettings.globalize_path(path))!=OK:message="Cannot commit gathering save; prior snapshot retained."

## One finite yield: items into Inventory (through the Campaign authority inside an adventure: one receipt per
## depletion, so a repeat never pays twice), XP to the general skill. Returns the items actually added.
func _pay(node: Dictionary,now: float) -> int:
	var c=node.contract;var count=int(c.yield_count);var item=str(node.item)
	var added=0
	var camp=_campaign()
	if campaign_active():
		var receipt="HOMESTEAD:%s:%d"%[node.id,int(float(now)*1000.0)]
		last_grant=camp.call("submit_now","homestead-yield-"+receipt,{"type":"grant","receipt":receipt,"items":[{"id":item,"count":count}]})
		for it in last_grant.get("items",[]):
			if str(it.get("id",""))==item:added+=int(it.get("count",0))
		# build-1-40 C0: homestead yields count for gather objectives too (same event shape as profession_actions)
		var qr: Node = get_node_or_null(^"/root/QuestRunner")
		if qr and added > 0:
			qr.call("notify", "gather", {"item": item, "count": added, "event_id": receipt + ":" + item})
	else:
		var inv=_inventory()
		if inv:added=int(inv.call("add",item,count))
	paid[item]=int(paid.get(item,0))+added
	_add_xp(str(c.gathering_skill),int(c.xp),node,now)
	return added

## B9: inside an adventure the XP goes to Campaign.add_general_skill_xp (one receipt per yield) and is only mirrored here.
func _add_xp(skill: String,amount: int,node: Dictionary,now: float) -> void:
	var camp=_campaign()
	if campaign_active() and camp.has_method("add_general_skill_xp"):
		camp.call("add_general_skill_xp",skill,amount,"HOMESTEAD:%s:%d:xp"%[node.id,int(float(now)*1000.0)])
		_mirror_campaign_xp()
	else:
		xp[skill]=int(xp.get(skill,0))+amount
	_refresh_levels()

func _reset_action() -> void:
	active="";progress=0;active_tool_instance=""
	if actor and actor.gathering_visual:actor.gathering_visual.stop()

func cancel_for_combat_or_ui() -> void:
	_reset_action();require_release=true

# --- the work rules (world positions) --------------------------------------------------------------------------

func _working_surface(node: Dictionary,position: Vector3) -> Dictionary:
	# Selection remains 2.8m; finite work requires a surface within real tool reach.
	if node.is_empty():return {}
	var root=node.root.global_position
	if node.item=="M_WOODCUTTING_01":
		if not node.has("trunk"):
			var normal=position-root;normal.y=0;normal=normal.normalized()
			return {"position":root+normal*.23+Vector3.UP*1.15,"normal":normal}
		# Checkpoint 28: the face is the real bark point on the line from the player to the trunk axis at strike height.
		var section=_strike_section(node,position)
		var axis=root+section.center
		var n=position-axis;n.y=0
		if n.length()<.001:n=Vector3.FORWARD
		n=n.normalized()
		var hit=_bark_hit(node.bark_faces,section.center+n*1.2,-n,1.2)
		var local=hit.position if not hit.is_empty() else section.center+n*section.radius
		return {"position":root+local,"normal":n,"axis":axis}
	var from=position+Vector3.UP*1.1
	var query=PhysicsRayQueryParameters3D.create(from,node.point-Vector3.UP*.12)
	query.exclude=[actor.get_rid()]
	var hit=host.world.get_world_3d().direct_space_state.intersect_ray(query)
	return {"position":hit.position,"normal":hit.normal} if not hit.is_empty() and hit.collider==node.body else {}

## Checkpoint 28 slope fix: on sloped ground you chop the trunk at your own waist height, not a fixed
## height above the tree's root. Flat ground (within 10cm) keeps the exact STRIKE_HEIGHT face.
func _strike_section(node: Dictionary,position: Vector3) -> Dictionary:
	var dy=position.y-node.root.global_position.y
	if absf(dy)<.1:return node.trunk[STRIKE_HEIGHT]
	var h=snappedf(clampf(STRIKE_HEIGHT+dy,.6,1.6),.05)
	if not node.trunk.has(h):node.trunk[h]=_trunk_section(node.bark_faces,h)
	return node.trunk[h]

func _within_work_reach(surface: Dictionary,position: Vector3) -> bool:
	return not surface.is_empty() and (position+Vector3.UP*1.1).distance_to(surface.position)<=.95

func work_seconds(node: Dictionary,implement: Dictionary) -> float:
	return float(node.contract.seconds)*(1.0-minf(.30,maxi(0,int(implement.band)-1)*.02))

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
	if depleted.has(node.id) or position.distance_to(node.root.global_position)>2.8 or implement.is_empty() or int(implement.band)<int(c.tool_rule.minimum_band) or int(levels[c.gathering_skill])<int(c.minimum_skill_level):
		if not active.is_empty():require_release=true
		_reset_action();return false
	var surface=_working_surface(node,position)
	if not _within_work_reach(surface,position):
		if not active.is_empty():require_release=true
		elif not surface.is_empty():last_block="reach"
		_reset_action();return false
	# While the assisted step-in is still settling, wait for it before pinning the start position.
	# The wait is bounded here, not only by the actor's timeout: a paused player must never stall work.
	if active.is_empty() and actor and actor.assist_active:
		if Time.get_ticks_msec()-int(actor.assist_started_ms)<=ASSIST_SETTLE_MAX_MS:last_block="settling";return false
		actor.assist_cancel()
	if active.is_empty():active=node.id;start_position=position;progress=0;active_tool_instance=implement.instance
	if active!=node.id or active_tool_instance!=implement.instance or position.distance_to(start_position)>.3:
		cancel_for_combat_or_ui();return false
	progress+=delta
	if actor and actor.gathering_visual:actor.gathering_visual.update_work(delta,node,implement,surface)
	if progress<work_seconds(node,implement):return false
	_set_depleted_state(node,now,true)   # before the grant, so the grant's critical save carries the clock too
	var added=_pay(node,now)
	cancel_for_combat_or_ui();_save_state()
	message="Collected %d %s · +%d %s XP"%[added,catalog.names[node.item].name,c.xp,SKILL_NAMES.get(str(c.gathering_skill),"")]
	if added<int(c.yield_count):message+=" (bags full: %d waiting)"%(int(c.yield_count)-added)
	_flash(message);_just_completed=true
	return true

## Chopping stance distances (feet to the work face, horizontal). Checkpoint 32 "natural" wrist: the axe stance is
## 0.56 m (the 0.95 m reach rule still applies). Only nudges when outside the comfortable band.
var ASSIST_STANCE={"M_WOODCUTTING_01":.56}
const ASSIST_STANCE_DEFAULT=.72
func assist_stance_for(node: Dictionary) -> float:return float(ASSIST_STANCE.get(node.item,ASSIST_STANCE_DEFAULT))
var assist_tried_id=""
func _assist(node: Dictionary,held: bool,position: Vector3) -> void:
	if not actor:return
	if not held:assist_tried_id=""
	if not held or not assist_enabled or in_combat or require_release or node.is_empty() or not active.is_empty():
		if actor.assist_active and (not held or node.is_empty()):actor.assist_cancel()
		return
	if node.id==assist_tried_id:return # one step-in per press, so a blocked stance can never loop
	if actor.assist_active or position.distance_to(node.root.global_position)>ASSIST_MAX_DISTANCE:return
	var surface=_working_surface(node,position)
	if surface.is_empty():return
	var d=position-surface.position;d.y=0
	if d.length()<.05:return
	var ideal=assist_stance_for(node)
	if absf(d.length()-ideal)<=.08 and _within_work_reach(surface,position):return
	var stand=surface.position+d.normalized()*ideal;stand.y=position.y
	assist_tried_id=node.id;actor.assist_to(stand,surface.position)

func _renew(now: float,position: Vector3) -> void:
	if in_combat:return
	for node in nodes:
		if depleted.has(node.id) and now-float(depleted[node.id])>=float(node.contract.renewal_seconds) and position.distance_to(node.root.global_position)>20:
			_set_depleted_state(node,now,false);_save_state()

func _line_clear(node) -> bool:
	var query=PhysicsRayQueryParameters3D.create(actor.global_position+Vector3.UP*1.1,node.point)
	query.exclude=[actor.get_rid()]
	var hit=host.world.get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.collider==node.body

## The single 'use' owner (scripts/campaign/interaction.gd) asks this first: true = E belongs to homestead gathering
## (a node is selected), so the game's own gathering / usable search must not also act on the press.
## Only an actionable node claims it (work in progress, or a live node the equipped tool and skill level can work), so a
## depleted node or an ore seam without a pick never swallows another 'usable' interaction; the hint still shows why.
func claims_use() -> bool:
	if selected.is_empty():return false
	return not active.is_empty() or actionable(selected)

## True when holding Use on `node` can start work now (not depleted, a fitting tool equipped, skill and band met).
func actionable(node: Dictionary) -> bool:
	if node.is_empty() or depleted.has(node.id):return false
	var implement=_tool_for(node)
	if implement.is_empty():return false
	var c=node.contract
	return int(levels[c.gathering_skill])>=int(c.minimum_skill_level) and int(implement.band)>=int(c.tool_rule.minimum_band)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		# Combat and ability requests cancel gathering; they never change profession equipment.
		for action in ["attack","special","skill_1","skill_2","skill_3","skill_4","skill_5","skill_6","skill_7","skill_8","skill_9","skill_10","hud_slot_11","hud_slot_12"]:
			if InputMap.has_action(action) and event.is_action_pressed(action):cancel_for_combat_or_ui();return

func _process(delta: float) -> void:
	if not host or host.capture_mode or host.verify_mode or not actor or actor.player==null:return
	actor.refresh()
	var now=Time.get_unix_time_from_system();var position=actor.global_position
	_renew(now,position);selected={};var closest=2.8
	for node in nodes:
		var distance=position.distance_to(node.root.global_position)
		if distance<closest and _line_clear(node):selected=node;closest=distance
	var held=Input.is_action_pressed("use",true) and bool(actor.player.get("controls_enabled"))
	_assist(selected,held,position)
	var focus=get_viewport().gui_get_focus_owner()
	if tool_panel.visible or focus is LineEdit or focus is TextEdit:cancel_for_combat_or_ui()
	else:_step(selected,held,delta,now,position)
	_update_hud(held,position)

func _update_hud(held: bool,position: Vector3) -> void:
	tool_button.visible=not selected.is_empty() or tool_panel.visible
	var prompt=""
	if not selected.is_empty():
		var c=selected.contract;prompt=catalog.names[selected.item].name
		if depleted.has(selected.id):prompt+=" · depleted (5-minute renewal, away from site)"
		else:
			var implement=_tool_for(selected)
			if implement.is_empty():prompt+=" · equip an owned %s on the Tool belt"%str(c.tool_rule.required_family).to_lower()
			elif int(levels[c.gathering_skill])<int(c.minimum_skill_level):prompt+=" · requires skill level %d (current %d)"%[c.minimum_skill_level,levels[c.gathering_skill]]
			elif int(implement.band)<int(c.tool_rule.minimum_band):prompt+=" · requires tool band %d"%c.tool_rule.minimum_band
			elif not _within_work_reach(_working_surface(selected,position),position):prompt+=" · step closer (hold %s)"%_use_label()
			else:prompt+=" · %s · hold %s"%[implement.definition.name,_use_label()]
		if require_release and held:prompt+=" · release Use before starting again"
	var hud=_hud()
	# build-1-40 C0: a campaign interactable in E focus outranks gathering (Interaction priority 50 > 0), so its hint wins
	var pl: Node3D = actor.player as Node3D if actor and actor.player is Node3D else null
	var yield_hint: bool = not prompt.is_empty() and pl != null and Interaction.focus(pl) != null
	if hud:
		if yield_hint:_hint_shown=false
		elif not prompt.is_empty():hud.call("set_hint",prompt);_hint_shown=true
		elif _hint_shown:hud.call("set_hint","");_hint_shown=false
	var ui=get_node_or_null(^"/root/UiState")
	if ui:
		if not active.is_empty() and not selected.is_empty():
			var implement=_tool_for(selected)
			if not implement.is_empty():
				# Padded so the HUD clock never "lands" this as a spell: this module ends it.
				# Started once per work cycle (the HUD clock runs it); restarted only for a new node/tool or a reset cycle.
				var key=str(selected.id)+"|"+str(implement.instance)
				if not _cast_shown or key!=_cast_key or progress+.001<_cast_progress:
					var verb="Chopping " if selected.item=="M_WOODCUTTING_01" else "Mining "
					ui.call("start_cast","player",verb+str(catalog.names[selected.item].name),work_seconds(selected,implement)+.25,progress);_cast_shown=true;_cast_key=key
				_cast_progress=progress
		elif _cast_shown:
			ui.call("end_cast","player",_just_completed);_cast_shown=false;_cast_key="";_cast_progress=0.0
	_just_completed=false

func _hud() -> Node:
	var scene=get_tree().current_scene
	return scene.get("hud") as Node if scene else null

func _flash(text: String) -> void:
	var hud=_hud()
	if hud and hud.has_method("flash"):hud.call("flash",text,3.0)
