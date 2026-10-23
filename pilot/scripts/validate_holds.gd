extends SceneTree
## Hold validator, SKELETON (weapon handling Route B, nonstop-1 queue item 5). Headless.
## For the pilot's one item set (catalogue axe at PILOT_THAELUN_03, pick at PILOT_VEYRITE_02) at the assisted stance,
## set up as in check_wrist.gd, it poses one work cycle (default 24 frames, plus two approach frames just before
## impact) and checks:
##   grip seat    tool grip point vs the RightHand palm seat point, in the palm plane (every frame). Grip point = the
##                item's Grip_Main marker if it has one, else the handle centre the pilot's grip fit solved (see
##                _grip_local). Not the raw tool origin: the axe's origin sits about 4 cm off its handle.
##   palm side    the grip point sits on the palm side of the hand (every frame; sanity, no tuned threshold)
##   handle axis  tool +Y vs the fist axis (index knuckle minus little knuckle) (every frame)
##   tip floor    strike point above the terrain under it, from scene.height_at() (every frame)
##   edge strike  tool +X vs the strike direction, in 3D (impact frames). "--edge-ref face" gates the edge's yaw
##                against the face direction instead (both flattened; the edge's pitch is recorded on its own).
## Info only, never gating: edge vs face in 3D (the same measure as check_wrist's blade_into_face_deg), edge yaw vs
## the character front, edge pitch, the raw tool-origin offset, and how far the tool turns between approach frames.
## Off-hand, carry, socket and rest-hash checks are skipped with a note (see _skipped()).
## The rendered hand comes from hold_probe_modifier.gd, added last in the chain. Never writes poses, saves or rewards.
## Threshold labels: only edge 35 deg, off hand 4 cm and carry 60 deg come from OQ 23 and carry "PROVISIONAL (OQ 23)".
## The others are provisional starting values from the research report or queue item 5 and are labelled as not
## covered by OQ 23. Sources are in _thresholds(). Report: the repo's
## docs/research/2026-10-19-weapon-skill-tool-handling-data.md. Spec: the repo's docs/specs/2026-10-19-hold-validator.md.
## Usage: -- --hold-prefix <name> [--hold-frames <n>] [--edge-ref velocity|face] [--hold-strict]
## Output: evidence/hold-validator-<name>.json, then HOLD lines and HOLD_VALIDATOR_DONE on stdout.
## Exit code 0, or 1 when --hold-strict is given and any gating check fails.
## UNTESTED: written without running Godot (another job was using the pilot).

const OQ_LABEL := "PROVISIONAL (OQ 23)"
const START_LABEL := "PROVISIONAL starting value from the report or queue item 5; not covered by OQ 23"
const SANITY_LABEL := "sanity check, not a tuned threshold"
const INFO_LABEL := "info only, not gating"
## One work cycle in seconds (literal 1.45 in gathering_visual.gd and gathering_contact_modifier.gd).
const WORK_CYCLE_S := 1.45
const DEFAULT_FRAMES := 24
## Process frames per pose: warm-up for the first pose, then the same 3 as check_wrist.gd.
const WARMUP_FRAMES := 6
const SETTLE_FRAMES := 3
## The approach frame sits this far (in cycle phase) before impact. The hand holds still from T_IMPACT to T_HOLD,
## so the strike direction has to come from the motion just before impact. The late wrist snap still turns the tool
## by about 5 deg over this step (about 25 deg over 0.005), so the chord lags the impact tangent by about half that.
## The turn is recorded per case as approach_tool_turn_deg so the bias is visible.
const APPROACH_DPHASE := 0.001
## Palm seat point = this fraction of the way from the wrist (hand bone origin) to the knuckle centre. 0.8 is the
## centroid of the hand bone origin and the four finger proximal rest origins. Definition, not a threshold.
const PALM_SEAT_FRACTION := 0.8
## Edge yaw is only recorded when the edge's horizontal part is at least this long (edge more than about 10 deg from
## vertical); closer to vertical the yaw is noise.
const YAW_MIN_HORIZONTAL := 0.17
## Gating thresholds. Labels and sources are in _thresholds().
const GRIP_SEAT_LATERAL_MAX_M := 0.015
const HANDLE_AXIS_MAX_DEG := 15.0
const TIP_FLOOR_MIN_M := 0.0
const EDGE_STRIKE_MAX_DEG := 35.0
## Info only: compared with the edge's yaw against the character front, never gating (see _thresholds()).
const EDGE_FRONT_MAX_DEG := 60.0
## Recorded but not used by this skeleton (see _skipped()).
const OFFHAND_PRE_IK_MAX_M := 0.04
const CARRY_UP_MIN_DOT := 0.5
const SOCKET_SEAT_MAX_M := 0.01
## Strike points in tool-local space, copied from gathering_contact_modifier.gd (_tool_arc and _legacy).
## Used only when the tool has no strike marker (see _marker_local). TODO(item 4): markers on re-exported items.
const TIP_LOCAL := {"AXE": Vector3(0.115, 0.44, 0.0), "PICK": Vector3(0.254, 0.50, 0.0)}
## Marker names from the item 4 format (repo docs/specs/2026-10-19-weapon-marker-socket-format.md, section 3):
## `Edge` = strike point on a cutting edge (axe bit), `Tip` = far point of a pointed end (pick point),
## `Grip_Main` = main-hand grip point.
const STRIKE_MARKER := {"AXE": "Edge", "PICK": "Tip"}
const GRIP_MARKER := "Grip_Main"
## Edge axis in tool-local space. The pilot's tools use +X (gathering_visual.gd turns the axe mesh so its edge is +X).
## TODO(item 4 / OQ 20): the provisional axis rule puts the edge on +Z; switch per item once tools are re-exported.
const EDGE_LOCAL := {"AXE": Vector3(1.0, 0.0, 0.0), "PICK": Vector3(1.0, 0.0, 0.0)}
## [node id, approach angle]: angle >= 0 = point 0.85 m from the node root at that angle; < 0 = first fitted approach
## from evidence/starter-resource-fit.json. Same as check_wrist.gd.
const CASES := [["PILOT_THAELUN_03", 0.3], ["PILOT_VEYRITE_02", -1.0]]
## Checks that decide pass/fail for a case.
const GATING := ["probe_fresh", "grip_seat", "grip_palm_side", "handle_axis", "tip_floor", "edge_strike"]

