extends Node3D
class_name Appliance
## Base appliance class — mirrors the Python `Appliance` base class.
## Attach this script (or a subclass) to a Node3D that has a MeshInstance3D child named "Mesh".

@export var room_name: String = ""
@export var appliance_name: String = ""
@export var wall: String = ""
@export var mount: String = ""

var status: bool = false

signal state_changed(is_on: bool)

func _ready() -> void:
	_update_visual()

func turn_on() -> void:
	status = true
	_update_visual()
	state_changed.emit(status)

func turn_off() -> void:
	status = false
	_update_visual()
	state_changed.emit(status)

func toggle() -> bool:
	if status:
		turn_off()
	else:
		turn_on()
	return status

func status_text() -> String:
	return "ON" if status else "OFF"

func get_extra_info() -> String:
	return ""

func control_type() -> String:
	return ""

func _update_visual() -> void:
	var mesh: MeshInstance3D = get_node_or_null("Mesh")
	if mesh == null:
		return
	var mat: StandardMaterial3D = mesh.get_surface_override_material(0)
	if mat == null:
		mat = StandardMaterial3D.new()
		mesh.set_surface_override_material(0, mat)
	mat.emission_enabled = status
	mat.emission = Color("#2ecc71") if status else Color("#34495e")
	mat.albedo_color = Color("#2ecc71") if status else Color("#34495e")


class HeatingAppliance extends Appliance:
	var max_temp: float = 200.0
	var temperature: float = 0.0

	func turn_on() -> void:
		super.turn_on()
		temperature = max_temp

	func turn_off() -> void:
		super.turn_off()
		temperature = 0.0

	func set_temperature(temp: float) -> void:
		temperature = clamp(temp, 0.0, max_temp)
		status = temperature > 0.0
		_update_visual()

	func get_extra_info() -> String:
		return "%d°C" % temperature if status else ""

	func control_type() -> String:
		return "heat_temperature"


class CoolingAppliance extends Appliance:
	var target_temp: float = 24.0

	func set_temperature(temp: float) -> void:
		target_temp = clamp(temp, 16.0, 30.0)

	func get_extra_info() -> String:
		return "Set to %d°C" % target_temp if status else ""

	func control_type() -> String:
		return "temperature"


class LightingAppliance extends Appliance:
	var brightness: float = 0.0

	func turn_on() -> void:
		super.turn_on()
		brightness = 100.0

	func turn_off() -> void:
		super.turn_off()
		brightness = 0.0

	func dim(level: float) -> void:
		brightness = clamp(level, 0.0, 100.0)
		status = brightness > 0.0
		_update_visual()

	func get_extra_info() -> String:
		return "Brightness %d%%" % brightness if status else ""

	func control_type() -> String:
		return "brightness"


class EntertainmentAppliance extends Appliance:
	var volume: float = 20.0

	func set_volume(v: float) -> void:
		volume = clamp(v, 0.0, 100.0)

	func get_extra_info() -> String:
		return "Volume %d%%" % volume if status else ""

	func control_type() -> String:
		return "volume"


class CleaningAppliance extends Appliance:
	var battery: float = 100.0

	func turn_on() -> void:
		if battery <= 0.0:
			status = false
			return
		super.turn_on()
		battery = max(0.0, battery - 10.0)

	func get_extra_info() -> String:
		return "Battery %d%%" % battery


class RefrigerationAppliance extends Appliance:
	var target_temp: float = 4.0

	func _ready() -> void:
		status = true
		super._ready()

	func turn_off() -> void:
		pass # Always on, matches Python behaviour

	func get_extra_info() -> String:
		return "%d°C (always on)" % target_temp
