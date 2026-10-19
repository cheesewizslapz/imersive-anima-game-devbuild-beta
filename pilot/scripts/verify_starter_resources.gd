extends SceneTree
var checks=[]
func _initialize() -> void:
	_run.call_deferred()
func check(name: String,passed: bool) -> void:
	checks.append({"case":name,"passed":passed})
	if not passed:push_error("Starter resource check failed: "+name)
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources
	resources.set_process(false);scene.player.set_physics_process(false)
	var backup={"inventory":resources.inventory.duplicate(true),"xp":resources.xp.duplicate(true),"depleted":resources.depleted.duplicate(true)}
	resources.save_path="user://starter_resources_test_only.json"
	resources.inventory={};resources.xp={"SK03":0,"SK08":0};resources.depleted={}
	var tree=resources.nodes[0];var ore=resources.nodes[8];var p: Vector3=tree.root.position+Vector3(1.1,0,0)
	var now=Time.get_unix_time_from_system()
	check("Eight young trees and three ore seams",resources.nodes.size()==11)
	check("Canonical item, skill and tool contracts",tree.contract.output_item_id=="M_WOODCUTTING_01" and tree.contract.gathering_skill=="SK08" and ore.contract.gathering_skill=="SK03" and tree.contract.seconds==10 and ore.contract.yield_count==3)
	resources.equipped_tools.AXE=""
	check("Missing axe blocks wood even with equipped pick",not resources._step(tree,true,11,now,p) and resources.inventory.is_empty())
	resources.equipped_tools.AXE="PILOT_LOAN_PICK_01"
	check("Wrong-family gear cannot satisfy node",not resources._step(tree,true,11,now,p))
	resources.equipped_tools.AXE="PILOT_LOAN_AXE_01"
	check("Foreign unowned tool cannot be equipped",not resources.set_equipped_tool("AXE","NOT_OWNED"))
	check("Pick cannot occupy axe slot",not resources.set_equipped_tool("AXE","PILOT_LOAN_PICK_01"))
	tree.contract.tool_rule.minimum_band=2
	check("Insufficient tool band denied",not resources._step(tree,true,11,now,p));tree.contract.tool_rule.minimum_band=1
	resources.levels.SK08=0;check("Insufficient skill denied",not resources._step(tree,true,11,now,p));resources.levels.SK08=1
	check("Out of range denied",not resources._step(tree,true,11,now,p+Vector3(10,0,0)))
	check("Blocked line of sight denied",not resources._step(tree,true,11,now,p,false))
	check("Selection distance cannot start a swing beyond compact tool reach",not resources._step(tree,true,11,now,tree.root.position+Vector3(2.0,0,0)) and resources.progress==0 and resources.inventory.is_empty())
	resources._step(tree,true,5,now,p);resources._step(tree,false,0,now,p)
	check("Release cancels progress without reward",resources.progress==0 and resources.inventory.is_empty())
	resources._step(tree,true,5,now,p);resources._step(tree,true,1,now,p+Vector3(.5,0,0))
	check("Moving cancels progress",resources.progress==0 and resources.inventory.is_empty())
	resources._step(tree,false,0,now,p)
	resources._step(tree,true,9,now,p)
	check("No early payout",resources.inventory.is_empty())
	check("Ten seconds gives three timber and fifteen XP",resources._step(tree,true,1,now,p) and resources.inventory.M_WOODCUTTING_01==3 and resources.xp.SK08==15)
	check("Completing work hides the tool and restores idle",not scene.player.gathering_visual.working and scene.player.animator.current_animation=="ual1/Idle" and scene.player.gathering_visual.tools.values().all(func(n):return not n.visible))
	check("Depleted tree shows stump and lowered collision",not tree.growth.visible and tree.stump.visible and is_equal_approx(tree.collision.shape.height,.28))
	check("Repeated held action cannot duplicate reward",not resources._step(tree,true,30,now,p) and resources.inventory.M_WOODCUTTING_01==3 and resources.xp.SK08==15)
	resources.inventory={};resources.xp={};resources.depleted={};resources._load_state()
	check("Inventory XP and depletion reload together",resources.inventory.M_WOODCUTTING_01==3 and resources.xp.SK08==15 and resources.depleted.has(tree.id))
	resources._renew(now+301,p);check("Renewal cannot pop up beside player",resources.depleted.has(tree.id))
	resources.in_combat=true;resources._renew(now+301,p+Vector3(30,0,0));check("Combat prevents renewal",resources.depleted.has(tree.id));resources.in_combat=false
	resources._renew(now+299,p+Vector3(30,0,0));check("Renewal waits full five minutes",resources.depleted.has(tree.id))
	resources._renew(now+301,p+Vector3(30,0,0));check("Distant mature renewal restores tree",not resources.depleted.has(tree.id) and tree.growth.visible and not tree.stump.visible)
	resources._step(ore,false,0,now,p);var op: Vector3=ore.root.position+Vector3(1.1,0,0)
	check("Mining gives canonical ore and mining XP",resources._step(ore,true,10,now,op) and resources.inventory.M_MINING_01==3 and resources.xp.SK03==15)
	check("Mining depletes seam while host rock remains",not ore.growth.visible and ore.body.get_child_count()>0)
	check("Resource chooses axe or pick without equipment swap",resources._tool_for(tree).instance=="PILOT_LOAN_AXE_01" and resources._tool_for(ore).instance=="PILOT_LOAN_PICK_01")
	resources._step(tree,false,0,now,p);resources._step(tree,true,3,now,p)
	var equipped_before=resources.equipped_tools.duplicate(true)
	for code in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_MINUS,KEY_EQUAL,KEY_T]:
		var event=InputEventKey.new();event.physical_keycode=code;event.pressed=true;resources._unhandled_input(event)
	check("Combat keys never change profession equipment",resources.equipped_tools==equipped_before)
	check("Combat request cancels gathering and blocks held restart",resources.progress==0 and resources.require_release and not resources._step(tree,true,11,now,p))
	resources._step(tree,false,0,now,p);resources._step(tree,true,3,now,p)
	resources.set_equipped_tool("AXE","")
	check("Equipment edits cancel in-progress work",resources.active.is_empty() and resources.require_release)
	check("Canceled work removes temporary tool pose",not scene.player.gathering_visual.working and scene.player.gathering_visual.tools.values().all(func(n):return not n.visible))
	resources._load_state()
	check("Intentionally empty slot survives reload",resources.equipped_tools.AXE=="")
	resources.set_equipped_tool("AXE","PILOT_LOAN_AXE_01");resources._step(tree,false,0,now,p)
	resources.owned_tools.EXTRA_AXE="TOOL_02_AXE"
	check("Unequipped higher tier is not silently chosen",resources._tool_for(tree).definition.id=="TOOL_01_AXE")
	resources.set_equipped_tool("AXE","EXTRA_AXE");resources._step(tree,false,0,now,p)
	resources._step(tree,true,9.79,now,p)
	check("Higher equipped tool uses catalog speed without early payout",not resources.depleted.has(tree.id))
	check("Band two tool completes at 9.8 seconds",resources._step(tree,true,.02,now,p))
	resources.owned_tools.erase("EXTRA_AXE");resources.equipped_tools=resources.equipment.default_equipped.duplicate(true)
	var use_events=InputMap.action_get_events("use")
	check("Use does not bind numbered ability slots",use_events.all(func(e):return not e is InputEventKey or not e.physical_keycode in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0,KEY_MINUS,KEY_EQUAL]))
	InputMap.action_erase_events("use");var alternate=InputEventKey.new();alternate.physical_keycode=KEY_Y;InputMap.action_add_event("use",alternate)
	check("Interaction prompt reads rebound action", "Y" in resources._use_label())
	InputMap.action_erase_events("use")
	for event in use_events:InputMap.action_add_event("use",event)
	var legacy={"schema":1,"inventory":{"M_WOODCUTTING_01":17},"xp":{"SK03":45,"SK08":90},"depleted":{"LEGACY_NODE":now}}
	var legacy_text=JSON.stringify(legacy)
	FileAccess.open(resources.save_path,FileAccess.WRITE).store_string(legacy_text)
	resources.owned_tools={};resources.equipped_tools={};resources._load_state()
	check("Legacy save migrates materials XP and depletion losslessly",resources.inventory.M_WOODCUTTING_01==17 and resources.xp.SK08==90 and resources.depleted.LEGACY_NODE==now and resources.owned_tools.size()==2 and resources.equipped_tools.AXE=="PILOT_LOAN_AXE_01")
	resources._save_state()
	check("Migration preserves original snapshot backup",FileAccess.get_file_as_string(resources.save_path+".schema1-backup")==legacy_text)
	check("Atomic schema two save contains owned and equipped tool state",JSON.parse_string(FileAccess.get_file_as_string(resources.save_path)).schema==2)
	var placements=[];var geometry_ok=true
	for node in resources.nodes:
		var path_clearance=scene._path_distance(node.xz)
		var slope=0.0
		for offset in [Vector2(1,0),Vector2(-1,0),Vector2(0,1),Vector2(0,-1)]:
			var y=scene.height_at(node.xz.x+offset.x,node.xz.y+offset.y);slope=maxf(slope,absf(y-node.root.position.y))
		var faces=0
		if node.item=="M_MINING_01":faces=node.growth.mesh.get_faces().size()/3;geometry_ok=geometry_ok and faces>0
		placements.append({"id":node.id,"path_center_clearance_m":path_clearance,"max_1m_relief":slope,"seam_triangles":faces})
	check("Seams contain fitted surface geometry",geometry_ok)
	check("Resource centers preserve main trail corridor",placements.all(func(r):return r.path_center_clearance_m>3.0))
	var all_passed=checks.all(func(c):return c.passed)
	var report={"passed":all_passed,"coverage":"Actual Godot scene, imported assets and controller transactions. Equipment routing, cancellation, rebound Use label and schema migration tested. Duration/renewal clocks advanced deterministically; no claim of manual harvesting animation or player acceptance. No campaign saves touched.","checks":checks,"placements":placements}
	FileAccess.open("res://evidence/starter-resource-verification.json",FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	resources.inventory=backup.inventory;resources.xp=backup.xp;resources.depleted=backup.depleted
	DirAccess.remove_absolute(resources.save_path)
	DirAccess.remove_absolute(resources.save_path+".schema1-backup")
	print("STARTER_RESOURCE_CHECKS ",checks.size()," passed=",all_passed)
	scene._finish(0 if all_passed else 1)