var _scene
var _resources
var _actor
var _work
var _probe
var _fit
var _rig: Skeleton3D
var _palm: Dictionary = {}
var _frames: int = DEFAULT_FRAMES
var _edge_ref: String = "velocity"
var _t_impact: float = 0.31
var _t_hold: float = 0.40


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var prefix: String = _arg(args, "--hold-prefix", "skeleton")
	_frames = maxi(4, _arg(args, "--hold-frames", str(DEFAULT_FRAMES)).to_int())
	_edge_ref = "face" if _arg(args, "--edge-ref", "velocity") == "face" else "velocity"
	var strict: bool = args.has("--hold-strict")
	_scene = load("res://pilot.tscn").instantiate()
	root.add_child(_scene)
	await physics_frame
	await physics_frame
	_resources = _scene.starter_resources
	_resources.save_path = "user://hold_validator_only.json"
	_scene.audio_muted = true
	_actor = _scene.player
	_actor.automatic = true
	_actor.auto_targets = []
	_actor.set_physics_process(false)
	_resources.set_process(false)
	_work = _actor.gathering_visual
	_rig = _actor.rig
	_t_impact = _work.contact_modifier.T_IMPACT
	_t_hold = _work.contact_modifier.T_HOLD
	_probe = load("res://scripts/hold_probe_modifier.gd").new()
	_rig.add_child(_probe) # last child of the rig, so it runs after every pilot modifier
	_palm = _palm_frame(_rig, _work.grip_modifier)
	_fit = JSON.parse_string(FileAccess.get_file_as_string("res://evidence/starter-resource-fit.json"))
	var report: Dictionary = {
		"validator": "hold validator skeleton (weapon handling Route B, nonstop-1 queue item 5)",
		"status": "skeleton; every threshold is provisional, see thresholds.<name>.label (only some are OQ 23 values)",
		"prefix": prefix,
		"frames_per_cycle": _frames,
		"approach_dphase": APPROACH_DPHASE,
		"edge_reference": _edge_ref,
		"strict": strict,
		"impact_window_phase": [_t_impact, _t_hold - 0.01],
		"rig_scale": _v(_rig.global_transform.basis.get_scale()),
		"palm_frame_hand_space": {
			"seat": _v(_palm["seat"]), "knuckle_centre": _v(_palm["knuckle_centre"]), "along": _v(_palm["along"]),
			"palm_normal": _v(_palm["palm"]), "thumb": _v(_palm["thumb"]), "fist_axis": _v(_palm["fist"])},
		"rest_hash_md5": _rest_hash(_rig),
		"definitions": _definitions(),
		"thresholds": _thresholds(),
		"skipped": _skipped(),
	}
	var cases: Array = []
	var all_passed: bool = true
	for spec in CASES:
		var case_out: Dictionary = await _run_case(spec[0], spec[1])
		cases.append(case_out)
		if case_out.has("error") or not case_out.get("passed", false):
			all_passed = false
	report["cases"] = cases
	report["passed"] = all_passed and not cases.is_empty()
	var path: String = "res://evidence/hold-validator-%s.json" % prefix
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("hold validator: could not write " + path)
	else:
		file.store_string(JSON.stringify(report, "\t"))
		file.close()
	for c in cases:
		var line: String = "HOLD %s %s" % [str(c.get("family", "?")), str(c["node"])]
		if c.has("error"):
			line += " case_failed: " + str(c["error"])
		else:
			for check_name in GATING:
				var s: Dictionary = c["checks"][check_name]
				var w = s.get("worst", null)
				line += " %s=%s(%s)" % [check_name, "pass" if s["passed"] else "FAIL", "none" if w == null else str(snappedf(w, 0.0001))]
		print(line)
	print("HOLD_VALIDATOR_DONE prefix=", prefix, " passed=", report["passed"], " edge_ref=", _edge_ref)
	var code: int = 1 if strict and not report["passed"] else 0
	_scene._finish(code)


