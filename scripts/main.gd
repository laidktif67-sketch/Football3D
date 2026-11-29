extends Node3D

# Football3D V0.1 - playable training-ground prototype.
# Original placeholder geometry; no third-party game assets.

const FIELD_LENGTH := 36.0
const FIELD_WIDTH := 22.0
const PLAYER_SPEED := 7.0
const BALL_KICK_FORCE := 8.5

var player: CharacterBody3D
var ball: RigidBody3D
var camera: Camera3D
var score_label: Label
var goals_scored: int = 0
var move_up := false
var move_down := false
var move_left := false
var move_right := false

func _ready() -> void:
	_build_field()
	_build_player()
	_build_ball()
	_build_goal()
	_build_camera()
	_build_touch_ui()
	_add_light()

func _physics_process(delta: float) -> void:
	var direction := Vector3.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or move_up:
		direction.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or move_down:
		direction.z += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or move_left:
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or move_right:
		direction.x += 1.0

	direction = direction.normalized()
	player.velocity.x = direction.x * PLAYER_SPEED
	player.velocity.z = direction.z * PLAYER_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 20.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()

	if direction.length() > 0.05:
		player.rotation.y = atan2(-direction.x, -direction.z)

	if Input.is_key_pressed(KEY_SPACE):
		_kick_ball()

	if is_instance_valid(camera):
		var target := player.global_position + Vector3(0.0, 8.0, 10.0)
		camera.global_position = camera.global_position.lerp(target, min(delta * 5.0, 1.0))
		camera.look_at(player.global_position + Vector3(0.0, 0.8, 0.0), Vector3.UP)

func _build_field() -> void:
	var grass := _material(Color(0.12, 0.42, 0.19))
	var line_mat := _material(Color(0.92, 0.95, 0.88))
	var floor_body := StaticBody3D.new()
	floor_body.name = "GroundCollision"
	floor_body.position = Vector3(0, -0.1, 0)
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(FIELD_WIDTH, 0.2, FIELD_LENGTH)
	floor_shape.shape = floor_box
	floor_body.add_child(floor_shape)
	add_child(floor_body)
	_box("Field", Vector3(FIELD_WIDTH, 0.2, FIELD_LENGTH), Vector3(0, -0.1, 0), grass, self)
	_box("Centre line", Vector3(FIELD_WIDTH, 0.025, 0.12), Vector3(0, 0.015, 0), line_mat, self)
	_box("Left touchline", Vector3(0.12, 0.025, FIELD_LENGTH), Vector3(-FIELD_WIDTH / 2, 0.015, 0), line_mat, self)
	_box("Right touchline", Vector3(0.12, 0.025, FIELD_LENGTH), Vector3(FIELD_WIDTH / 2, 0.015, 0), line_mat, self)
	_box("Near goal line", Vector3(FIELD_WIDTH, 0.025, 0.12), Vector3(0, 0.015, FIELD_LENGTH / 2), line_mat, self)
	_box("Far goal line", Vector3(FIELD_WIDTH, 0.025, 0.12), Vector3(0, 0.015, -FIELD_LENGTH / 2), line_mat, self)
	_add_circle_mark()

func _add_circle_mark() -> void:
	var ring := MeshInstance3D.new()
	ring.name = "Centre circle"
	var torus := TorusMesh.new()
	torus.inner_radius = 2.85
	torus.outer_radius = 2.95
	ring.mesh = torus
	ring.position.y = 0.04
	ring.material_override = _material(Color(0.92, 0.95, 0.88))
	add_child(ring)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.95, 5)
	add_child(player)

	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collider.shape = capsule
	player.add_child(collider)

	var visual := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.42
	mesh.height = 1.8
	visual.mesh = mesh
	visual.material_override = _material(Color(0.08, 0.28, 0.92))
	player.add_child(visual)

func _build_ball() -> void:
	ball = RigidBody3D.new()
	ball.name = "Football"
	ball.position = Vector3(0, 0.45, 2.2)
	ball.mass = 0.45
	ball.linear_damp = 0.35
	add_child(ball)

	var collider := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = 0.34
	collider.shape = sphere_shape
	ball.add_child(collider)

	var visual := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.34
	sphere.height = 0.68
	visual.mesh = sphere
	visual.material_override = _material(Color(0.95, 0.95, 0.9))
	ball.add_child(visual)

