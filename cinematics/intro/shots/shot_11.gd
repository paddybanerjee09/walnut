extends Control

signal finished

const FRAME_SIZE := Vector2(1280.0, 720.0)
const DialogueWindow = preload("res://cinematics/intro/dialogue/dialogue_window.gd")
const HEADS = {
	&"neutral": preload("res://assets/staging/cinematics/intro/player-revision/head-neutral.svg"),
	&"shocked": preload("res://assets/staging/cinematics/intro/player-revision/head-shocked.svg"),
	&"worried": preload("res://assets/staging/cinematics/intro/player-revision/head-worried.svg"),
	&"confused": preload("res://assets/staging/cinematics/intro/player-revision/head-confused.svg"),
}
const PACKING_HEAD := Rect2(535, 247, 198, 191)
const TALKING_HEAD := Rect2(523, 209, 181, 181)

const LINES: Array[Dictionary] = [
	{"speaker": "Player", "text": "So what am I packing for?"},
	{"speaker": "Owl", "text": "I knew this was coming soon..."},
	{"speaker": "Player", "text": "What? What do you mean? What is coming soon?"},
	{"speaker": "Owl", "text": "The celestial Mara has been involved in a curse."},
	{"speaker": "Player", "text": "Mara, like the village myth Mara? The one that screams really loud when they're upset?"},
	{"speaker": "Owl", "text": "Oh, Mara is no simple myth. Mara is who governs all the lands we reside on."},
	{"speaker": "Owl", "text": "When Mara is upset, all that exists on the land of Konnamara freezes into lifelessness."},
	{"speaker": "Player", "emotion": "shocked", "text": "W-what!? What do we do? Why hasn't it affected me? How do we fix this?"},
	{"speaker": "Owl", "text": "It is no simple issue to resolve. I believe the Great Mage of the Edge is who caused this."},
	{"speaker": "Owl", "text": "Mara must've angered them, leading the mage to curse Mara."},
	{"speaker": "Owl", "text": "When Mara felt the potency of the curse, it is possible that they unleashed their wrath upon us all."},
	{"speaker": "Owl", "text": "Although this has never happened before, the ancient scribes dictate the only one capable of restoring balance is a master of three disciplines."},
	{"speaker": "Player", "text": "What are the three disciplines?"},
	{"speaker": "Owl", "text": "Logic, Linguistics, and Expression."},
	{"speaker": "Player", "emotion": "confused", "text": "What does that even mean?"},
	{"speaker": "Owl", "text": "Logic is not just numbers or rules. It is the architecture of the world we live in. It is the sharp light of the mind that illuminates the fog of confusion and ignorance."},
	{"speaker": "Owl", "text": "Linguistics is woven into the words you and I speak, and the languages of those before us. It is the means to decipher lessons from realms we don't call home. It is an art and a skill transcending time."},
	{"speaker": "Owl", "text": "Expression is the essence behind the spirit. Through art, we find feelings and the world around us."},
	{"speaker": "Player", "emotion": "still confused", "text": "I still don't understand why I'm the only one who hasn't been turned into a statue."},
	{"speaker": "Owl", "text": "That, I too still have yet to understand."},
	{"speaker": "Owl", "text": "Every part of the puzzle has been placed..."},
	{"speaker": "Owl", "text": "Except you."},
]

@export var conversation_plate: Texture2D
@export var conversation_outfit: Texture2D
@export var player_portrait: Texture2D
@export var player_shocked_portrait: Texture2D
@export var player_confused_portrait: Texture2D
@export var owl_portrait: Texture2D

@onready var frame: Control = $Frame
@onready var picture: TextureRect = $Frame/Picture
@onready var fade: ColorRect = $Fade
@onready var dialogue: DialogueWindow = $DialogueWindow
@onready var cloth: AudioStreamPlayer = $Cloth
@onready var room_effect: ShaderMaterial = picture.material as ShaderMaterial
@onready var head: TextureRect = $Frame/Picture/PlayerHead
@onready var outfit: TextureRect = $Frame/Picture/PlayerOutfit

var camera_tween: Tween
var acting_tween: Tween


func _ready() -> void:
	resized.connect(_fit_frame)
	_fit_frame()
	dialogue.line_started.connect(_reframe_for_line)
	dialogue.finished.connect(_finish_dialogue)
	room_effect.set_shader_parameter(&"daylight_plate", picture.texture)
	_place_head(PACKING_HEAD)
	_act(&"worried", deg_to_rad(6.0), 1.0, 0.0)
	cloth.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	cloth.stream = _make_cloth_sound()
	_move_camera(1.06, Vector2(-26.0, -22.0), 4.0)
	var opening := create_tween()
	opening.tween_property(fade, "modulate:a", 0.0, 0.5)
	opening.tween_interval(0.5)
	opening.tween_callback(_rustle_bag)
	opening.tween_interval(1.55)
	opening.tween_callback(_rustle_bag)
	opening.tween_interval(1.45)
	opening.tween_callback(_turn_to_owl)
	opening.tween_interval(1.0)
	opening.tween_callback(_start_dialogue)