func _run_case(node_id: String, approach_angle: float) -> Dictionary:
	var out: Dictionary = {"node": node_id}
	var matches: Array = _resources.nodes.filter(func(n): return n.id == node_id)
	if matches.is_empty():
		out["error"] = "node not found in starter_resources.nodes"
		return out
	var node: Dictionary = matches[0]
	var stance: float = _resources.assist_stance_for(node)
	# Placement copied from check_wrist.gd: an approach point, then a step to the assisted stance from the work face.
	var p: Vector3 = Vector3.ZERO
	if approach_angle >= 0.0:
		p = node.root.position + Vector3(cos(approach_angle), 0.0, sin(approach_angle)) * 0.85
	else:
		var fitted: Array = _fit.approaches.filter(func(r): return r.id == node_id)
		if fitted.is_empty():
			out["error"] = "no fitted approach in evidence/starter-resource-fit.json"
			return out
		var first: Array = fitted[0].clear_capsule_and_visible_face_approaches[0]
		p = Vector3(first[0], first[1], first[2])
	p.y = _scene.height_at(p.x, p.z) + 0.02
	_actor.position = p
	var surface: Dictionary = _resources._working_surface(node, p)
	if surface.is_empty():
		out["error"] = "no working surface at the approach point"
		return out
	var away: Vector3 = p - surface.position
	away.y = 0.0
	p = surface.position + away.normalized() * stance
	p.y = _scene.height_at(p.x, p.z) + 0.02
	_actor.position = p
	surface = _resources._working_surface(node, p)
	if surface.is_empty():
		out["error"] = "no working surface at the assisted stance"
		return out
	_work.stop()
	_work.update_work(0.0, node, _resources._tool_for(node), surface)
	if not _work.working or _work.tool == null:
		out["error"] = "update_work did not start (tool not resolved)"
		return out
	var family: String = _work.family
	if not TIP_LOCAL.has(family):
		out["error"] = "no strike point for tool family " + family
		_work.stop()
		return out
	var tool: Node3D = _work.tool
	var tip: Dictionary = _marker_local(tool, STRIKE_MARKER.get(family, "Tip"), TIP_LOCAL[family])
	var tip_local: Vector3 = tip["position"]
	var grip: Dictionary = _grip_local(family, tool)
	var grip_local: Vector3 = grip["position"]
	var edge_local: Vector3 = EDGE_LOCAL[family] # TODO(item 4): take the Edge direction from the item JSON
	var clip: Animation = _actor.animator.get_animation(_work.WORK_CLIP)
	_actor.animator.play(_work.WORK_CLIP, 0.0)
	_actor.animator.advance(0.2)
	_actor.animator.speed_scale = 0.0
	# N even frames over one cycle plus two approach frames, posed in phase order (the contact modifier keeps some
	# frame-to-frame state, such as which way the forearm roll turned last).
	var phases: Array = []
	for i in _frames:
		phases.append([float(i) / float(_frames), "cycle"])
	phases.append([_t_impact - APPROACH_DPHASE, "approach"])
	phases.append([_t_impact, "approach"])
	phases.sort_custom(func(a, b): return a[0] < b[0])
	var rows: Array = []
	var tips: Array[Vector3] = []
	var edges: Array[Vector3] = []
	var tool_bases: Array[Basis] = []
	for j in phases.size():
		var phase: float = phases[j][0]
		_work.clock = WORK_CYCLE_S * phase + WORK_CYCLE_S # second cycle: the contact modifier's drive weight is fully on
		_actor.animator.seek(clip.length * phase, true)
		var before: int = _probe.samples
		var settle: int = WARMUP_FRAMES if j == 0 else SETTLE_FRAMES
		for _k in settle:
			await process_frame
		var hand_world: Transform3D = _probe.right_hand_world
		var tip_w: Vector3 = hand_world * (tool.transform * tip_local)
		var edge_w: Vector3 = (hand_world.basis * (tool.transform.basis * edge_local)).normalized()
		var row: Dictionary = _measure(hand_world, tool, grip_local, tip_w, _scene.height_at(tip_w.x, tip_w.z))
		row["phase"] = phase
		row["kind"] = phases[j][1]
		row["impact"] = phase >= _t_impact and phase <= _t_hold - 0.01
		row["probe_fresh"] = 1.0 if _probe.samples > before else 0.0
		row["edge_world"] = _v(edge_w)
		rows.append(row)
		tips.append(tip_w)
		edges.append(edge_w)
		tool_bases.append((hand_world.basis * tool.transform.basis).orthonormalized())
	# Strike direction: the strike point's motion over the last APPROACH_DPHASE before impact. The tool's turn over
	# the same step is recorded, because the chord lags the impact tangent by about half of it.
	var strike: Vector3 = Vector3.ZERO
	var approach_turn_deg: float = -1.0
	var approach_at: Array[int] = []
	for j in rows.size():
		if rows[j]["kind"] == "approach":
			approach_at.append(j)
	if approach_at.size() == 2:
		strike = tips[approach_at[1]] - tips[approach_at[0]]
		var turn: Quaternion = (tool_bases[approach_at[1]] * tool_bases[approach_at[0]].inverse()).get_rotation_quaternion()
		approach_turn_deg = rad_to_deg(turn.get_angle())
		if approach_turn_deg > 180.0:
			approach_turn_deg = 360.0 - approach_turn_deg
	var strike_ok: bool = strike.length() > 0.001
	# Face direction as in wrist_probe_modifier.gd (actor to work face, flattened); front = the visual's +Z, which
	# gathering_visual.update_work turns toward the node.
	var face_dir: Vector3 = _flat(surface.position - _actor.global_position)
	var front_dir: Vector3 = _flat(_actor.visual.global_transform.basis.z)
	for j in rows.size():
		if not rows[j]["impact"]:
			continue
		var edge_impact: Vector3 = edges[j]
		rows[j]["edge_pitch_down_deg"] = rad_to_deg(asin(clampf(-edge_impact.y, -1.0, 1.0)))
		var edge_flat: Vector3 = Vector3.ZERO
		if Vector2(edge_impact.x, edge_impact.z).length() >= YAW_MIN_HORIZONTAL:
			edge_flat = _flat(edge_impact)
		if strike_ok:
			rows[j]["edge_to_strike_deg"] = rad_to_deg(edge_impact.angle_to(strike.normalized()))
		if face_dir != Vector3.ZERO:
			rows[j]["edge_to_face_3d_deg"] = rad_to_deg(edge_impact.angle_to(face_dir))
			if edge_flat != Vector3.ZERO:
				rows[j]["edge_yaw_to_face_deg"] = rad_to_deg(edge_flat.angle_to(face_dir))
		if front_dir != Vector3.ZERO and edge_flat != Vector3.ZERO:
			rows[j]["edge_yaw_to_front_deg"] = rad_to_deg(edge_flat.angle_to(front_dir))
	var checks: Dictionary = {}
	checks["probe_fresh"] = _summarise(rows, "probe_fresh", 1.0, false, "the probe ran during every sampled pose (1 = fresh reading)", SANITY_LABEL)
	checks["grip_seat"] = _summarise(rows, "grip_lateral_m", GRIP_SEAT_LATERAL_MAX_M, true, "tool grip point within limit of the palm seat point, measured in the palm plane (m)", START_LABEL)
	checks["grip_palm_side"] = _summarise(rows, "grip_standoff_m", 0.0, false, "tool grip point on the palm side of the hand (standoff >= 0 m)", SANITY_LABEL)
	checks["handle_axis"] = _summarise(rows, "handle_to_fist_deg", HANDLE_AXIS_MAX_DEG, true, "tool +Y within limit of the fist axis (deg)", START_LABEL)
	checks["tip_floor"] = _summarise(rows, "tip_above_floor_m", TIP_FLOOR_MIN_M, false, "strike point above the terrain under it (m)", START_LABEL)
	var info: Dictionary = {}
	if _edge_ref == "velocity":
		checks["edge_strike"] = _summarise(rows, "edge_to_strike_deg", EDGE_STRIKE_MAX_DEG, true, "impact frames: edge within limit of the strike direction, in 3D (deg)", OQ_LABEL)
		info["edge_yaw_to_face"] = _summarise(rows, "edge_yaw_to_face_deg", EDGE_STRIKE_MAX_DEG, true, "impact frames: edge yaw vs the face direction (both flattened); recorded only", INFO_LABEL, false)
	else:
		checks["edge_strike"] = _summarise(rows, "edge_yaw_to_face_deg", EDGE_STRIKE_MAX_DEG, true, "impact frames: edge yaw within limit of the face direction, both flattened (deg)", OQ_LABEL)
		info["edge_to_strike"] = _summarise(rows, "edge_to_strike_deg", EDGE_STRIKE_MAX_DEG, true, "impact frames: edge vs the strike direction in 3D; recorded only", INFO_LABEL, false)
	info["edge_to_face_3d"] = _summarise(rows, "edge_to_face_3d_deg", EDGE_STRIKE_MAX_DEG, true, "impact frames: 3D edge vs the flattened face direction, so pitch counts as error (same as check_wrist blade_into_face_deg); recorded only", INFO_LABEL, false)
	info["edge_yaw_to_front"] = _summarise(rows, "edge_yaw_to_front_deg", EDGE_FRONT_MAX_DEG, true, "impact frames: edge yaw vs the character front (both flattened); recorded only until Tyler rules", INFO_LABEL, false)
	info["tool_origin_lateral"] = _summarise(rows, "tool_origin_lateral_m", GRIP_SEAT_LATERAL_MAX_M, true, "raw tool-local origin offset from the palm seat in the palm plane; recorded only (not the grip point on the pilot's axe)", INFO_LABEL, false)
	info["approach_tool_turn_deg"] = approach_turn_deg
	if not strike_ok:
		info["strike_direction_note"] = "no approach motion measured (approach frames missing or the strike point did not move)"
	var case_passed: bool = true
	for check_name in GATING:
		if not checks[check_name]["passed"]:
			case_passed = false
	var grip_mod = _work.grip_modifier
	if grip_mod != null and grip_mod.handles.has(family):
		out["handle_radius_m"] = grip_mod.handles[family]["radius"]
	out["family"] = family
	out["stance_m"] = stance
	out["actor_position"] = _v(p)
	out["surface_position"] = _v(surface.position)
	out["grip_local"] = _v(grip_local)
	out["grip_source"] = grip["source"]
	out["tip_local"] = _v(tip_local)
	out["tip_source"] = tip["source"]
	out["edge_local"] = _v(edge_local)
	out["socket"] = "loaded" if not _socket_for(family).is_empty() else "none: socket table from queue item 4 not loaded"
	out["strike_direction"] = _v(strike.normalized()) if strike_ok else []
	out["face_direction"] = _v(face_dir)
	out["front_direction"] = _v(front_dir)
	out["rows"] = rows
	out["checks"] = checks
	out["info"] = info
	out["passed"] = case_passed
	_work.stop()
	return out


