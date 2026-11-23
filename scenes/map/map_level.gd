class_name MapLevel
extends Resource
## One stop on the world map. Positions are fractions of the map image, so
## markers stay on their landmarks at any screen size.

enum Difficulty { EASY, MEDIUM, HARD }

@export var id: StringName
@export var title: String
## The lesson theme shown on the side panel.
@export var subject: String
@export_multiline var description: String
@export var map_position: Vector2
@export var difficulty: Difficulty = Difficulty.EASY
@export var reward_coins: int = 10
@export var lesson_count: int = 3
## Empty until the level is built. The panel shows "Coming soon" instead.
@export_file("*.tscn") var scene_path: String
