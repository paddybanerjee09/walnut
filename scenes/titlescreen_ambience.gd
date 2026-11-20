extends Node2D

## Drifting magic motes and falling leaves over the title valley.
## Child positions are in valley.png pixels. The node follows the parent
## TextureRect's cover scaling, so the effects ride along with the Shot 0 push.

const VALLEY_REGION := Vector2(1536.0, 864.0)
# The canopy area that sheds leaves, in valley pixels.
const LEAF_SOURCE := Rect2(70.0, 170.0, 500.0, 300.0)
const MAX_LEAVES := 7
const LEAF_INTERVAL := Vector2(1.2, 3.2)

const LEAF_COLORS: Array[Color] = [
	Color("799E3E"),  # Fern Green
	Color("CDE78B"),  # Soft Lime
	Color("59803F"),  # Moss Green
	Color("B2B267"),  # Lichen
	Color("E89627"),  # Marigold
]
const LEAF_OUTLINE := Color("25654B")  # Forest Green
const MOTE_COLORS: Array[Color] = [
	Color("F8DB77"),  # Butter Yellow
	Color("FBED84"),  # Primrose
	Color("F0FCCC"),  # Pale Mint
	Color("E7A2FB"),  # Orchid
]

var _rng := RandomNumberGenerator.new()
var _leaves: Array[Dictionary] = []
var _next_leaf := 0.6

@onready var _frame: Control = get_parent() as Control


func _ready() -> void:
	_rng.randomize()
	if _frame != null:
		_frame.resized.connect(_fit_to_frame)
	_fit_to_frame()
	_add_motes(Rect2(40.0, 180.0, 620.0, 560.0), 22)
	_add_motes(Rect2(640.0, 380.0, 880.0, 460.0), 14)


func _process(delta: float) -> void:
	_next_leaf -= delta
	if _next_leaf <= 0.0 and _leaves.size() < MAX_LEAVES:
		_spawn_leaf()
		_next_leaf = _rng.randf_range(LEAF_INTERVAL.x, LEAF_INTERVAL.y)

	for i in range(_leaves.size() - 1, -1, -1):
		var leaf := _leaves[i]
		var node := leaf.node as Node2D
		var age: float = leaf.age + delta
		leaf.age = age
		var sway: float = sin(age * leaf.sway_speed + leaf.phase)
		var base: Vector2 = leaf.origin + Vector2(leaf.drift * age, leaf.fall * age)
		node.position = base + Vector2(sway * leaf.sway_width, absf(sway) * -6.0)
		node.rotation = leaf.tilt + sway * 0.9
		# Tumbling: the leaf turns edge-on as it swings.
		node.scale = Vector2(leaf.size * (0.35 + 0.65 * absf(cos(age * leaf.tumble))), leaf.size)
		var fade_in := clampf(age / 0.6, 0.0, 1.0)
		var fade_out := clampf((leaf.life - age) / 1.2, 0.0, 1.0)
		node.modulate.a = fade_in * fade_out
		if age >= leaf.life or node.position.y > VALLEY_REGION.y + 20.0:
			node.queue_free()
			_leaves.remove_at(i)


func _fit_to_frame() -> void:
	if _frame == null:
		return
	var cover := maxf(_frame.size.x / VALLEY_REGION.x, _frame.size.y / VALLEY_REGION.y)
	scale = Vector2.ONE * cover
	position = (_frame.size - VALLEY_REGION * cover) * 0.5


