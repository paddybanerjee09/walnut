class_name Backpack
extends CanvasLayer
## The backpack panel. Shows what the current profile is carrying.
##
## Open it over any scene with `Backpack.open(get_tree())`. The scene
## underneath stays visible and pauses until the panel closes. Pass a lock to
## ask which item could help with it.

const SCENE := "res://scenes/backpack/backpack.tscn"
const SLOT := preload("res://scenes/backpack/backpack_slot.tscn")
const PER_PAGE := 12
const SWIPE_DISTANCE := 80.0

@export var settings: BackpackSettings

var _things: Array[Item] = []
var _quest_items: Array[Item] = []
var _selected: Item
var _page := 0
var _lock: Lock
var _was_paused := false
var _swipe_index := -1
var _swipe_start := Vector2.ZERO

@onready var _dim: ColorRect = %Dim
@onready var _quest_row: HBoxContainer = %QuestRow
@onready var _grid: GridContainer = %Grid
@onready var _pager: HBoxContainer = %Pager
@onready var _previous_button: Button = %PreviousButton
@onready var _next_button: Button = %NextButton
@onready var _page_label: Label = %PageLabel
@onready var _picture: TextureRect = %Picture
@onready var _name_label: Label = %NameLabel
@onready var _description_label: Label = %DescriptionLabel
@onready var _use_button: Button = %UseButton
@onready var _put_down_button: Button = %PutDownButton


## Does nothing while the backpack or map is already up. A close-up keeps the
## game paused underneath.
static func open(tree: SceneTree, lock: Lock = null) -> void:
	if tree.root.has_node(^"Backpack") or tree.root.has_node(^"WorldMap") or WorldMap.is_opening():
		return
	var panel := (load(SCENE) as PackedScene).instantiate() as Backpack
	panel._lock = lock
	panel._was_paused = tree.paused
	tree.root.add_child(panel)
	tree.paused = true


func _ready() -> void:
	name = &"Backpack"
	if _lock:
		%Title.text = "What could help here?"
	%CloseButton.pressed.connect(close)
	_use_button.pressed.connect(_use)
	_put_down_button.pressed.connect(_put_down)
	_dim.gui_input.connect(_on_dim_input)
	_previous_button.pressed.connect(_turn_page.bind(-1))
	_next_button.pressed.connect(_turn_page.bind(1))
	for i in PER_PAGE:
		_add_slot(_grid)
	Profiles.current.changed.connect(_refresh)
	_refresh()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _swipe_index == -1 and _grid.get_global_rect().has_point(event.position):
			_swipe_index = event.index
			_swipe_start = event.position
		elif not event.pressed and event.index == _swipe_index:
			_swipe_index = -1
			var moved: Vector2 = event.position - _swipe_start
			if not event.canceled and absf(moved.x) > maxf(SWIPE_DISTANCE, absf(moved.y)):
				_turn_page(-1 if moved.x > 0.0 else 1)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_backpack") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func close() -> void:
	if is_queued_for_deletion():
		return
	get_tree().paused = _was_paused
	queue_free()


func _refresh() -> void:
	_things.clear()
	_quest_items.clear()
	for id in Profiles.current.backpack:
		var item := Item.find(id)
		if item:
			(_quest_items if item.is_quest_item else _things).append(item)

	while _quest_row.get_child_count() < _quest_items.size():
		_add_slot(_quest_row)
	for i in _quest_row.get_child_count():
		var slot := _quest_row.get_child(i) as BackpackSlot
		slot.visible = i < _quest_items.size()
		_fill(slot, _quest_items, i)

	if _selected == null or not Profiles.current.backpack.has(_selected.id):
		_selected = null
		if not _quest_items.is_empty():
			_selected = _quest_items[0]
		elif not _things.is_empty():
			_selected = _things[0]
	_show_page()
	_show_details()


func _show_page() -> void:
	var total := settings.slots_shown(_things.size(), PER_PAGE)
	var pages := ceili(total / float(PER_PAGE))
	_page = clampi(_page, 0, pages - 1)
	for i in PER_PAGE:
		var slot := _grid.get_child(i) as BackpackSlot
		var index := _page * PER_PAGE + i
		slot.visible = index < total
		_fill(slot, _things, index)
	_pager.visible = pages > 1
	_page_label.text = "%d/%d" % [_page + 1, pages]
	_previous_button.disabled = _page == 0
	_next_button.disabled = _page == pages - 1
	_mark_selected()


func _show_details() -> void:
	_picture.texture = _selected.icon if _selected else null
	_picture.self_modulate = _selected.tint if _selected else Color.WHITE
	_name_label.text = _selected.title if _selected else ""
	_description_label.text = _selected.description if _selected else "Nothing in here yet."
	_use_button.disabled = _selected == null
	# Putting things down only helps when space can run out.
	_put_down_button.visible = (settings.limit_enabled and _lock == null and not _was_paused
			and _selected != null and not _selected.is_quest_item
			and get_tree().current_scene is WalkingScene)


## Tries the item on the lock that asked, or takes it in hand.
func _use() -> void:
	if _lock == null:
		Profiles.current.hold(_selected.id)
		close()
	elif _lock.try_item(_selected.id):
		close()
	else:
		_description_label.text = "Hmm, that doesn't help here. Try something else!"
		_picture.pivot_offset = _picture.size / 2.0
		var tween := create_tween()
		for angle: float in [0.12, -0.12, 0.08, -0.08, 0.0]:
			tween.tween_property(_picture, "rotation", angle, 0.07)


func _put_down() -> void:
	(get_tree().current_scene as WalkingScene).put_down(_selected.id)
	close()


func _turn_page(step: int) -> void:
	_page += step
	_show_page()


func _select(slot: BackpackSlot) -> void:
	_selected = slot.item
	_mark_selected()
	_show_details()


func _mark_selected() -> void:
	for slot: BackpackSlot in _quest_row.get_children() + _grid.get_children():
		slot.set_pressed_no_signal(slot.item != null and slot.item == _selected)


func _add_slot(parent: Container) -> void:
	var slot := SLOT.instantiate() as BackpackSlot
	parent.add_child(slot)
	slot.pressed.connect(_select.bind(slot))
	# Arrow keys and gamepads move focus, so selection follows it.
	slot.focus_entered.connect(_select.bind(slot))


func _fill(slot: BackpackSlot, items: Array[Item], index: int) -> void:
	if index < items.size():
		slot.show_item(items[index], Profiles.current.item_count(items[index].id))
	else:
		slot.show_item(null)


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close()