## One sampled frame. Grip values are in RightHand space: the tool hangs off a BoneAttachment3D on RightHand, so
## tool.transform is hand-local (as in gathering_contact_modifier.gd). Tip and edge are world space, from the
## rendered hand. With a rigid attachment the grip values are the same on every frame; they are still recorded per
## frame so a later hold class or socket swap shows up here.
func _measure(hand_world: Transform3D, tool: Node3D, grip_local: Vector3, tip_w: Vector3, ground_y: float) -> Dictionary:
	var seat: Vector3 = _palm["seat"]
	var palm_n: Vector3 = _palm["palm"]
	var along: Vector3 = _palm["along"]
	var thumb: Vector3 = _palm["thumb"]
	var fist: Vector3 = _palm["fist"]
	var grip_point: Vector3 = tool.transform * grip_local
	var off: Vector3 = grip_point - seat
	var standoff: float = off.dot(palm_n)
	var raw: Vector3 = tool.transform.origin - seat
	var shaft_h: Vector3 = tool.transform.basis.y.normalized()
	return {
		"grip_point_hand": _v(grip_point),
		"grip_seat_m": off.length(),
		"grip_lateral_m": (off - palm_n * standoff).length(),
		"grip_standoff_m": standoff,
		"grip_along_m": off.dot(along),
		"grip_thumb_m": off.dot(thumb),
		"tool_origin_lateral_m": (raw - palm_n * raw.dot(palm_n)).length(),
		"handle_to_fist_deg": rad_to_deg(shaft_h.angle_to(fist)),
		"handle_to_palm_plane_deg": rad_to_deg(asin(clampf(absf(shaft_h.dot(palm_n)), 0.0, 1.0))),
		"tip_world": _v(tip_w),
		"ground_y": ground_y,
		"tip_above_floor_m": tip_w.y - ground_y,
		# Info only: how far the attached tool sits from where the rendered hand says it should be.
		"attachment_error_m": tool.global_transform.origin.distance_to((hand_world * tool.transform).origin),
	}


