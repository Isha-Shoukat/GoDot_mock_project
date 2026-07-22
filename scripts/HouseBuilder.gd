extends Node3D
## HouseBuilder.gd
## Attach this to the root Node3D of your House scene.
## On _ready(), procedurally builds every room (as CSGBox3D floors + wire outline)
## and places every appliance + person, using HouseData (autoload singleton).

const WALL_THICKNESS := 0.05

var debug_label: Label
var person_nodes := {} # person name (String) -> PersonMover node
var selected_person_name: String = ""
var person_buttons := {} # person name -> Button (so we can highlight the selected one)

func _ready() -> void:
	build_house()
	_setup_ui()

func _setup_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	var panel := PanelContainer.new()
	panel.position = Vector2(20, 20)
	canvas.add_child(panel)

	var vbox := VBoxContainer.new()
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "1) Click a person below:"
	title.add_theme_font_size_override("font_size", 18)
	vbox.add_child(title)

	var person_row := HBoxContainer.new()
	vbox.add_child(person_row)
	for person_name in person_nodes.keys():
		var btn := Button.new()
		btn.text = person_name
		person_row.add_child(btn)
		person_buttons[person_name] = btn
		btn.pressed.connect(_on_person_button_pressed.bind(person_name))

	var title2 := Label.new()
	title2.text = "2) Then click a room to send them there:"
	title2.add_theme_font_size_override("font_size", 18)
	vbox.add_child(title2)

	var room_grid := GridContainer.new()
	room_grid.columns = 3
	vbox.add_child(room_grid)
	for room_name in HouseData.rooms.keys():
		var rbtn := Button.new()
		rbtn.text = room_name
		room_grid.add_child(rbtn)
		rbtn.pressed.connect(_on_room_button_pressed.bind(room_name))

	debug_label = Label.new()
	debug_label.text = "Status: pick a person, then a room"
	debug_label.modulate = Color(1, 1, 0)
	vbox.add_child(debug_label)

func _on_person_button_pressed(person_name: String) -> void:
	# Un-highlight the previously selected button, highlight the new one
	if person_buttons.has(selected_person_name):
		person_buttons[selected_person_name].modulate = Color(1, 1, 1)
	selected_person_name = person_name
	person_buttons[person_name].modulate = Color(1, 1, 0)
	debug_label.text = "Status: Selected %s. Now click a room." % person_name

func _on_room_button_pressed(room_name: String) -> void:
	if selected_person_name == "":
		debug_label.text = "Status: Pick a person first!"
		return
	var marker: PersonMover = person_nodes.get(selected_person_name)
	if marker == null:
		debug_label.text = "Status: person not found!"
		return
	var target: Vector3 = HouseData.room_center(room_name)
	marker.move_to(target)
	debug_label.text = "Status: %s is walking to %s" % [selected_person_name, room_name]

func build_house() -> void:
	for room_name in HouseData.rooms.keys():
		_build_room(room_name)
		_place_appliances(room_name)
		_place_people(room_name)

func _build_room(room_name: String) -> void:
	var info: Dictionary = HouseData.rooms[room_name]
	var fp: Array = info["footprint"]
	var x0: float = fp[0]
	var y0: float = fp[1]
	var x1: float = fp[2]
	var y1: float = fp[3]
	var h: float = info["height"]
	var fz: float = HouseData.floor_z(info["floor"])
	var color: Color = info["color"]

	var width: float = x1 - x0
	var depth: float = y1 - y0

	var room_root := Node3D.new()
	room_root.name = room_name.replace(" ", "_")
	add_child(room_root)

	# Floor slab
	var floor_box := CSGBox3D.new()
	floor_box.size = Vector3(width, 0.05, depth)
	floor_box.position = Vector3(x0 + width / 2.0, fz, y0 + depth / 2.0)
	floor_box.use_collision = true
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = color
	floor_box.material = floor_mat
	room_root.add_child(floor_box)

	# Wireframe walls (visual outline only — swap for real CSGBox3D walls if you want solid walls)
	_add_outline(room_root, x0, y0, x1, y1, fz, fz + h, color)

	# Room label
	var label := Label3D.new()
	label.text = room_name
	label.position = Vector3(x0 + width / 2.0, fz + h + 0.15, y0 + depth / 2.0)
	label.modulate = color
	label.pixel_size = 0.01
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	room_root.add_child(label)

