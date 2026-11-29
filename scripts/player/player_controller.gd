extends CharacterBody3D
class_name FootballPlayerController

const MOVE_SPEED := 7.0
const GRAVITY := 20.0

var _touch_up := false
var _touch_down := false
var _touch_left := false
var _touch_right := false
var _visual_root: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _animation_clock := 0.0
var _moving := false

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
	_moving = direction.length_squared() > 0.0025
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	if _moving:
		rotation.y = atan2(-direction.x, -direction.z)
	_update_procedural_animation(delta)

func set_touch_direction(direction_name: String, pressed: bool) -> void:
	match direction_name:
		"up": _touch_up = pressed
		"down": _touch_down = pressed
		"left": _touch_left = pressed
		"right": _touch_right = pressed

func _update_procedural_animation(delta: float) -> void:
	if not is_instance_valid(_visual_root):
		return
	_animation_clock += delta * (9.0 if _moving else 3.0)
	var swing := sin(_animation_clock) * (0.48 if _moving else 0.035)
	_left_leg.rotation.x = swing
	_right_leg.rotation.x = -swing
	_left_arm.rotation.x = -swing * 0.72
	_right_arm.rotation.x = swing * 0.72
	_visual_root.position.y = sin(_animation_clock * 2.0) * (0.035 if _moving else 0.008)

func _build_body() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.75
	collider.shape = capsule
	add_child(collider)

	_visual_root = Node3D.new()
	_visual_root.name = "PlayerVisual"
	add_child(_visual_root)

	var skin := _material(Color(0.72, 0.48, 0.32))
	var jersey := _material(Color(0.035, 0.19, 0.78))
	var shorts := _material(Color(0.035, 0.055, 0.12))
	var socks := _material(Color(0.9, 0.91, 0.88))
	var boots := _material(Color(0.035, 0.04, 0.055))
	var trim := _material(Color(0.95, 0.78, 0.12))

	_add_capsule(_visual_root, "Jersey", 0.31, 0.78, Vector3(0, 0.18, 0), jersey)
	_add_box(_visual_root, "Shorts", Vector3(0.48, 0.3, 0.29), Vector3(0, -0.34, 0), shorts)
	_add_sphere(_visual_root, "Head", 0.19, Vector3(0, 0.82, 0), skin)
	_add_capsule(_visual_root, "Neck", 0.09, 0.18, Vector3(0, 0.62, 0), skin)

	_left_arm = _make_limb_pivot("LeftArm", Vector3(-0.38, 0.43, 0))
	_visual_root.add_child(_left_arm)
	_add_capsule(_left_arm, "UpperArm", 0.105, 0.62, Vector3(0, -0.24, 0), jersey)
	_add_sphere(_left_arm, "Hand", 0.105, Vector3(0, -0.57, 0), skin)

	_right_arm = _make_limb_pivot("RightArm", Vector3(0.38, 0.43, 0))
	_visual_root.add_child(_right_arm)
	_add_capsule(_right_arm, "UpperArm", 0.105, 0.62, Vector3(0, -0.24, 0), jersey)
	_add_sphere(_right_arm, "Hand", 0.105, Vector3(0, -0.57, 0), skin)

	_left_leg = _make_limb_pivot("LeftLeg", Vector3(-0.16, -0.36, 0))
	_visual_root.add_child(_left_leg)
	_add_capsule(_left_leg, "Sock", 0.115, 0.55, Vector3(0, -0.23, 0), socks)
	_add_box(_left_leg, "Boot", Vector3(0.2, 0.11, 0.34), Vector3(0, -0.47, -0.075), boots)

	_right_leg = _make_limb_pivot("RightLeg", Vector3(0.16, -0.36, 0))
	_visual_root.add_child(_right_leg)
	_add_capsule(_right_leg, "Sock", 0.115, 0.65, Vector3(0, -0.28, 0), socks)
	_add_box(_right_leg, "Boot", Vector3(0.2, 0.13, 0.34), Vector3(0, -0.61, -0.075), boots)

	# Small chest number gives the prototype a clear football-kit identity.
	_add_box(_visual_root, "ShirtNumber", Vector3(0.12, 0.18, 0.018), Vector3(0, 0.22, -0.315), trim)

func _make_limb_pivot(node_name: String, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = at
	return pivot

func _add_capsule(parent: Node3D, node_name: String, radius: float, height: float, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _add_sphere(parent: Node3D, node_name: String, radius: float, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _add_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
