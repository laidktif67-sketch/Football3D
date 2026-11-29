extends CharacterBody3D
class_name FootballPlayerController

const MOVE_SPEED := 7.0
const GRAVITY := 20.0

var _touch_up := false
var _touch_down := false
var _touch_left := false
var _touch_right := false

func _ready() -> void:
	_build_body()

func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or _touch_up:
		direction.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or _touch_down:
		direction.z += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or _touch_left:
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or _touch_right:
		direction.x += 1.0

	direction = direction.normalized()
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	if direction.length_squared() > 0.0025:
		rotation.y = atan2(-direction.x, -direction.z)

func set_touch_direction(direction_name: String, pressed: bool) -> void:
	match direction_name:
		"up": _touch_up = pressed
		"down": _touch_down = pressed
		"left": _touch_left = pressed
		"right": _touch_right = pressed

func _build_body() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collider.shape = capsule
	add_child(collider)

	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.8
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.08, 0.28, 0.92)
	visual.material_override = material
	add_child(visual)