func _add_outline(parent: Node3D, x0: float, y0: float, x1: float, y1: float, z0: float, z1: float, color: Color) -> void:
	var corners_bottom: Array[Vector3] = [
		Vector3(x0, z0, y0), Vector3(x1, z0, y0),
		Vector3(x1, z0, y1), Vector3(x0, z0, y1),
	]
	var corners_top: Array[Vector3] = [
		Vector3(x0, z1, y0), Vector3(x1, z1, y0),
		Vector3(x1, z1, y1), Vector3(x0, z1, y1),
	]

	var im := ImmediateMesh.new()
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = im
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)

	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in range(4):
		var a: Vector3 = corners_bottom[i]
		var b: Vector3 = corners_bottom[(i + 1) % 4]
		im.surface_add_vertex(a)
		im.surface_add_vertex(b)
	for i in range(4):
		var a2: Vector3 = corners_top[i]
		var b2: Vector3 = corners_top[(i + 1) % 4]
		im.surface_add_vertex(a2)
		im.surface_add_vertex(b2)
	for i in range(4):
		im.surface_add_vertex(corners_bottom[i])
		im.surface_add_vertex(corners_top[i])
	im.surface_end()

func _create_appliance(type_str: String) -> Appliance:
	match type_str:
		"Heating":
			return Appliance.HeatingAppliance.new()
		"Cooling":
			return Appliance.CoolingAppliance.new()
		"Lighting":
			return Appliance.LightingAppliance.new()
		"Entertainment":
			return Appliance.EntertainmentAppliance.new()
		"Cleaning":
			return Appliance.CleaningAppliance.new()
		"Refrigeration":
			return Appliance.RefrigerationAppliance.new()
		_:
			return Appliance.new()

func _place_appliances(room_name: String) -> void:
	var specs: Array = HouseData.appliance_specs[room_name]
	if specs.is_empty():
		return
	var positions: Array = HouseData.compute_appliance_positions(room_name)

	for i in range(specs.size()):
		var spec: Dictionary = specs[i]
		var marker: Appliance = _create_appliance(spec["type"])
		marker.room_name = room_name
		marker.appliance_name = spec["name"]
		marker.wall = spec["wall"]
		marker.mount = spec["mount"]
		marker.name = "%s_%s" % [room_name.replace(" ", "_"), spec["name"].replace(" ", "_")]

		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "Mesh"
		var box := BoxMesh.new()
		box.size = Vector3(0.12, 0.12, 0.12)
		mesh_instance.mesh = box
		marker.add_child(mesh_instance)

		var label := Label3D.new()
		label.name = "Label3D"
		label.text = spec["name"]
		label.position = Vector3(0, 0.15, 0)
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.add_child(label)

		add_child(marker)
		marker.position = positions[i]

func _place_people(room_name: String) -> void:
	var info: Dictionary = HouseData.rooms[room_name]
	var people: Array = info["people"]
	if people.is_empty():
		return
	var positions: Array = HouseData.compute_people_positions(room_name)

	for i in range(people.size()):
		var marker := PersonMover.new()
		marker.name = "Person_%s" % people[i]
		marker.speed = 1.2
		add_child(marker)
		marker.position = positions[i]
		person_nodes[people[i]] = marker

		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "Mesh"
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.08
		capsule.height = 0.35
		mesh_instance.mesh = capsule
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.61, 0.35, 0.71, 1)
		mesh_instance.set_surface_override_material(0, mat)
		marker.add_child(mesh_instance)

		var label := Label3D.new()
		label.text = people[i]
		label.position = Vector3(0, 0.3, 0)
		label.pixel_size = 0.008
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marker.add_child(label)