func _add_motes(area: Rect2, amount: int) -> void:
	var motes := CPUParticles2D.new()
	motes.amount = amount
	motes.lifetime = 7.0
	motes.preprocess = 7.0
	motes.randomness = 1.0
	motes.local_coords = true
	motes.position = area.get_center()
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = area.size * 0.5
	motes.direction = Vector2.UP
	motes.spread = 180.0
	motes.gravity = Vector2(4.0, -7.0)
	motes.initial_velocity_min = 4.0
	motes.initial_velocity_max = 14.0
	motes.damping_min = 1.0
	motes.damping_max = 2.5
	motes.scale_amount_min = 0.5
	motes.scale_amount_max = 1.2
	motes.texture = _make_glow_texture()
	var additive := CanvasItemMaterial.new()
	additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	motes.material = additive

	# Fade in, twinkle twice, and fade out over each mote's life.
	var twinkle := Gradient.new()
	twinkle.offsets = PackedFloat32Array([0.0, 0.15, 0.35, 0.5, 0.7, 0.85, 1.0])
	twinkle.colors = PackedColorArray([
		Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.35),
		Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0.0),
	])
	motes.color_ramp = twinkle

	var tints := Gradient.new()
	var tint_offsets := PackedFloat32Array()
	var tint_colors := PackedColorArray()
	for i in MOTE_COLORS.size():
		tint_offsets.append(float(i) / float(MOTE_COLORS.size() - 1))
		tint_colors.append(MOTE_COLORS[i])
	tints.offsets = tint_offsets
	tints.colors = tint_colors
	motes.color_initial_ramp = tints
	add_child(motes)


func _make_glow_texture() -> GradientTexture2D:
	var glow := Gradient.new()
	glow.offsets = PackedFloat32Array([0.0, 0.18, 0.45, 1.0])
	glow.colors = PackedColorArray([
		Color(1, 1, 1, 1), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.18), Color(1, 1, 1, 0),
	])
	var texture := GradientTexture2D.new()
	texture.gradient = glow
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 32
	texture.height = 32
	return texture


func _spawn_leaf() -> void:
	var leaf := Node2D.new()
	var outline_points := _leaf_points()
	var fill := Polygon2D.new()
	fill.polygon = outline_points
	fill.color = LEAF_COLORS[_rng.randi_range(0, LEAF_COLORS.size() - 1)]
	leaf.add_child(fill)
	var edge := Line2D.new()
	var closed := outline_points.duplicate()
	closed.append(outline_points[0])
	edge.points = closed
	edge.width = 1.1
	edge.default_color = LEAF_OUTLINE
	edge.joint_mode = Line2D.LINE_JOINT_ROUND
	leaf.add_child(edge)
	var vein := Line2D.new()
	vein.points = PackedVector2Array([Vector2(-7.0, 0.0), Vector2(6.0, 0.0)])
	vein.width = 1.0
	vein.default_color = LEAF_OUTLINE
	leaf.add_child(vein)
	add_child(leaf)

	var origin := Vector2(
		_rng.randf_range(LEAF_SOURCE.position.x, LEAF_SOURCE.end.x),
		_rng.randf_range(LEAF_SOURCE.position.y, LEAF_SOURCE.end.y))
	leaf.position = origin
	leaf.modulate.a = 0.0
	_leaves.append({
		"node": leaf,
		"origin": origin,
		"age": 0.0,
		"life": _rng.randf_range(8.0, 12.0),
		"fall": _rng.randf_range(28.0, 42.0),
		"drift": _rng.randf_range(10.0, 24.0),
		"sway_width": _rng.randf_range(16.0, 30.0),
		"sway_speed": _rng.randf_range(1.6, 2.4),
		"tumble": _rng.randf_range(1.2, 2.2),
		"phase": _rng.randf_range(0.0, TAU),
		"tilt": _rng.randf_range(-0.6, 0.6),
		"size": _rng.randf_range(1.5, 2.0),
	})


func _leaf_points() -> PackedVector2Array:
	# A pointed oval with rounded shoulders, 18 px long before scaling.
	var points := PackedVector2Array()
	for i in 16:
		var a := TAU * float(i) / 16.0
		var x := cos(a) * 9.0
		var y := sin(a) * 4.6 * (1.0 - 0.35 * cos(a))
		points.append(Vector2(x, y))
	return points
