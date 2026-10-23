extends Node3D
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## Bounded cosmetic debris pool. Never grants resources or XP.
## build-1-40 A3 (2026-10-20): ported from the woodland pilot (anima-visual-pilot/scripts/gathering_contact_feedback.gd,
## latest master incl. nonstop-1). Game changes: plays on the game's "Effects" bus (the player's volume slider) instead of
## creating a "PilotWork" bus; mute comes from `host.audio_muted` (the homestead module), not get_parent(); the node is
## top_level so shard positions are world positions wherever it is parented; the audio-review capture is not ported.
var shards=[]
var cursor=0
var bursts=0
var materials={}
## The homestead module (reads audio_muted); null = never muted.
var host
var wood_sound: AudioStreamPlayer3D
## Nonstop-1: the pick gets its own stone player (no mining sound existed). Each material plays a random clip from
## its own CC0 pool (Kenney Impact Sounds 1.0, assets/audio/gathering/kenney-impact/) with random pitch/volume and no
## back-to-back repeats. Wood keeps the original chop in its pool. Volumes are untested by ear.
var stone_sound: AudioStreamPlayer3D
const WOOD_CLIPS=["res://assets/audio/gathering/wood_chop_cc0.ogg","res://assets/audio/gathering/kenney-impact/impactWood_heavy_000.ogg","res://assets/audio/gathering/kenney-impact/impactWood_heavy_001.ogg","res://assets/audio/gathering/kenney-impact/impactWood_heavy_002.ogg","res://assets/audio/gathering/kenney-impact/impactWood_heavy_003.ogg","res://assets/audio/gathering/kenney-impact/impactWood_heavy_004.ogg"]
const STONE_CLIPS=["res://assets/audio/gathering/kenney-impact/impactMining_000.ogg","res://assets/audio/gathering/kenney-impact/impactMining_001.ogg","res://assets/audio/gathering/kenney-impact/impactMining_002.ogg","res://assets/audio/gathering/kenney-impact/impactMining_003.ogg","res://assets/audio/gathering/kenney-impact/impactMining_004.ogg"]
var sound_plays=0
var material_plays={"AXE":0,"PICK":0}
func _pool(paths: Array,pitch: float,volume_db: float) -> AudioStreamRandomizer:
	var pool=AudioStreamRandomizer.new()
	pool.playback_mode=AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS
	pool.random_pitch=pitch;pool.random_volume_offset_db=volume_db
	for path in paths:
		if ResourceLoader.exists(path):pool.add_stream(-1,load(path))
	return pool
func sound_for(kind: String) -> AudioStreamPlayer3D:
	return wood_sound if kind=="AXE" else stone_sound
func shutdown() -> void:
	if wood_sound:wood_sound.stop();wood_sound.stream=null
	if stone_sound:stone_sound.stop();stone_sound.stream=null
func _muted() -> bool:
	return host!=null and is_instance_valid(host) and bool(host.get("audio_muted"))
func _ready() -> void:
	top_level=true;global_transform=Transform3D.IDENTITY
	var bus="Effects" if AudioServer.get_bus_index("Effects")>=0 else "Master"
	wood_sound=AudioStreamPlayer3D.new();wood_sound.stream=_pool(WOOD_CLIPS,1.06,1.5);wood_sound.bus=bus
	wood_sound.volume_db=-17;wood_sound.unit_size=3;wood_sound.max_distance=18;add_child(wood_sound)
	# Stone: shorter, brighter clink + crunch; a little more pitch spread so repeated strikes do not machine-gun.
	stone_sound=AudioStreamPlayer3D.new();stone_sound.stream=_pool(STONE_CLIPS,1.08,1.5);stone_sound.bus=bus
	stone_sound.volume_db=-18;stone_sound.unit_size=3;stone_sound.max_distance=18;add_child(stone_sound)
	for kind in ["AXE","PICK"]:
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(.47,.31,.15) if kind=="AXE" else Color(.32,.51,.48)
		mat.metallic=0.0 if kind=="AXE" else .45;mat.roughness=.78 if kind=="AXE" else .5
		materials[kind]=mat
	var mesh=BoxMesh.new();mesh.size=Vector3.ONE
	for i in 24:
		var node=MeshInstance3D.new();node.mesh=mesh;node.visible=false;node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(node)
		shards.append({"node":node,"life":0.0,"velocity":Vector3.ZERO,"spin":Vector3.ZERO,"size":Vector3.ONE})
## surface.position and surface.normal are world space (A3: global positions throughout).
func emit_shards(surface: Dictionary,kind: String,seed_value: int) -> void:
	var rng=RandomNumberGenerator.new();rng.seed=seed_value
	var normal=Vector3(surface.normal).normalized()
	var tangent=normal.cross(Vector3.UP).normalized()
	if tangent.length()<.1:tangent=Vector3.RIGHT
	for i in 6:
		var shard=shards[cursor];cursor=(cursor+1)%shards.size()
		shard.life=.38+rng.randf()*.18;shard.node.position=surface.position+normal*.035
		shard.velocity=normal*rng.randf_range(.3,.7)+Vector3.UP*rng.randf_range(.35,.8)+tangent*rng.randf_range(-.45,.45)
		shard.spin=Vector3(rng.randf(),rng.randf(),rng.randf())*9
		shard.size=Vector3(.009,.006,.035) if kind=="AXE" else Vector3(.014,.012,.018)
		shard.size*=rng.randf_range(.7,1.3);shard.node.scale=shard.size;shard.node.rotation=shard.spin
		shard.node.material_override=materials[kind];shard.node.visible=true
	bursts+=1
	_play_contact_sound(surface,kind,rng)
func _play_contact_sound(surface: Dictionary,kind: String,rng: RandomNumberGenerator) -> void:
	if _muted():return
	var player=sound_for(kind)
	if not player or not player.stream:return
	# Pitch spread now comes from the clip pool; rng is kept so the shard seed stream is unchanged.
	player.global_position=surface.position;player.play();sound_plays+=1
	material_plays[kind]=material_plays.get(kind,0)+1
func _process(delta: float) -> void:
	if _muted():
		if wood_sound.playing:wood_sound.stop()
		if stone_sound and stone_sound.playing:stone_sound.stop()
	for shard in shards:
		if shard.life<=0:continue
		shard.life-=delta
		if shard.life<=0:shard.node.visible=false;continue
		shard.velocity.y-=3.8*delta;shard.node.position+=shard.velocity*delta;shard.node.rotation+=shard.spin*delta
		shard.node.scale=shard.size*minf(1.0,shard.life/.12)