func _build_goal() -> void:
	# A simple physical goal with a trigger volume behind the goal line.
	var origin := Vector3(0, 0, -FIELD_LENGTH / 2)
	var post_mat := _material(Color(0.94, 0.94, 0.9))
	var half_width := 3.0
	_solid_box("Goal left post", Vector3(0.16, 2.1, 0.16), origin + Vector3(-half_width, 1.05, 0), post_mat)
	_solid_box("Goal right post", Vector3(0.16, 2.1, 0.16), origin + Vector3(half_width, 1.05, 0), post_mat)
	_solid_box("Goal crossbar", Vector3(half_width * 2.0 + 0.16, 0.16, 0.16), origin + Vector3(0, 2.1, 0), post_mat)

	var goal_sensor := Area3D.new()
	goal_sensor.name = "GoalScoringArea"
	goal_sensor.position = origin + Vector3(0, 1.0, 0.45)
	var sensor_shape := CollisionShape3D.new()
	var sensor_box := BoxShape3D.new()
	sensor_box.size = Vector3(5.8, 1.8, 0.8)
	sensor_shape.shape = sensor_box
	goal_sensor.add_child(sensor_shape)
	goal_sensor.body_entered.connect(_on_goal_body_entered)
	add_child(goal_sensor)

func _on_goal_body_entered(body: Node3D) -> void:
	if body != ball:
		return
	goals_scored += 1
	if is_instance_valid(score_label):
		score_label.text = "GOALS: %d" % goals_scored
	# Defer physics-body changes until the physics query has completed.
	ball.set_deferred("linear_velocity", Vector3.ZERO)
	ball.set_deferred("angular_velocity", Vector3.ZERO)
	ball.set_deferred("global_position", Vector3(0, 0.45, 2.2))

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "FollowCamera"
	camera.position = Vector3(0, 8, 15)
	camera.current = true
	camera.fov = 70.0
	add_child(camera)
	camera.look_at(player.global_position, Vector3.UP)

func _add_light() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -25, 0)
	light.light_energy = 1.15
	add_child(light)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.7)
	env.ambient_light_energy = 0.7
	environment.environment = env
	add_child(environment)

func _build_touch_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	add_child(layer)
	_build_score_ui(layer)
	var panel := HBoxContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.position = Vector2(18, -112)
	panel.add_theme_constant_override("separation", 8)
	layer.add_child(panel)

	var left_column := VBoxContainer.new()
	panel.add_child(left_column)
	var up_button := _make_button("↑", Vector2(64, 52))
	left_column.add_child(up_button)
	_bind_hold(up_button, "move_up")
	var middle := HBoxContainer.new()
	left_column.add_child(middle)
	var left_button := _make_button("←", Vector2(64, 52))
	middle.add_child(left_button)
	_bind_hold(left_button, "move_left")
	var down_button := _make_button("↓", Vector2(64, 52))
	middle.add_child(down_button)
	_bind_hold(down_button, "move_down")
	var right_button := _make_button("→", Vector2(64, 52))
	middle.add_child(right_button)
	_bind_hold(right_button, "move_right")

	var spacer := Control.new()
	spacer.custom_minimum_size.x = 30
	panel.add_child(spacer)
	var actions := VBoxContainer.new()
	panel.add_child(actions)
	var pass_button := _make_button("PASS", Vector2(92, 48))
	actions.add_child(pass_button)
	pass_button.pressed.connect(_pass_ball)
	var shoot_button := _make_button("SHOOT", Vector2(92, 48))
	actions.add_child(shoot_button)
	shoot_button.pressed.connect(_kick_ball)

func _build_score_ui(layer: CanvasLayer) -> void:
	score_label = Label.new()
	score_label.name = "ScoreLabel"
	score_label.text = "GOALS: 0"
	score_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	score_label.offset_left = 0
	score_label.offset_top = 18
	score_label.offset_right = 0
	score_label.offset_bottom = 62
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 28)
	score_label.add_theme_color_override("font_color", Color(1, 1, 1))
	layer.add_child(score_label)

func _make_button(label_text: String, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", 18)
	return button

func _bind_hold(button: Button, flag_name: String) -> void:
	button.button_down.connect(func() -> void: set(flag_name, true))
	button.button_up.connect(func() -> void: set(flag_name, false))

func _pass_ball() -> void:
	_kick_ball_with_force(5.0)

func _kick_ball() -> void:
	_kick_ball_with_force(BALL_KICK_FORCE)

func _kick_ball_with_force(force: float) -> void:
	if not is_instance_valid(ball) or not is_instance_valid(player):
		return
	var offset := ball.global_position - player.global_position
	if offset.length() > 3.0:
		return
	var kick_direction := Vector3(offset.x, 0.18, offset.z).normalized()
	if kick_direction.length() < 0.1:
		kick_direction = Vector3.FORWARD
	ball.apply_central_impulse(kick_direction * force + Vector3.UP * force * 0.22)

func _solid_box(node_name: String, size: Vector3, at: Vector3, mat: Material) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)
	var visual := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	visual.mesh = mesh
	visual.material_override = mat
	body.add_child(visual)
	add_child(body)
	return body

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat

func _box(node_name: String, size: Vector3, at: Vector3, mat: Material, parent: Node) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = mat
	parent.add_child(instance)
	return instance