## Palm frame in RightHand space, from rest data only (as wrist_probe_modifier.gd and gathering_visual._align_grip):
## along = wrist to knuckle centre, palm = palm normal from the grip fit, thumb = across the palm toward the thumb,
## seat = palm seat point, fist = index knuckle minus little knuckle (the axis a power grip closes around).
func _palm_frame(rig: Skeleton3D, grip) -> Dictionary:
	var knuckles: Vector3 = Vector3.ZERO
	for finger in ["Index", "Middle", "Ring", "Little"]:
		knuckles += rig.get_bone_rest(rig.find_bone("Right" + finger + "Proximal")).origin
	knuckles /= 4.0
	var along: Vector3 = knuckles.normalized()
	var palm_n: Vector3 = Vector3.FORWARD
	if grip != null and grip.palm_normal != Vector3.ZERO:
		palm_n = grip.palm_normal
	palm_n = (palm_n - along * palm_n.dot(along)).normalized()
	var thumb: Vector3 = along.cross(palm_n).normalized()
	if thumb.dot(rig.get_bone_rest(rig.find_bone("RightThumbMetacarpal")).origin) < 0.0:
		thumb = -thumb
	var index_k: Vector3 = rig.get_bone_rest(rig.find_bone("RightIndexProximal")).origin
	var little_k: Vector3 = rig.get_bone_rest(rig.find_bone("RightLittleProximal")).origin
	return {"seat": knuckles * PALM_SEAT_FRACTION, "knuckle_centre": knuckles, "along": along, "palm": palm_n,
		"thumb": thumb, "fist": (index_k - little_k).normalized()}


