extends Control

const OPENING := preload("res://cinematics/intro/shots/shot_00.tscn")
const SHOTS: Array[String] = [
	"res://cinematics/intro/shots/shot_01.tscn",
	"res://cinematics/intro/shots/shot_02.tscn",
	"res://cinematics/intro/shots/shot_03.tscn",
	"res://cinematics/intro/shots/shot_04.tscn",
	"res://cinematics/intro/shots/shot_05.tscn",
	"res://cinematics/intro/shots/shot_07.tscn",
	"res://cinematics/intro/shots/shot_08.tscn",
	"res://cinematics/intro/shots/shot_09.tscn",
	"res://cinematics/intro/shots/shot_10.tscn",
	"res://cinematics/intro/shots/shot_11.tscn",
]
const SKY_INDEX := 5
const OWL_GAZE_INDEX := 8
const TREEHOUSE := "res://scenes/treehouse.tscn"
const TITLE := "res://scenes/titlescreen.tscn"
# Cuts between places that don't connect on screen dip through black. Keys are
# the index of the incoming entry in SHOTS (SHOTS.size() is the treehouse).
# Shots that already end on black set fade_out to 0.0 and only fade back up.
const BLACK_DIPS := {
	0: {"fade_out": 0.5, "fade_in": 0.7},  # Valley doorway -> Player at the desk.
	5: {"fade_out": 0.0, "fade_in": 0.8},  # Shot 5's rear door -> overcast sky.
	6: {"fade_out": 0.5, "fade_in": 0.7},  # Player's worried face -> village entrance.
	10: {"fade_out": 0.0, "fade_in": 0.9},  # Shot 11's closing black -> playable treehouse.
}

var title_music_position := -1.0
var title_prompt_alpha := 1.0

@onready var festival: AudioStreamPlayer = $Festival
@onready var ominous: AudioStreamPlayer = $Ominous


func _ready() -> void:
	_play_shot(-1, OPENING)


func _play_shot(index: int, scene: PackedScene) -> void:
	# Open the next resource while this shot is visible. With subthreads off,
	# decompression doesn’t fan out across the same cores as rendering.
	var next_index := index + 1
	var next_path := SHOTS[next_index] if next_index < SHOTS.size() else TREEHOUSE
	var requested := ResourceLoader.load_threaded_request(next_path, "PackedScene")
	var shot := scene.instantiate() as Control
	if index == -1:
		shot.title_music_position = title_music_position
		shot.title_prompt_alpha = title_prompt_alpha
	if index == 0:
		festival.stream = (shot.get_node(^"Festival") as AudioStreamPlayer).stream
		festival.play(8.0)
	if index >= 0 and index <= 2:
		shot.play_festival_preview = false
	if index == 3:
		festival.stop()
	if index >= SKY_INDEX and index <= OWL_GAZE_INDEX:
		shot.play_ambience_preview = false
	if index == SKY_INDEX:
		ominous.stream = (shot.get_node(^"Ambience") as AudioStreamPlayer).stream
		ominous.play()
		create_tween().tween_property(ominous, "volume_db", 4.0, 2.0).from(-32.0)
	if index == OWL_GAZE_INDEX:
		create_tween().tween_property(ominous, "volume_db", -40.0, 4.0)
	if index == OWL_GAZE_INDEX + 1:
		ominous.stop()
	shot.connect(&"finished", _advance.bind(next_index, shot, next_path, requested), CONNECT_ONE_SHOT)
	add_child(shot)


func _advance(index: int, previous: Control, path: String, requested: Error) -> void:
	# Keep the last frame up if a slow device is still reading the next shot.
	var scene: PackedScene
	if requested == OK:
		var status := ResourceLoader.load_threaded_get_status(path)
		while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
			status = ResourceLoader.load_threaded_get_status(path)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			scene = ResourceLoader.load_threaded_get(path) as PackedScene
	if scene == null:
		push_error("Unable to load the next intro scene: %s" % path)
		SceneFader.fade_from_black(0.0)
		get_tree().change_scene_to_file(TITLE)
		return
	var dip: Dictionary = BLACK_DIPS.get(index, {})
	if not dip.is_empty():
		if dip.fade_out > 0.0:
			await SceneFader.fade_to_black(dip.fade_out)
		else:
			SceneFader.cover()
	if index == SHOTS.size():
		var result := get_tree().change_scene_to_packed(scene)
		if result != OK:
			push_error("Unable to enter the treehouse after the intro: %s" % error_string(result))
		else:
			Profiles.current.mark_intro_seen()
		SceneFader.fade_from_black(dip.get("fade_in", 0.0))
		return
	previous.hide()
	previous.queue_free()
	_play_shot(index, scene)
	if not dip.is_empty():
		SceneFader.fade_from_black(dip.fade_in)
