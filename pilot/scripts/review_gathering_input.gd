extends SceneTree
class CombatKeyProbe extends Node:
	var seen={}
	func _unhandled_key_input(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed and event.physical_keycode in [KEY_1,KEY_2]:seen[str(event.physical_keycode)]=int(seen.get(str(event.physical_keycode),0))+1

func _initialize() -> void:
	_run.call_deferred()
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed;Input.parse_input_event(event)
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources;resources.set_process(false);scene.player.set_physics_process(false)
	# Player is pinned (physics off) for repeatable routing/payout checks, so it cannot take the assisted step-in;
	# the step-in is covered by check_assist.gd with physics running.
	resources.assist_enabled=false
	resources.save_path="user://starter_input_review_only.json";resources.inventory={};resources.xp={"SK03":0,"SK08":0};resources.depleted={}
	for node in resources.nodes:resources._set_depleted(node,false)
	var cases=[]
	var probe=CombatKeyProbe.new();root.add_child(probe)
	scene.player.visible=false;scene.player.camera.global_position=Vector3(7,scene.height_at(7,16)+2.0,16);scene.player.camera.look_at(Vector3(0,3,0))
	resources._toggle_tools()
	resources.tool_selectors.AXE.item_selected.emit(0)
	var gear_empty=resources.equipped_tools.AXE==""
	resources.tool_selectors.AXE.item_selected.emit(1)
	var gear_roundtrip=gear_empty and resources.equipped_tools.AXE=="PILOT_LOAN_AXE_01" and resources.equipped_tools.PICK=="PILOT_LOAN_PICK_01"
	await process_frame;await process_frame;await RenderingServer.frame_post_draw
	var panel_visible=resources.tool_panel.is_visible_in_tree() and resources.tool_panel.size.y>100
	root.get_texture().get_image().save_png("res://evidence/tool_belt_equipment.png")
	resources._toggle_tools()
	var equipped_before=resources.equipped_tools.duplicate(true)
	var cancellation_verified=false
	for index in [0,9]:
		var node=resources.nodes[index];var clear=false
		var fit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/starter-resource-fit.json"))
		var placement=fit.approaches.filter(func(row):return row.id==node.id)[0]
		if not placement.clear_capsule_and_visible_face_approaches.is_empty():
			var p=placement.clear_capsule_and_visible_face_approaches[0];scene.player.position=Vector3(p[0],p[1],p[2]);clear=resources._line_clear(node)
		scene.player.visible=false;scene.player.camera.global_position=scene.player.position+Vector3.UP*1.65
		scene.player.camera.look_at(node.point+Vector3.UP*.25);scene.player.camera.fov=72
		resources.set_process(true)
		await process_frame
		key(KEY_1 if index==0 else KEY_2,true);await process_frame;key(KEY_1 if index==0 else KEY_2,false)
		await process_frame;key(KEY_E,true)
		if index==0:
			await create_timer(1.0).timeout
			key(KEY_1,true);await process_frame;key(KEY_1,false);await create_timer(.25).timeout
			cancellation_verified=resources.progress==0 and resources.require_release and resources.equipped_tools==equipped_before
			key(KEY_E,false);await process_frame;key(KEY_E,true)
		await create_timer(3.0).timeout
		var held=Input.is_physical_key_pressed(KEY_E);var progress=resources.progress;var block_at_3s=resources.last_block
		root.get_texture().get_image().save_png("res://evidence/"+("woodcutting_input" if index==0 else "mining_input")+".png")
		await create_timer(7.5).timeout;key(KEY_E,false);await process_frame
		cases.append({"id":node.id,"auto_tool":resources._tool_for(node).definition.id,"camera_distance_to_resource":scene.player.camera.global_position.distance_to(node.point),"clear_line_of_sight":clear,"physical_E_held":held,"window_focused":DisplayServer.window_is_focused(),"last_block_at_3s":block_at_3s,"progress_after_3s":progress,"received_count":resources.inventory.get(node.item,0),"xp":resources.xp[node.contract.gathering_skill],"depleted":resources.depleted.has(node.id)})
		resources.set_process(false)
	var keys_reached_combat_probe=probe.seen.has(str(KEY_1)) and probe.seen.has(str(KEY_2))
	var passed=gear_roundtrip and panel_visible and cancellation_verified and keys_reached_combat_probe and resources.equipped_tools==equipped_before and cases.all(func(c):return c.camera_distance_to_resource<4.0 and c.clear_line_of_sight and c.physical_E_held and c.progress_after_3s>2.5 and c.received_count==3 and c.xp==15 and c.depleted)
	FileAccess.open("res://evidence/render-gathering-input.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":passed,"tool_panel_visible_at_capture":panel_visible,"gear_panel_equip_roundtrip":gear_roundtrip,"combat_cancel_requires_release":cancellation_verified,"ability_keys_reached_unhandled_combat_probe":keys_reached_combat_probe,"equipment_unchanged_by_combat_keys":resources.equipped_tools==equipped_before,"cases":cases,"coverage":"Actual Forward+ runtime; injected physical key events exercise automatic equipped-tool routing, ability-key pass-through/cancellation, proximity selection, line of sight, real-time Use hold, visible tool-belt UI, progress and payouts. The combat probe checks event delivery, not actual ability execution. Player/camera positioned for repeatability; no tool swing animations or manual acceptance claimed. Temporary test-only state file.","renderer":RenderingServer.get_video_adapter_name()},"\t"))
	DirAccess.remove_absolute(resources.save_path)
	print("GATHERING_INPUT_REVIEW passed=",passed)
	scene._finish(0 if passed else 1)