## Tool-local grip point, first match wins:
##   1. the item's Grip_Main marker (item 4 format), if the item has one;
##   2. the handle centre the pilot's grip fit solved. gathering_grip_modifier.gd sets
##      root.position = centre - root.basis * centre_tool, so the fitted centre (handles[family].centre, hand space)
##      is the tool-local point centre_tool: on the handle axis, at the knuckles' cross-section;
##   3. measure_handle's centre_tool (grip legacy mode, where no fit runs);
##   4. the tool origin (no grip modifier at all).
## The queue item said "tool-local origin". That point is not on the handle for the pilot's axe (centre_tool.x is
## about -0.041 m after the checkpoint-29 turn), so it would fail the grip seat because of where the mesh origin sits,
## not because of the hold. The raw origin offset is still recorded as tool_origin_lateral_m (info only).
## TODO(item 4): once items are re-exported with origin = main-hand grip (OQ 20), Grip_Main, the origin and this point
## should agree; then add a check that they do.
func _grip_local(family: String, tool: Node3D) -> Dictionary:
	var marker: Dictionary = _marker_local(tool, GRIP_MARKER, Vector3.ZERO)
	if marker["found"]:
		return {"position": marker["position"], "source": marker["source"]}
	var grip_mod = _work.grip_modifier
	if grip_mod != null and grip_mod.handles.has(family):
		var centre_hand: Vector3 = grip_mod.handles[family]["centre"]
		return {"position": tool.transform.affine_inverse() * centre_hand,
			"source": "fitted handle centre (gathering_grip_modifier.gd handles[family].centre)"}
	if grip_mod != null:
		var measured: Dictionary = grip_mod.measure_handle(tool)
		return {"position": measured["centre_tool"],
			"source": "measured handle centre (gathering_grip_modifier.gd measure_handle centre_tool; no fit ran)"}
	return {"position": Vector3.ZERO, "source": "tool-local origin (no grip modifier)"}


