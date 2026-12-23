class_name Player
extends CharacterBody2D

## Emitted when an automatic walk ends. False if it was cancelled or blocked.
signal walk_ended(reached: bool)

const TouchStick = preload("res://scenes/player/touch_stick.gd")
const DIRECTION_ANGLE := TAU / 8.0
const DIRECTIONS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const FOOTSTEP_FRAMES := [1, 5]
## How close counts as there.
const REACH := 40.0
const STUCK_TIME := 0.5

@export var walk_speed: float = 320.0
## Pixels per second squared. Full speed arrives in just under a fifth of a second.
@export var acceleration: float = 1800.0
@export var deceleration: float = 2400.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var footsteps: AudioStreamPlayer2D = $Footsteps
@onready var touch_stick: TouchStick = $TouchControls/Stick

var facing := 2
var walking := false
var changing_animation := false

var _path := PackedVector2Array()
var _reachable := false
var _look_at := Vector2.ZERO
var _stuck_for := 0.0


## The player, if they are here and able to walk. Null in close-ups, which
## pause the scene underneath.
static func active(tree: SceneTree) -> Player:
	var player := tree.get_first_node_in_group(&"player") as Player
	return player if player and player.can_process() else null


func _ready() -> void:
	add_to_group(&"player")
	sprite.frame_changed.connect(_on_frame_changed)
	# A scene with the player in it is where the profile resumes.
	if owner:
		Profiles.current.visit(owner.scene_file_path)


## Walks around the furniture to a point, then faces `look_at_point`. Returns
## true on arrival. Moving by hand cancels it.
func walk_to(point: Vector2, look_at_point: Vector2) -> bool:
	_end_walk(false)
	_look_at = look_at_point
	if global_position.distance_to(point) <= REACH:
		_face(look_at_point - global_position)
		return true
	_path = NavigationServer2D.map_get_path(get_world_2d().navigation_map, global_position, point, true)
	if _path.is_empty():
		shake_head()
		return false
	_reachable = _path[-1].distance_to(point) <= REACH
	_stuck_for = 0.0
	return await walk_ended


## A gentle no, for an item that doesn't help or a place out of reach.
func shake_head() -> void:
	var tween := create_tween()
	for x: float in [7.0, -7.0, 5.0, -5.0, 0.0]:
		tween.tween_property(sprite, "offset:x", x, 0.08)


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if direction.is_zero_approx():
		direction = touch_stick.direction

	if not direction.is_zero_approx():
		_end_walk(false)
	if not _path.is_empty():
		_follow_path(delta)
		_animate()
		return

	var target := Vector2.ZERO
	if not direction.is_zero_approx():
		_face(direction)
		target = Vector2.RIGHT.rotated(facing * DIRECTION_ANGLE) * walk_speed
	# Ease into and out of a walk so starts and stops don't snap.
	var rate := acceleration if not target.is_zero_approx() else deceleration
	velocity = velocity.move_toward(target, rate * delta)
	move_and_slide()
	_animate()


func _follow_path(delta: float) -> void:
	var speed := move_toward(velocity.length(), walk_speed, acceleration * delta)
	while not _path.is_empty() and global_position.distance_to(_path[0]) <= maxf(speed * delta, 2.0):
		_path.remove_at(0)
	if _path.is_empty():
		var reachable := _reachable
		_finish_walk(reachable)
		if not reachable:
			shake_head()
		return
	var direction := global_position.direction_to(_path[0])
	_face(direction)
	velocity = direction * speed
	move_and_slide()
	_stuck_for = _stuck_for + delta if get_position_delta().length() < speed * delta * 0.2 else 0.0
	if _stuck_for > STUCK_TIME:
		_end_walk(false)
		shake_head()


## Does nothing when no walk is under way.
func _end_walk(reached: bool) -> void:
	if not _path.is_empty():
		_finish_walk(reached)


func _finish_walk(reached: bool) -> void:
	_path.clear()
	if reached:
		velocity = Vector2.ZERO
		_face(_look_at - global_position)
	walk_ended.emit(reached)


func _face(direction: Vector2) -> void:
	facing = posmod(roundi(direction.angle() / DIRECTION_ANGLE), DIRECTIONS.size())


func _animate() -> void:
	var was_walking := walking
	walking = get_position_delta().length_squared() > 0.01
	var prefix := "walk_" if walking else "idle_"
	var animation := StringName(prefix + DIRECTIONS[facing])
	if sprite.animation == animation:
		return

	var frame := sprite.frame
	var progress := sprite.frame_progress
	changing_animation = true
	sprite.play(animation)
	if walking and was_walking:
		sprite.set_frame_and_progress(frame, progress)
	changing_animation = false


func _on_frame_changed() -> void:
	if walking and not changing_animation and sprite.frame in FOOTSTEP_FRAMES:
		footsteps.pitch_scale = randf_range(0.94, 1.06)
		footsteps.play()
