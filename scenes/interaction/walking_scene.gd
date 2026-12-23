class_name WalkingScene
extends Node2D
## Base for scenes the player walks around in. Works out where they can walk
## and brings back items they put down here earlier.

const PICKUP := preload("res://scenes/interaction/pickup.tscn")
## A little wider than the player's footprint, so paths clear the furniture.
const CLEARANCE := 27.0

## The floor, including the walls around it. Static bodies are cut out.
@export var walk_area := Rect2(0, 0, 1280, 720)


func _ready() -> void:
	_map_floor()
	for entry in Profiles.current.put_down:
		if entry.scene == scene_file_path:
			_place(entry)


## Takes the whole stack out of the backpack and leaves it at the player's feet.
func put_down(item: StringName) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player:
		var entry := Profiles.current.put_down_item(item, scene_file_path, player.global_position)
		if not entry.is_empty():
			_place(entry)


func _place(entry: Dictionary) -> void:
	var item := Item.find(entry.item)
	if item == null:
		return
	var pickup := PICKUP.instantiate() as Pickup
	pickup.item = item
	pickup.count = entry.count
	pickup.put_down = entry
	add_child(pickup)
	pickup.global_position = entry.position


func _map_floor() -> void:
	var polygon := NavigationPolygon.new()
	polygon.agent_radius = CLEARANCE
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	polygon.parsed_collision_mask = 1
	polygon.add_outline(PackedVector2Array([
		walk_area.position,
		Vector2(walk_area.end.x, walk_area.position.y),
		walk_area.end,
		Vector2(walk_area.position.x, walk_area.end.y),
	]))
	var geometry := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(polygon, geometry, self)
	NavigationServer2D.bake_from_source_geometry_data(polygon, geometry)
	var region := NavigationRegion2D.new()
	region.name = &"Floor"
	region.navigation_polygon = polygon
	add_child(region)