## Tool-local position of a marker empty (imports as a plain Node3D) if the item has one, else the fallback.
## The pilot's tool GLBs have one node each and no markers, so the hard-coded strike points are used until items are
## re-exported with item 4's markers. TODO(item 4): also read `Butt` and `Head_Top` for the floor check, and take the
## edge direction from the item JSON (`Edge` direction, +Z under the provisional OQ 20 rule) instead of EDGE_LOCAL.
func _marker_local(tool: Node3D, marker_name: String, fallback: Vector3) -> Dictionary:
	var found: Node = tool.find_child(marker_name, true, false)
	if found is Node3D:
		var xf: Transform3D = Transform3D.IDENTITY
		var walk: Node = found
		while walk != null and walk != tool:
			if walk is Node3D:
				xf = (walk as Node3D).transform * xf
			walk = walk.get_parent()
		return {"position": xf.origin, "source": "marker " + marker_name, "found": true}
	return {"position": fallback, "source": "hard-coded strike point (gathering_contact_modifier.gd)", "found": false}


## TODO(item 4): load the socket table (format from queue item 4, in the repo's docs/specs/) and return the baked
## socket for this hold class as {"socket": Transform3D (hand-local), "rest_hash": String}. Then, per frame, check
## the socket origin against the item's Grip_Main marker (< SOCKET_SEAT_MAX_M) and compare the stored rest hash with
## _rest_hash(). Returns {} until the table exists.
func _socket_for(_family: String) -> Dictionary:
	return {}


## Hash of the imported rests of the right hand and its finger roots. A socket table must store this hash, because
## any import-setting change invalidates every socket (report: "Rest hash"). Recorded only in this skeleton.
## Placeholder recipe (md5 of six right-hand rests). TODO(item 4): switch to the format's `sha256-rest-v1` once its
## recipe is written; the item 4 spec lists the recipe as still open.
func _rest_hash(rig: Skeleton3D) -> String:
	var text: String = ""
	for bone_name in ["RightHand", "RightThumbMetacarpal", "RightIndexProximal", "RightMiddleProximal", "RightRingProximal", "RightLittleProximal"]:
		var idx: int = rig.find_bone(bone_name)
		text += str(bone_name) + "=" + (str(rig.get_bone_rest(idx)) if idx >= 0 else "missing") + ";"
	return text.md5_text()


## One check over the rows that carry `key`. upper = true: every value must be <= limit; false: >= limit.
## gating = true: writes `<key>_pass` on each row it checks and reports `passed`.
## gating = false (info): writes nothing on the rows and reports `within_limit` instead of `passed`, so an info
## value over its limit never looks like a failed gate.
func _summarise(rows: Array, key: String, limit: float, upper: bool, rule: String, label: String, gating: bool = true) -> Dictionary:
	var counted: int = 0
	var failed: int = 0
	var worst: float = 0.0
	for r in rows:
		if not r.has(key):
			continue
		var value: float = r[key]
		if counted == 0:
			worst = value
		elif upper:
			worst = maxf(worst, value)
		else:
			worst = minf(worst, value)
		counted += 1
		var ok: bool = value <= limit if upper else value >= limit
		if gating:
			r[key + "_pass"] = ok
		if not ok:
			failed += 1
	var summary: Dictionary = {"rule": rule, "key": key, "limit": limit, "label": label, "gating": gating,
		"frames_checked": counted}
	if gating:
		summary["frames_failed"] = failed
		summary["passed"] = counted > 0 and failed == 0
	else:
		summary["frames_over_limit"] = failed
		summary["within_limit"] = counted > 0 and failed == 0
	if counted > 0:
		summary["worst"] = worst
	else:
		summary["worst"] = null
		summary["note"] = "no frame carried this value"
	return summary


