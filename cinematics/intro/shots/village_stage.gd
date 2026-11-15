extends Control

const PLAYER_FRAMES := preload("res://assets/staging/player/main-character-frames.tres")
const OWL_ART := preload("res://assets/staging/cinematics/intro/shot-08/08-03-arrival.png")
const OWL_WING := preload("res://assets/staging/cinematics/intro/shot-08/08-wing.svg")
const OWL_SHADER := preload("res://cinematics/intro/shots/village_owl.gdshader")
const OWL_FLOOR := Vector2(806.0, 685.0)
const OWL_HEAD := Vector2(812.0, 554.0)
# The traced contour is in coordinates of a 3x review crop of the Owl source.
const OWL_CONTOUR := [
	Vector2(181, 14), Vector2(175, 55), Vector2(192, 89), Vector2(267, 137),
	Vector2(312, 114), Vector2(360, 106), Vector2(403, 111), Vector2(435, 129),
	Vector2(482, 94), Vector2(516, 51), Vector2(528, 15), Vector2(543, 45),
	Vector2(543, 68), Vector2(561, 31), Vector2(566, 62), Vector2(553, 99),
	Vector2(537, 123), Vector2(554, 113), Vector2(524, 149), Vector2(475, 176),
	Vector2(496, 215), Vector2(485, 215), Vector2(497, 247), Vector2(487, 242),
	Vector2(486, 276), Vector2(478, 268), Vector2(479, 289), Vector2(495, 320),
	Vector2(486, 320), Vector2(518, 378), Vector2(536, 431), Vector2(531, 461),
	Vector2(511, 476), Vector2(501, 532), Vector2(484, 585), Vector2(451, 624),
	Vector2(422, 651), Vector2(388, 684), Vector2(361, 699), Vector2(362, 720),
	Vector2(355, 725), Vector2(379, 754), Vector2(409, 764), Vector2(437, 763),
	Vector2(455, 792), Vector2(451, 809), Vector2(432, 793), Vector2(417, 792),
	Vector2(416, 818), Vector2(400, 797), Vector2(373, 782), Vector2(345, 783),
	Vector2(319, 786), Vector2(330, 801), Vector2(349, 809), Vector2(349, 830),
	Vector2(333, 816), Vector2(323, 839), Vector2(305, 825), Vector2(291, 815),
	Vector2(274, 803), Vector2(233, 802), Vector2(213, 820), Vector2(212, 805),
	Vector2(226, 785), Vector2(253, 777), Vector2(269, 767), Vector2(259, 732),
	Vector2(241, 735), Vector2(230, 727), Vector2(190, 763), Vector2(160, 770),
	Vector2(121, 801), Vector2(109, 801), Vector2(110, 792), Vector2(86, 814),
	Vector2(57, 825), Vector2(48, 818), Vector2(52, 803), Vector2(59, 773),
	Vector2(38, 781), Vector2(32, 775), Vector2(47, 742), Vector2(81, 685),
	Vector2(66, 691), Vector2(71, 677), Vector2(111, 608), Vector2(93, 603),
	Vector2(79, 579), Vector2(87, 543), Vector2(113, 499), Vector2(120, 491),
	Vector2(110, 468), Vector2(111, 443), Vector2(134, 408), Vector2(185, 369),
	Vector2(194, 323), Vector2(206, 304), Vector2(197, 303), Vector2(219, 280),
	Vector2(206, 278), Vector2(213, 253), Vector2(202, 258), Vector2(208, 226),
	Vector2(201, 225), Vector2(226, 183), Vector2(211, 186), Vector2(218, 175),
	Vector2(179, 155), Vector2(169, 138), Vector2(177, 143), Vector2(153, 105),
	Vector2(148, 71), Vector2(158, 37),
]

@onready var village: TextureRect = $Village
@onready var shadows: Node2D = $Shadows
@onready var player: Node2D = $Player
@onready var player_body: Sprite2D = $Player/Body
@onready var expression: Node2D = $Player/Body/Expression
@onready var owl: Node2D = $Owl
@onready var owl_body: Polygon2D = $Owl/Body
@onready var near_wing: Sprite2D = $Owl/NearWing
@onready var far_wing: Sprite2D = $Owl/FarWing

var owl_shadow_strength := 0.0
var player_pose: Tween


func _ready() -> void:
	shadows.draw.connect(_draw_shadows)
	expression.draw.connect(_draw_startle)
	_set_direction(&"idle_n")
	_build_owl()


func show_player() -> void:
	player.show()
	shadows.queue_redraw()


