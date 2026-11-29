extends RigidBody3D
class_name FootballBall

const BALL_RADIUS := 0.34
const MAX_KICK_DISTANCE := 3.0

func _ready() -> void:
	_build_ball()

func kick_from(player_position: Vector3, force: float) -> bool:
	var offset := global_position - player_position
	if offset.length() > MAX_KICK_DISTANCE:
		return false
	var kick_direction := Vector3(offset.x, 0.18, offset.z).normalized()
	if kick_direction.length_squared() < 0.01:
		kick_direction = Vector3.FORWARD
	apply_central_impulse(kick_direction * force + Vector3.UP * force * 0.22)
	return true

func _build_ball() -> void:
	mass = 0.45
	linear_damp = 0.35
	var collider := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = BALL_RADIUS
	collider.shape = sphere_shape
	add_child(collider)

	var visual := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = BALL_RADIUS
	sphere.height = BALL_RADIUS * 2.0
	visual.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.95, 0.95, 0.9)
	visual.material_override = material
	add_child(visual)