func _definitions() -> Dictionary:
	return {
		"palm_seat": "RightHand space: %s of the way from the hand bone origin to the centre of the four finger proximal rest origins" % str(PALM_SEAT_FRACTION),
		"grip_point": "Grip_Main marker if present, else the pilot grip fit's handle centre (on the handle axis at the knuckles' cross-section), else measure_handle centre_tool; see grip_source per case. Not the raw tool origin (queue wording), which is off the handle on the pilot's axe",
		"grip_lateral": "grip point offset from the palm seat with the palm-normal part removed",
		"grip_standoff": "grip point offset along the palm normal (handle radius plus palm thickness; positive = palm side)",
		"tool_origin_lateral": "the raw tool-local origin's offset from the palm seat, palm-normal part removed (info only)",
		"fist_axis": "index proximal rest origin minus little proximal rest origin (gathering_visual._align_grip)",
		"strike_direction": "world motion of the strike point from phase T_IMPACT - approach_dphase to T_IMPACT. A chord: it lags the impact tangent by about half of approach_tool_turn_deg. For the pilot's procedural arc the edge-to-strike angle is mostly set by the strike point's offset from the shaft (roughly atan(tip.x / tip.y)), so it is not an independent measure of swing quality",
		"edge_pitch_down": "angle of the edge below horizontal on impact frames",
		"edge_yaw": "angle between the flattened edge and a flattened reference direction (pitch removed); not recorded when the edge is within about 10 deg of vertical",
		"edge_to_face_3d": "3D edge vs the flattened face direction, so pitch counts as error; the same measure as wrist_probe_modifier.gd blade_into_face_deg (cross-check only)",
		"face_direction": "actor to work face, flattened (as wrist_probe_modifier.gd)",
		"front_direction": "the actor visual's +Z, flattened (update_work turns it toward the node)",
		"impact_frames": "phase from T_IMPACT to T_HOLD - 0.01 (gathering_contact_modifier.gd), as check_wrist.gd",
	}


func _thresholds() -> Dictionary:
	return {
		"grip_seat_lateral_max_m": {"value": GRIP_SEAT_LATERAL_MAX_M, "label": START_LABEL, "use": "gating",
			"source": "report Card 1 field 9 check (a): origin to hand_r palm <= 0.015 m (applied here to the grip point)"},
		"handle_axis_max_deg": {"value": HANDLE_AXIS_MAX_DEG, "label": START_LABEL, "use": "gating",
			"source": "report Card 1 field 9 check (b): item +Y vs the fist axis <= 15 deg"},
		"tip_floor_min_m": {"value": TIP_FLOOR_MIN_M, "label": START_LABEL, "use": "gating",
			"source": "queue item 5: fail below the floor; the report's validator table starts at 0.02 m"},
		"edge_strike_max_deg": {"value": EDGE_STRIKE_MAX_DEG, "label": OQ_LABEL, "use": "gating",
			"source": "OQ 23 'edge 35 deg on strikes'; report validator table: edge within 35 deg of blade velocity"},
		"edge_front_max_deg": {"value": EDGE_FRONT_MAX_DEG, "label": START_LABEL, "use": "info only (yaw)",
			"source": "report validator table: edge within 60 deg of character front at impact; not in queue item 5 or OQ 23. Not the same as OQ 23's carry 60 deg"},
		"offhand_pre_ik_max_m": {"value": OFFHAND_PRE_IK_MAX_M, "label": OQ_LABEL, "use": "not used",
			"source": "OQ 23 'off hand 4 cm before IK'"},
		"carry_up_min_dot": {"value": CARRY_UP_MIN_DOT, "label": OQ_LABEL, "use": "not used",
			"source": "OQ 23 'blade 60 deg of up in carry' (+Y dot world up > 0.5)"},
		"socket_seat_max_m": {"value": SOCKET_SEAT_MAX_M, "label": START_LABEL, "use": "not used",
			"source": "report validator table: main-hand socket to grip_main < 1 cm"},
	}


func _skipped() -> Dictionary:
	return {
		"offhand_grip": "skipped: the pilot is one-handed (gathering_visual.gd, off hand free); needs a two-handed item with a grip_off marker",
		"carry_blade_up": "skipped: the pilot shows tools only while working; there is no carry, idle or guard hold to sample",
		"socket_seat": "skipped: needs the socket table from queue item 4 (_socket_for)",
		"rest_hash_compare": "skipped: hash recorded in rest_hash_md5; needs the hash stored with the socket table (item 4)",
		"body_intersection": "not in this skeleton (report: 5 points grip to tip clear of body capsules)",
		"sheath_swap": "not in this skeleton: the pilot has no draw or stow frames",
		"per_item_rules": "not in this skeleton: card field 9 checks such as length, marker presence and hit bounds",
	}


func _arg(args: PackedStringArray, key: String, fallback: String) -> String:
	var at: int = args.find(key)
	if at >= 0 and at + 1 < args.size():
		return args[at + 1]
	return fallback


func _v(v: Vector3) -> Array:
	return [v.x, v.y, v.z]


func _flat(v: Vector3) -> Vector3:
	var out: Vector3 = Vector3(v.x, 0.0, v.z)
	if out.length() < 0.0001:
		return Vector3.ZERO
	return out.normalized()
