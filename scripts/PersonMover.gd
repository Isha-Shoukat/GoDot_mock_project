extends Node3D
class_name PersonMover
## Attach to a person marker Node3D. Call move_to(position) to send them walking
## there (including changing floors/height). Automatically changes color while
## moving (prominent orange) and back to normal (purple) once arrived.
## Requires a child MeshInstance3D named "Mesh" with a StandardMaterial3D
## surface override (HouseBuilder sets this up automatically).

const IDLE_COLOR := Color(0.61, 0.35, 0.71, 1)   # normal purple
const MOVING_COLOR := Color(1.0, 0.25, 0.05, 1)  # bright orange-red while walking

@export var speed: float = 1.2

var target_position: Vector3 = Vector3.INF
var is_selected: bool = false
var _was_moving: bool = false

@onready var mesh: MeshInstance3D = get_node_or_null("Mesh")

func _process(delta: float) -> void:
	var is_moving: bool = target_position != Vector3.INF

	# Detect state transitions (idle -> moving, moving -> idle) and update color once
	if is_moving and not _was_moving:
		_set_color(MOVING_COLOR)
	elif not is_moving and _was_moving:
		_set_color(IDLE_COLOR)
	_was_moving = is_moving

	if not is_moving:
		return

	var to_target: Vector3 = target_position - position
	var dist: float = to_target.length()

	if dist < 0.05:
		position = target_position
		target_position = Vector3.INF
	else:
		var move: Vector3 = to_target.normalized() * speed * delta
		position += move
		# Face the direction of travel (rotate around Y only, ignore vertical component)
		var flat_move := Vector3(move.x, 0.0, move.z)
		if flat_move.length() > 0.001:
			look_at(position + flat_move, Vector3.UP)


## Send this person walking to a world position. Changes floors/height too if needed.
func move_to(pos: Vector3) -> void:
	target_position = pos


## Highlights (or unhighlights) this person, e.g. when selected in the UI.
func set_selected(selected: bool) -> void:
	is_selected = selected
	if is_selected:
		_set_color(Color(1.0, 0.9, 0.2, 1)) # yellow highlight
	elif target_position != Vector3.INF:
		_set_color(MOVING_COLOR)
	else:
		_set_color(IDLE_COLOR)


func _set_color(c: Color) -> void:
	if mesh == null:
		return
	var mat: StandardMaterial3D = mesh.get_surface_override_material(0)
	if mat == null:
		return
	mat.albedo_color = c
	mat.emission_enabled = true
	mat.emission = c
