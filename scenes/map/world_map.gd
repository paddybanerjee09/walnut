class_name WorldMap
extends CanvasLayer
## The world map. Shows one chapter's levels on the parchment map and a side
## panel for the selected level.
##
## Open it over the running scene with `WorldMap.open(get_tree())`. The scene
## underneath pauses and keeps its state until the map closes. Run directly,
## the map is the current scene and Back returns to the home level.

const SCENE := "res://scenes/map/world_map.tscn"
const HOME_SCENE := "res://scenes/treehouse.tscn"
const FADE_OUT := 0.3
const FADE_IN := 0.4
const CHAPTER_COUNT := 5
const DIFFICULTY_NAMES := ["Easy", "Medium", "Hard"]
const DIFFICULTY_COLORS := [Color("#59803F"), Color("#E89627"), Color("#CB513F")]

## Placeholder values that nothing changes yet.
static var player_level := 1
static var player_xp := 0.35
static var energy := 5

static var _transitioning := false

@export var chapter: MapChapter

var _markers: Array[MapMarker] = []
var _selected: MapMarker
var _closing := false

@onready var _map_area: Control = %MapArea
@onready var _paths: Control = %Paths
@onready var _marker_layer: Control = %Markers
@onready var _level_label: Label = %LevelLabel
@onready var _xp_bar: ProgressBar = %XpBar
@onready var _energy_bar: ProgressBar = %EnergyBar
@onready var _coins_label: Label = %CoinsLabel
@onready var _gems_label: Label = %GemsLabel
@onready var _back_button: Button = %BackButton
@onready var _title_label: Label = %TitleLabel
@onready var _subject_label: Label = %SubjectLabel
@onready var _description_label: Label = %DescriptionLabel
@onready var _lessons: HBoxContainer = %Lessons
@onready var _difficulty_label: Label = %DifficultyLabel
@onready var _difficulty_bar: ProgressBar = %DifficultyBar
@onready var _reward_label: Label = %RewardLabel
@onready var _enter_button: Button = %EnterButton
@onready var _chapter_label: Label = %ChapterLabel
@onready var _chapter_dots: HBoxContainer = %ChapterDots


## Fades out the running scene, pauses it, and shows the map above it. Does
## nothing while the scene is already fading out to somewhere else.
static func open(tree: SceneTree) -> void:
	if _transitioning or SceneFader.is_going_dark() or tree.root.has_node(^"WorldMap"):
		return
	_transitioning = true
	await SceneFader.fade_to_black(FADE_OUT)
	var map := (load(SCENE) as PackedScene).instantiate() as WorldMap
	tree.root.add_child(map)
	tree.paused = true
	_transitioning = false
	SceneFader.fade_from_black(FADE_IN)


## True while the screen is fading into the map.
static func is_opening() -> bool:
	return _transitioning


static func is_unlocked(levels: Array[MapLevel], index: int) -> bool:
	return index == 0 or levels[index - 1].id in Profiles.current.completed_levels


func _ready() -> void:
	name = &"WorldMap"
	_back_button.pressed.connect(close)
	_enter_button.pressed.connect(_enter_selected)
	_map_area.resized.connect(_layout_markers)
	_refresh_resources()
	_build_chapter()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_map") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Returns to the scene underneath, or to the home level when run directly.
func close() -> void:
	if _closing:
		return
	if _is_current_scene():
		_go_to(HOME_SCENE)
		return
	_closing = true
	await SceneFader.fade_to_black(FADE_OUT)
	get_tree().paused = false
	queue_free()
	SceneFader.fade_from_black(FADE_IN)


func _build_chapter() -> void:
	_chapter_label.text = chapter.title
	for i in CHAPTER_COUNT:
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(14, 14)
		dot.add_theme_stylebox_override(&"panel", _dot_style(i == 0))
		_chapter_dots.add_child(dot)

	var first_open: MapMarker
	for i in chapter.levels.size():
		var level := chapter.levels[i]
		var marker := MapMarker.new()
		marker.level = level
		marker.number = i + 1
		if level.id in Profiles.current.completed_levels:
			marker.state = MapMarker.State.COMPLETED
		elif is_unlocked(chapter.levels, i):
			marker.state = MapMarker.State.AVAILABLE
			if first_open == null:
				first_open = marker
		marker.selected.connect(_select)
		_marker_layer.add_child(marker)
		_markers.append(marker)
	_paths.markers = _markers
	_layout_markers()
	_select(first_open if first_open else _markers[0])