func set_owl_flight(progress: float) -> void:
	# Travel from outside the top-right edge and settle on the near side of Player.
	owl.show()
	var start := Vector2(1470, 106)
	owl.position = start.bezier_interpolate(Vector2(1310, 135), Vector2(920, 560), OWL_FLOOR, progress)
	owl.scale = Vector2.ONE * lerpf(0.73, 1.0, progress)
	owl.rotation = lerpf(-0.17, 0.0, progress)
	var beat := cos(progress * TAU * 3.8)
	var extension := lerpf(0.82, 1.0, (beat + 1.0) * 0.5)
	var fold := smoothstep(0.83, 1.0, progress)
	near_wing.rotation = lerpf(0.82 * beat - 0.15, -1.24, fold)
	far_wing.rotation = lerpf(-0.76 * beat + 0.08, 1.24, fold)
	near_wing.scale = Vector2(-0.85, 0.82) * extension * lerpf(1.0, 0.56, fold)
	far_wing.scale = Vector2(0.76, 0.74) * extension * lerpf(1.0, 0.56, fold)
	near_wing.modulate.a = 1.0 - fold
	far_wing.modulate.a = 1.0 - fold
	near_wing.show()
	far_wing.show()
	owl_shadow_strength = lerpf(0.05, 1.0, smoothstep(0.30, 1.0, progress))
	shadows.queue_redraw()


func land_owl() -> void:
	owl.show()
	owl.position = OWL_FLOOR
	owl.scale = Vector2.ONE
	owl.rotation = 0.0
	near_wing.hide()
	far_wing.hide()
	owl_shadow_strength = 1.0
	shadows.queue_redraw()


func turn_player(startled: bool) -> void:
	if player_pose:
		player_pose.kill()
	if not startled:
		_finish_turn()
		return
	# Turn around the same planted feet, then recoil as Player sees Owl.
	_set_direction(&"idle_ne")
	player_pose = create_tween()
	player_pose.tween_interval(0.07)
	player_pose.tween_callback(_set_direction.bind(&"idle_e"))
	player_pose.tween_interval(0.07)
	player_pose.tween_callback(_show_startle)
	player_pose.tween_property(player, "rotation_degrees", -6.0, 0.11).set_trans(Tween.TRANS_QUAD)
	player_pose.tween_property(player, "rotation_degrees", -1.0, 0.28).set_trans(Tween.TRANS_SINE)


func _show_startle() -> void:
	_set_direction(&"idle_se")
	expression.show()


func _finish_turn() -> void:
	_set_direction(&"idle_se")
	expression.hide()
	player.rotation_degrees = 0.0


func _set_direction(direction: StringName) -> void:
	player_body.texture = PLAYER_FRAMES.get_frame_texture(direction, 0)


func _build_owl() -> void:
	var contour := PackedVector2Array()
	var texture_points := PackedVector2Array()
	for point: Vector2 in OWL_CONTOUR:
		var source := Vector2(1040, 601) + point / 3.0
		contour.append((source - Vector2(1141, 880)) * 0.64)
		texture_points.append(source)
	owl_body.polygon = contour
	owl_body.uv = texture_points
	owl_body.texture = OWL_ART
	var material := ShaderMaterial.new()
	material.shader = OWL_SHADER
	material.set_shader_parameter(&"village_plate", village.texture)
	owl_body.material = material
	near_wing.texture = OWL_WING
	far_wing.texture = OWL_WING


func _draw_shadows() -> void:
	if player.visible:
		_draw_contact_shadow(player.position, Vector2(40.0, 10.0), 0.31)
	if owl.visible:
		var ground := Vector2(minf(owl.position.x, 1240.0), OWL_FLOOR.y)
		_draw_contact_shadow(ground, Vector2(49.0, 9.0), owl_shadow_strength * 0.32)


func _draw_contact_shadow(center: Vector2, radii: Vector2, alpha: float) -> void:
	for layer in range(8):
		var layer_radii := radii * lerpf(1.14, 0.83, layer / 7.0)
		var points := PackedVector2Array()
		for index in range(32):
			points.append(center + Vector2.from_angle(TAU * index / 32.0) * layer_radii)
		shadows.draw_colored_polygon(points, Color(0.23, 0.12, 0.06, alpha / 8.0))


func _draw_startle() -> void:
	# Local facial marks in the southeast sprite's 256 px coordinates.
	var skin := Color("f3bf8d")
	var outline := Color("422b20")
	expression.draw_colored_polygon(PackedVector2Array([
		Vector2(139, 103), Vector2(147, 103), Vector2(150, 105), Vector2(148, 109),
		Vector2(144, 110), Vector2(140, 109),
	]), skin)
	expression.draw_set_transform(Vector2(144.5, 106.5), -0.20, Vector2(1.3, 0.82))
	expression.draw_circle(Vector2.ZERO, 2.1, outline, true, -1.0, true)
	expression.draw_set_transform(Vector2.ZERO)
	expression.draw_polyline(PackedVector2Array([Vector2(132, 94), Vector2(135, 91.5), Vector2(139, 91)]), outline, 1.2, true)
	expression.draw_polyline(PackedVector2Array([Vector2(149, 89), Vector2(152, 86), Vector2(155, 86)]), outline, 1.2, true)
