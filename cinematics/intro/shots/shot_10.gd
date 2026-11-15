extends Control

signal finished

const FRAME_SIZE := Vector2(1280, 720)
const VillageStage = preload("res://cinematics/intro/shots/village_stage.gd")

@export var play_ambience_preview := true

@onready var frame: Control = $Frame
@onready var stage: VillageStage = $Frame/VillageStage
@onready var fade: ColorRect = $Frame/Fade
@onready var ambience: AudioStreamPlayer = $Ambience


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	stage.land_owl()
	_zoom_on_owl(2.22)
	if play_ambience_preview:
		ambience.play(55.0)
		create_tween().tween_property(ambience, "volume_db", -28.0, 4.0).from(4.0)
	var shot := create_tween().set_parallel()
	shot.tween_method(_zoom_on_owl, 2.22, 2.66, 2.5).set_trans(Tween.TRANS_SINE)
	shot.tween_property(fade, "modulate:a", 1.0, 0.5).set_delay(3.5)
	shot.tween_callback(finished.emit).set_delay(4.0)


func _zoom_on_owl(zoom: float) -> void:
	stage.scale = Vector2.ONE * zoom
	stage.position = Vector2(664, 312) - VillageStage.OWL_HEAD * zoom


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5
