extends Camera3D
## Attach to Camera3D. Orbits around the center of the house using ONLY the
## keyboard (no mouse needed at all — avoids any mouse-capture/focus issues).
##
## Controls:
##   LEFT / RIGHT arrow  = orbit around the house (yaw)
##   UP / DOWN arrow     = orbit up/down (pitch)
##   PAGE UP / PAGE DOWN = zoom in/out

@export var target: Vector3 = Vector3(1.4, 0.0, 1.5) # approx. center of the house
@export var distance: float = 9.0
@export var yaw_degrees: float = 0.0
@export var pitch_degrees: float = 30.0 # positive = camera above the house looking down
@export var orbit_speed: float = 60.0 # degrees per second
@export var zoom_speed: float = 4.0   # units per second

func _ready() -> void:
	_update_position()

func _process(delta: float) -> void:
	var changed := false

	if Input.is_key_pressed(KEY_LEFT):
		yaw_degrees += orbit_speed * delta
		changed = true
	if Input.is_key_pressed(KEY_RIGHT):
		yaw_degrees -= orbit_speed * delta
		changed = true
	if Input.is_key_pressed(KEY_UP):
		pitch_degrees = clamp(pitch_degrees + orbit_speed * delta, 5.0, 85.0)
		changed = true
	if Input.is_key_pressed(KEY_DOWN):
		pitch_degrees = clamp(pitch_degrees - orbit_speed * delta, 5.0, 85.0)
		changed = true
	if Input.is_key_pressed(KEY_PAGEUP):
		distance = max(1.0, distance - zoom_speed * delta)
		changed = true
	if Input.is_key_pressed(KEY_PAGEDOWN):
		distance += zoom_speed * delta
		changed = true

	if changed:
		_update_position()

func _update_position() -> void:
	var yaw_rad: float = deg_to_rad(yaw_degrees)
	var pitch_rad: float = deg_to_rad(pitch_degrees)

	var offset := Vector3(
		distance * cos(pitch_rad) * sin(yaw_rad),
		distance * sin(pitch_rad),
		distance * cos(pitch_rad) * cos(yaw_rad)
	)

	position = target + offset
	look_at(target, Vector3.UP)
