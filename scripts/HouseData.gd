extends Node
## HouseData.gd
## Autoload singleton — same layout/dimensions as the Streamlit Smart Home Digital Twin.
## Coordinates match the original (x0, y0, x1, y1) footprints exactly (in meters).

const ROOMS_HEIGHT: float = 3.0
const FLOOR_HEIGHT: float = 3.2

const MOUNT_HEIGHT_RATIO := {
	"floor": 0.03,
	"counter": 0.15,
	"wall": 0.55,
	"ceiling": 0.92,
}

const WALL_MARGIN: float = 0.08

# room_name -> { footprint: [x0,y0,x1,y1], height, color(Color), floor(int), people: [String] }
var rooms := {
	"Kitchen": {
		"footprint": [0.0, 1.0, 0.6, 2.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#e74c3c"),
		"people": [],
		"floor": 1,
	},
	"Entrance": {
		"footprint": [0.0, 2.0, 1.0, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#3d4141"),
		"people": [],
		"floor": 1,
	},
	"Stairs 1F": {
		"footprint": [1.0, 2.0, 1.4, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#7f8c8d"),
		"people": [],
		"floor": 1,
	},
	"Lavatory": {
		"footprint": [1.4, 2.0, 1.8, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#74beb0"),
		"people": [],
		"floor": 1,
	},
	"Utility Room": {
		"footprint": [1.8, 2.0, 2.8, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#2ecc71"),
		"people": [],
		"floor": 1,
	},
	"Hallway": {
		"footprint": [0.6, 1.0, 2.0, 2.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#bdc3c7"),
		"people": [],
		"floor": 1,
	},
	"Shower Room": {
		"footprint": [2.0, 1.0, 2.8, 2.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#5dade2"),
		"people": [],
		"floor": 1,
	},
	"Living Room": {
		"footprint": [0.0, 0.0, 2.0, 1.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#f1c40f"),
		"people": [],
		"floor": 1,
	},
	"Japanese Room": {
		"footprint": [2.0, 0.0, 2.8, 1.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#043758"),
		"people": ["Girl", "Boy"],
		"floor": 1,
	},
	"Spare Room": {
		"footprint": [0.0, 1.0, 1.0, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#9b59b6"),
		"people": [],
		"floor": 2,
	},
	"Master Bedroom": {
		"footprint": [0.0, 0.0, 1.6, 1.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#2ecc71"),
		"people": ["Mother", "Father"],
		"floor": 2,
	},
	"Bedroom A": {
		"footprint": [1.6, 0.0, 2.8, 1.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#3498db"),
		"people": [],
		"floor": 2,
	},
	"Bedroom B": {
		"footprint": [1.4, 1.0, 2.8, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#e67e22"),
		"people": [],
		"floor": 2,
	},
	"Stairs 2F": {
		"footprint": [1.0, 2.0, 1.4, 3.0],
		"height": ROOMS_HEIGHT,
		"color": Color("#7f8c8d"),
		"people": [],
		"floor": 2,
	},
}

# room_name -> Array of appliance dicts: { type, name, wall, mount }
# "type" matches the appliance class names used by ApplianceFactory.gd
var appliance_specs := {
	"Kitchen": [
		{"type": "Heating", "name": "Toaster", "wall": "south", "mount": "counter"},
		{"type": "Heating", "name": "Coffee Maker", "wall": "south", "mount": "counter"},
		{"type": "Heating", "name": "Electric Cooker", "wall": "south", "mount": "counter"},
		{"type": "Heating", "name": "Electric Kettle", "wall": "south", "mount": "counter"},
		{"type": "Heating", "name": "Smart Oven", "wall": "west", "mount": "wall"},
		{"type": "Heating", "name": "Electric Stove", "wall": "west", "mount": "counter"},
		{"type": "Refrigeration", "name": "Smart Refrigerator", "wall": "east", "mount": "wall"},
		{"type": "Lighting", "name": "Smart Lights", "wall": "center", "mount": "ceiling"},
	],
	"Utility Room": [
		{"type": "Cleaning", "name": "Smart Washing Machine", "wall": "west", "mount": "floor"},
	],
	"Living Room": [
		{"type": "Cooling", "name": "AC", "wall": "north", "mount": "wall"},
		{"type": "Entertainment", "name": "TV", "wall": "south", "mount": "wall"},
		{"type": "Cleaning", "name": "Vacuum Cleaner", "wall": "center", "mount": "floor"},
		{"type": "Lighting", "name": "Smart Bulb", "wall": "center", "mount": "ceiling"},
	],
	"Japanese Room": [
		{"type": "Cooling", "name": "AC", "wall": "north", "mount": "wall"},
		{"type": "Entertainment", "name": "TV", "wall": "south", "mount": "wall"},
		{"type": "Lighting", "name": "Smart Bulb", "wall": "center", "mount": "ceiling"},
	],
	"Master Bedroom": [
		{"type": "Cooling", "name": "AC", "wall": "north", "mount": "wall"},
		{"type": "Entertainment", "name": "TV", "wall": "south", "mount": "wall"},
		{"type": "Lighting", "name": "Smart Bulb", "wall": "center", "mount": "ceiling"},
	],
	"Entrance": [],
	"Stairs 1F": [],
	"Lavatory": [],
	"Hallway": [],
	"Shower Room": [],
	"Stairs 2F": [],
	"Bedroom A": [],
	"Bedroom B": [],
	"Spare Room": [],
}

const ROLE_PRIORITY := {
	"Father": 3,
	"Mother": 3,
	"Boy": 1,
	"Girl": 1,
}

const AGE_GROUP_MAP := {
	"Father": "Adult",
	"Mother": "Adult",
	"Boy": "Child",
	"Girl": "Child",
}


## Returns the world-space floor Z offset for a given floor number (1 or 2)
func floor_z(floor_number: int) -> float:
	return float(floor_number - 1) * FLOOR_HEIGHT


## Computes wall-hugging positions for every appliance in a room, mirroring
## the compute_positions() layout algorithm from the Streamlit app.
func compute_appliance_positions(room_name: String) -> Array:
	var info: Dictionary = rooms[room_name]
	var footprint: Array = info["footprint"]
	var x0: float = footprint[0]
	var y0: float = footprint[1]
	var x1: float = footprint[2]
	var y1: float = footprint[3]
	var h: float = info["height"]
	var appliances: Array = appliance_specs[room_name]

	var by_wall := {}
	for i in range(appliances.size()):
		var wall: String = appliances[i]["wall"]
		if not by_wall.has(wall):
			by_wall[wall] = []
		by_wall[wall].append(i)

	var positions := []
	positions.resize(appliances.size())

	for wall in by_wall.keys():
		var idxs: Array = by_wall[wall]
		var n: int = idxs.size()
		for slot in range(n):
			var idx: int = idxs[slot]
			var frac: float = float(slot + 1) / float(n + 1)
			var x: float
			var y: float

			match wall:
				"north":
					x = x0 + frac * (x1 - x0)
					y = y1 - WALL_MARGIN
				"south":
					x = x0 + frac * (x1 - x0)
					y = y0 + WALL_MARGIN
				"east":
					x = x1 - WALL_MARGIN
					y = y0 + frac * (y1 - y0)
				"west":
					x = x0 + WALL_MARGIN
					y = y0 + frac * (y1 - y0)
				_:
					var cols: int = max(1, round(sqrt(n)))
					var row: int = slot / cols
					var col: int = slot % cols
					var rows: int = ceil(float(n) / float(cols))
					x = x0 + (x1 - x0) * float(col + 1) / float(cols + 1)
					y = y0 + (y1 - y0) * float(row + 1) / float(rows + 1)

			var mount: String = appliances[idx]["mount"]
			var fz: float = floor_z(info["floor"])
			var z: float = fz + MOUNT_HEIGHT_RATIO[mount] * h

			positions[idx] = Vector3(x, z, y) # Note: Godot Y-up, so world Y = height (z in original)

	return positions


## Computes positions for people standing in a room, mirroring people_positions()
func compute_people_positions(room_name: String) -> Array:
	var info: Dictionary = rooms[room_name]
	var footprint: Array = info["footprint"]
	var x0: float = footprint[0]
	var y0: float = footprint[1]
	var x1: float = footprint[2]
	var y1: float = footprint[3]
	var people: Array = info["people"]
	var n: int = people.size()
	var coords := []

	for i in range(n):
		var frac: float = float(i + 1) / float(n + 1)
		var x: float = x0 + frac * (x1 - x0)
		var y: float = (y0 + y1) / 2.0
		var fz: float = floor_z(info["floor"])
		var z: float = fz + 0.10
		coords.append(Vector3(x, z, y))

	return coords


## Returns the center world position of a room (for simple UI-based movement)
func room_center(room_name: String) -> Vector3:
	var info: Dictionary = rooms[room_name]
	var fp: Array = info["footprint"]
	var x0: float = fp[0]
	var y0: float = fp[1]
	var x1: float = fp[2]
	var y1: float = fp[3]
	var fz: float = floor_z(info["floor"])
	return Vector3((x0 + x1) / 2.0, fz + 0.10, (y0 + y1) / 2.0)


## Computes 2 patrol waypoints (start/end of a short walk) for each person
## in a room, so they can walk back and forth. Keeps a margin from the walls.
func compute_person_waypoints(room_name: String) -> Array:
	var info: Dictionary = rooms[room_name]
	var footprint: Array = info["footprint"]
	var x0: float = footprint[0]
	var y0: float = footprint[1]
	var x1: float = footprint[2]
	var y1: float = footprint[3]
	var people: Array = info["people"]
	var n: int = people.size()
	var fz: float = floor_z(info["floor"])
	var z: float = fz + 0.10

	var margin: float = 0.15
	var all_waypoints := []

	for i in range(n):
		# Each person gets their own lane (a horizontal strip) to avoid overlap
		var lane_frac: float = float(i + 1) / float(n + 1)
		var lane_y: float = y0 + lane_frac * (y1 - y0)
		lane_y = clamp(lane_y, y0 + margin, y1 - margin)

		var point_a := Vector3(x0 + margin, z, lane_y)
		var point_b := Vector3(x1 - margin, z, lane_y)
		all_waypoints.append([point_a, point_b])

	return all_waypoints
