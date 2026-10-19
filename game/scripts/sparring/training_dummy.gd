extends "res://scripts/sparring/sparring_target.gd"
## Sparring Grounds training dummy (sparring helper, Oct 11, 2026): a moss-and-bone dummy on a sprung post.
## A hit tips the body away from the attacker (direction-aware), the spring wobbles it back, the body flashes,
## and a blow from far above (a giant) squashes it instead. It never dies: health stops at min_hp and refills
## a few seconds after the last hit. Numbers: data/sparring/targets.json "dummy".

var tilt := Vector2.ZERO        ## flat lean of the body (x, z in the dummy's own frame), radians
var tilt_vel := Vector2.ZERO
var squash: float = 0.0
var _body: Node3D
var _rest: Transform3D = Transform3D.IDENTITY
var _since_hit: float = 999.0
var resets: int = 0


func _setup() -> void:
	if model:
		_body = model.find_child("dummy_body*", true, false) as Node3D
	if _body:
		_rest = _body.transform


func _clamp_hp() -> void:
	hp = maxf(hp, float(cfg.get("min_hp", 1.0)))


func _react(hit: Dictionary) -> void:
	_since_hit = 0.0
	var d := global_basis.inverse() * flat_dir(hit)
	var push := float(hit.get("amount", 0.0)) * float(cfg.get("push_per_damage", 0.05))
	push += float(hit.get("knockback", 0.0)) * float(cfg.get("push_per_knockback", 0.35))
	if String(hit.get("kind", "")) == "heavy":
		push *= float(cfg.get("push_heavy_scale", 1.5))
	tilt_vel += Vector2(d.x, d.z).normalized() * push
	if from_above(hit):
		squash = float(cfg.get("squash_from_above", 0.32))


func _tick(delta: float) -> void:
	var k := float(cfg.get("spring_stiffness", 55.0))
	var c := float(cfg.get("spring_damping", 4.5))
	tilt_vel += (-k * tilt - c * tilt_vel) * delta
	tilt += tilt_vel * delta
	var max_t := deg_to_rad(float(cfg.get("max_tilt_deg", 48.0)))
	if tilt.length() > max_t:
		tilt = tilt.normalized() * max_t
		tilt_vel *= 0.5
	squash = move_toward(squash, 0.0, delta * 1.6)
	if _body:
		var b := Basis.IDENTITY
		if tilt.length() > 0.0001:
			var lean_dir := Vector3(tilt.x, 0.0, tilt.y).normalized()
			b = Basis(Vector3.UP.cross(lean_dir).normalized(), tilt.length())
		var wob := sin(squash * 30.0) * squash * 0.3
		b = b * Basis.from_scale(Vector3(1.0 + squash * 0.5 + wob, 1.0 - squash, 1.0 + squash * 0.5 + wob))
		_body.transform = Transform3D(b * _rest.basis, _rest.origin)
	_since_hit += delta
	if hp < max_hp and _since_hit > float(cfg.get("reset_after", 4.0)):
		resets += 1
		restore()