func _rustle_bag() -> void:
	cloth.play()
	var motion := create_tween().set_trans(Tween.TRANS_SINE)
	motion.tween_method(_set_gesture, 0.0, 1.0, 0.28)
	motion.tween_method(_set_gesture, 1.0, 0.0, 0.35)


func _set_gesture(amount: float) -> void:
	room_effect.set_shader_parameter(&"gesture", amount)


func _turn_to_owl() -> void:
	picture.texture = conversation_plate
	outfit.texture = conversation_outfit
	room_effect.set_shader_parameter(&"packing", false)
	_place_head(TALKING_HEAD)
	_act(&"neutral", deg_to_rad(-5.0), 0.6, 0.25)


func _place_head(rect: Rect2) -> void:
	head.position = rect.position
	head.size = rect.size
	head.pivot_offset = rect.size * Vector2(0.61, 0.92)


func _act(expression: StringName, angle: float, amount: float, duration: float = 0.35) -> void:
	head.texture = HEADS[expression]
	if acting_tween:
		acting_tween.kill()
	if is_zero_approx(duration):
		head.rotation = angle
		_set_gesture(amount)
		return
	acting_tween = create_tween().set_trans(Tween.TRANS_SINE).set_parallel()
	acting_tween.tween_property(head, "rotation", angle, duration)
	var starting_gesture := float(room_effect.get_shader_parameter(&"gesture"))
	acting_tween.tween_method(_set_gesture, starting_gesture, amount, duration)


func _start_dialogue() -> void:
	dialogue.start(LINES, {
		"Player": {
			"default": player_portrait,
			"shocked": player_shocked_portrait,
			"confused": player_confused_portrait,
			"still confused": player_confused_portrait,
		},
		"Owl": {"default": owl_portrait},
	})


func _reframe_for_line(index: int, _line: Dictionary) -> void:
	match index:
		0, 12:
			_act(&"neutral", deg_to_rad(-3.0), 0.55)
			_move_camera(1.08, Vector2(-47.0, -26.0), 2.6)
		2, 4:
			_act(&"confused", deg_to_rad(4.0), 1.0)
			_move_camera(1.29, Vector2(-148.0, -52.0), 2.8)
		5:
			_act(&"worried", deg_to_rad(-6.0), 0.25)
			_move_camera(1.43, Vector2(-467.0, -34.0), 3.7)
		7:
			_act(&"shocked", deg_to_rad(-8.0), -0.8, 0.22)
			_move_camera(1.34, Vector2(-158.0, -51.0), 2.8)
		8, 10:
			_act(&"worried", deg_to_rad(1.0), -0.2)
			_move_camera(1.39, Vector2(-398.0, -34.0), 3.7)
		13, 16:
			_act(&"neutral", deg_to_rad(-5.0), 0.35)
		14, 18:
			_act(&"confused", deg_to_rad(6.0), 0.95)
			_move_camera(1.36, Vector2(-145.0, -59.0), 3.0)
		15, 17, 19:
			_act(&"worried", deg_to_rad(-2.0), -0.35)
		20:
			_move_camera(1.50, Vector2(-546.0, -44.0), 3.5)
		21:
			_act(&"confused", deg_to_rad(4.0), 0.15)
			# Cut to Player on the line itself, then push toward their eyes.
			if camera_tween:
				camera_tween.kill()
			picture.scale = Vector2.ONE * 1.86
			picture.position = Vector2(-454.0, -223.0)
			_move_camera(2.46, Vector2(-825.0, -395.0), 2.35)


func _move_camera(zoom: float, offset: Vector2, duration: float) -> void:
	if camera_tween:
		camera_tween.kill()
	camera_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	camera_tween.tween_property(picture, "scale", Vector2.ONE * zoom, duration)
	camera_tween.tween_property(picture, "position", offset, duration)


func _finish_dialogue() -> void:
	var closing := create_tween()
	closing.tween_interval(2.0)
	closing.tween_property(fade, "modulate:a", 1.0, 1.0)
	closing.tween_callback(finished.emit)


func _fit_frame() -> void:
	var fit := minf(size.x / FRAME_SIZE.x, size.y / FRAME_SIZE.y)
	frame.scale = Vector2.ONE * fit
	frame.position = (size - FRAME_SIZE * fit) * 0.5


func _make_cloth_sound() -> AudioStreamWAV:
	# Shape filtered noise into two soft fabric contacts.
	const SAMPLE_RATE := 16000
	const DURATION := 0.56
	const SAMPLE_COUNT := roundi(SAMPLE_RATE * DURATION)
	var samples := PackedByteArray()
	samples.resize(SAMPLE_COUNT * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2304
	var filtered := 0.0
	for index in range(SAMPLE_COUNT):
		var time := float(index) / SAMPLE_RATE
		var noise := rng.randf_range(-1.0, 1.0)
		filtered = lerpf(filtered, noise, 0.20)
		var first := exp(-pow((time - 0.16) / 0.053, 2.0))
		var second := exp(-pow((time - 0.36) / 0.077, 2.0))
		var sample := filtered * (first + 0.7 * second) * 12000.0
		samples.encode_s16(index * 2, roundi(sample))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.data = samples
	return stream
