extends Node3D

# Football3D V0.2 - modular training-ground foundation.
# Gameplay components live in dedicated scripts under scripts/.

const FIELD_LENGTH := 36.0
const FIELD_WIDTH := 22.0
const BALL_KICK_FORCE := 8.5
const PASS_FORCE := 5.0

const PLAYER_SCRIPT = preload("res://scripts/player/player_controller.gd")
const BALL_SCRIPT = preload("res://scripts/ball/football.gd")
const CAMERA_SCRIPT = preload("res://scripts/camera/follow_camera.gd")

var player: CharacterBody3D
var ball: RigidBody3D
var camera: Camera3D

func _ready() -> void:
	_build_field()
	_build_player()
	_build_ball()
	_build_camera()
	_build_touch_ui()
	_add_light()

func _unhandled_input(event: InputEvent) -> void:
	# Handle a single key-down event; key repeat must not trigger extra kicks.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_kick_ball(BALL_KICK_FORCE)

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
	_build_goal_at(Vector3(0, 0, -FIELD_LENGTH / 2))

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
	player = PLAYER_SCRIPT.new() as CharacterBody3D
	player.name = "Player"
	player.position = Vector3(0, 0.95, 5)
	add_child(player)

func _build_ball() -> void:
	ball = BALL_SCRIPT.new() as RigidBody3D
	ball.name = "Football"
	ball.position = Vector3(0, 0.45, 2.2)
	add_child(ball)

func _build_goal_at(origin: Vector3) -> void:
	var post_mat := _material(Color(0.94, 0.94, 0.9))
	var half_width := 3.0
	_box("Goal left post", Vector3(0.16, 2.1, 0.16), origin + Vector3(-half_width, 1.05, 0), post_mat, self)
	_box("Goal right post", Vector3(0.16, 2.1, 0.16), origin + Vector3(half_width, 1.05, 0), post_mat, self)
	_box("Goal crossbar", Vector3(half_width * 2.0 + 0.16, 0.16, 0.16), origin + Vector3(0, 2.1, 0), post_mat, self)

func _build_camera() -> void:
	camera = CAMERA_SCRIPT.new() as Camera3D
	camera.name = "FollowCamera"
	add_child(camera)
	camera.call("set_target", player)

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
	var panel := HBoxContainer.new()
	panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	panel.position = Vector2(18, -112)
	panel.add_theme_constant_override("separation", 8)
	layer.add_child(panel)

	var left_column := VBoxContainer.new()
	panel.add_child(left_column)
	var up_button := _make_button("↑", Vector2(64, 52))
	left_column.add_child(up_button)
	_bind_hold(up_button, "up")
	var middle := HBoxContainer.new()
	left_column.add_child(middle)
	var left_button := _make_button("←", Vector2(64, 52))
	middle.add_child(left_button)
	_bind_hold(left_button, "left")
	var down_button := _make_button("↓", Vector2(64, 52))
	middle.add_child(down_button)
	_bind_hold(down_button, "down")
	var right_button := _make_button("→", Vector2(64, 52))
	middle.add_child(right_button)
	_bind_hold(right_button, "right")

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
	shoot_button.pressed.connect(func() -> void: _kick_ball(BALL_KICK_FORCE))

func _make_button(label_text: String, button_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", 18)
	return button

func _bind_hold(button: Button, direction_name: String) -> void:
	button.button_down.connect(func() -> void: player.call("set_touch_direction", direction_name, true))
	button.button_up.connect(func() -> void: player.call("set_touch_direction", direction_name, false))

func _pass_ball() -> void:
	_kick_ball(PASS_FORCE)

func _kick_ball(force: float) -> void:
	if not is_instance_valid(ball) or not is_instance_valid(player):
		return
	ball.call("kick_from", player.global_position, force)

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