func _layout_markers() -> void:
	# The map image covers the area, so map its fractions through the crop.
	var texture_size := Vector2(1, 1)
	var image := _map_area.get_node(^"MapImage") as TextureRect
	if image.texture:
		texture_size = image.texture.get_size()
	var area := _map_area.size
	var scale_factor := maxf(area.x / texture_size.x, area.y / texture_size.y)
	var drawn := texture_size * scale_factor
	var offset := (area - drawn) / 2.0
	for marker in _markers:
		marker.place_at(offset + marker.level.map_position * drawn)
	_paths.queue_redraw()


func _select(marker: MapMarker) -> void:
	if _selected:
		_selected.is_selected = false
	_selected = marker
	marker.is_selected = true

	var level := marker.level
	_title_label.text = level.title
	_subject_label.text = level.subject
	_description_label.text = level.description
	_difficulty_label.text = DIFFICULTY_NAMES[level.difficulty]
	_difficulty_bar.value = level.difficulty + 1
	var fill := _difficulty_bar.get_theme_stylebox(&"fill").duplicate() as StyleBoxFlat
	fill.bg_color = DIFFICULTY_COLORS[level.difficulty]
	_difficulty_bar.add_theme_stylebox_override(&"fill", fill)
	_reward_label.text = str(level.reward_coins)

	for child in _lessons.get_children():
		child.queue_free()
	var done := level.lesson_count if marker.state == MapMarker.State.COMPLETED else 0
	for i in level.lesson_count:
		var square := Panel.new()
		square.custom_minimum_size = Vector2(26, 26)
		square.add_theme_stylebox_override(&"panel", _lesson_style(i < done))
		_lessons.add_child(square)

	match marker.state:
		MapMarker.State.LOCKED:
			_enter_button.text = "Locked"
			_enter_button.disabled = true
		_ when level.scene_path.is_empty():
			_enter_button.text = "Coming soon"
			_enter_button.disabled = true
		_ when _is_here(level):
			_enter_button.text = "You are here"
			_enter_button.disabled = false
		_:
			_enter_button.text = "Enter!"
			_enter_button.disabled = false


func _enter_selected() -> void:
	if _selected == null or _enter_button.disabled:
		return
	if _is_here(_selected.level):
		close()
	else:
		_go_to(_selected.level.scene_path)


func _go_to(scene_path: String) -> void:
	if _closing:
		return
	_closing = true
	var tree := get_tree()
	var is_overlay := not _is_current_scene()
	await SceneFader.fade_to_black(FADE_OUT)
	tree.paused = false
	var result := tree.change_scene_to_file(scene_path)
	if result != OK:
		push_error("Unable to open %s: %s" % [scene_path, error_string(result)])
	# The tree frees the map itself when it was the current scene.
	if is_overlay:
		queue_free()
	SceneFader.fade_from_black(FADE_IN)


## True when the map sits over this level's scene.
func _is_here(level: MapLevel) -> bool:
	var scene := get_tree().current_scene
	return not _is_current_scene() and scene != null and scene.scene_file_path == level.scene_path


func _is_current_scene() -> bool:
	return get_tree().current_scene == self


func _refresh_resources() -> void:
	_level_label.text = str(player_level)
	_xp_bar.value = player_xp
	_energy_bar.value = energy
	_coins_label.text = str(Profiles.current.item_count(&"coin"))
	_gems_label.text = str(Profiles.current.item_count(&"gem"))


func _dot_style(active: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#F48B37") if active else Color("#573420")
	style.border_color = Color("#EACD87")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	return style


func _lesson_style(done: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#59803F") if done else Color("#34211A")
	style.border_color = Color("#AF790F")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	return style
