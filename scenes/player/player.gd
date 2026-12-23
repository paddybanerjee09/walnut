extends CharacterBody2D

const TouchStick = preload("res://scenes/player/touch_stick.gd")
const DIRECTION_ANGLE := TAU / 8.0
const DIRECTIONS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
const FOOTSTEP_FRAMES := [1, 5]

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


func _ready() -> void:
	sprite.frame_changed.connect(_on_frame_changed)
	# A scene with the player in it is where the profile resumes.
	if owner:
		Profiles.current.visit(owner.scene_file_path)


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if direction.is_zero_approx():
		direction = touch_stick.direction

	var target := Vector2.ZERO
	if not direction.is_zero_approx():
		facing = posmod(roundi(direction.angle() / DIRECTION_ANGLE), DIRECTIONS.size())
		target = Vector2.RIGHT.rotated(facing * DIRECTION_ANGLE) * walk_speed
	# Ease into and out of a walk so starts and stops don't snap.
	var rate := acceleration if not target.is_zero_approx() else deceleration
	velocity = velocity.move_toward(target, rate * delta)
	move_and_slide()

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
