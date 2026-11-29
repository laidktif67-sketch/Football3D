extends Camera3D
class_name FootballFollowCamera

@export var follow_offset := Vector3(0.0, 8.0, 10.0)
@export_range(0.1, 20.0, 0.1) var follow_smoothing := 5.0
@export_range(40.0, 100.0, 1.0) var camera_fov := 70.0

var target: Node3D

func _ready() -> void:
	current = true
	fov = camera_fov

func set_target(value: Node3D) -> void:
	target = value
	if is_instance_valid(target):
		global_position = target.global_position + follow_offset
		look_at(target.global_position + Vector3(0.0, 0.8, 0.0), Vector3.UP)

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var desired_position := target.global_position + follow_offset
	global_position = global_position.lerp(desired_position, min(delta * follow_smoothing, 1.0))
	look_at(target.global_position + Vector3(0.0, 0.8, 0.0), Vector3.UP)
