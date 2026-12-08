extends Control

## Revela H, Na e Zn na tabela de Mendeleev antes da despedida na clareira.

class DiscoveryCell:
	var border: Panel
	var core: TextureRect
	var rays: TextureRect
	var symbol: Label
	var sparks: CPUParticles2D

const NEXT_SCENE: String = "res://scenes/intro/mendeleev_map_handover_intro.tscn"
const DESIGN_SIZE: Vector2 = Vector2(1280, 720)
const ART_SIZE: Vector2 = Vector2(1140, 641)
const BACKGROUND: Texture2D = preload("res://assets/sprites/intro/mendeleev_discovery/mendeleev_periodic_table_bg.png")
const FACE_PATCH: Texture2D = preload("res://assets/sprites/intro/mendeleev_discovery/mendeleev_eureka_face_patch.png")
const FADE_TIME: float = 0.45

var _safe_frame: Control
var _fade: ColorRect
var _face: TextureRect
var _streaks: Control
var _next_button: Button
var _cells: Array[DiscoveryCell] = []
var _additive: CanvasItemMaterial = CanvasItemMaterial.new()
var _is_transitioning: bool = false


func _ready() -> void:
	_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_build_stage()
	resized.connect(_sync_stage_transform)
	_sync_stage_transform()
	await _play_sequence()


func _build_stage() -> void:
	_add_overlay("StageBackdrop", Color("#2B163B"))
	_safe_frame = _make_layer(self, "SafeFrame")
	_safe_frame.size = DESIGN_SIZE
	_safe_frame.clip_contents = true
	var stage: Control = _make_layer(_safe_frame, "StageRoot")
	stage.size = ART_SIZE
	stage.scale = DESIGN_SIZE / ART_SIZE
	_add_texture(stage, "Background", BACKGROUND, Rect2(Vector2.ZERO, ART_SIZE))
	_build_ambient(_make_layer(stage, "AmbientLayer"))
	_build_reaction(_make_layer(stage, "MendeleevReactionLayer"))
	var table: Control = _make_layer(stage, "PeriodicTableLayer")
	var core_texture: ImageTexture = _make_light_texture(true)
	var ray_texture: ImageTexture = _make_light_texture(false)
	var serif: SystemFont = SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "DejaVu Serif", "serif"])
	serif.font_weight = 700
	_cells.append(_build_cell(table, "H", Rect2(409, 179, 61, 40), serif, core_texture, ray_texture))
	_cells.append(_build_cell(table, "Na", Rect2(399, 273, 67, 34), serif, core_texture, ray_texture))
	_cells.append(_build_cell(table, "Zn", Rect2(681, 312, 72, 33), serif, core_texture, ray_texture))
	_build_button(_make_layer(_safe_frame, "UiOverlay"))
	_fade = _add_overlay("FadeOverlay", Color.BLACK)
	_fade.z_index = 100


func _sync_stage_transform() -> void:
	var ratio: float = minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	_safe_frame.scale = Vector2.ONE * ratio
	_safe_frame.position = (size - DESIGN_SIZE * ratio) * 0.5


func _build_ambient(layer: Control) -> void:
	var soft_light: GradientTexture2D = GradientTexture2D.new()
	var gradient: Gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color("#FFB850"), Color(1, 0.55, 0.1, 0)])
	soft_light.gradient = gradient
	soft_light.fill = GradientTexture2D.FILL_RADIAL
	soft_light.fill_from = Vector2(0.5, 0.5)
	soft_light.fill_to = Vector2(1, 0.5)
	var lantern: TextureRect = _add_texture(layer, "HangingLanternGlow", soft_light, Rect2(24, 15, 116, 116))
	var candle: TextureRect = _add_texture(layer, "DeskCandleGlow", soft_light, Rect2(909, 431, 88, 88))
	lantern.material = _additive
	candle.material = _additive
	lantern.modulate.a = 0.22
	candle.modulate.a = 0.40
	var pulse: Tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property(lantern, "modulate:a", 0.40, 0.8)
	pulse.parallel().tween_property(candle, "modulate:a", 0.22, 0.8)
	pulse.tween_property(lantern, "modulate:a", 0.22, 0.8)
	pulse.parallel().tween_property(candle, "modulate:a", 0.40, 0.8)


func _build_reaction(layer: Control) -> void:
	_face = _add_texture(layer, "EurekaFacePatch", FACE_PATCH, Rect2(182, 258, 50, 40))
	_face.modulate.a = 0.0
	_streaks = _make_layer(layer, "EurekaStreaks")
	_streaks.position = Vector2(250, 269)
	_streaks.modulate.a = 0.0
	var shapes: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(1, -8), Vector2(14, -30), Vector2(22, -23), Vector2(5, -5)]),
		PackedVector2Array([Vector2(7, 0), Vector2(32, -12), Vector2(35, -4), Vector2(8, 4)]),
		PackedVector2Array([Vector2(8, 10), Vector2(32, 12), Vector2(29, 20), Vector2(7, 14)]),
	]
	for points: PackedVector2Array in shapes:
		var streak: Polygon2D = Polygon2D.new()
		streak.polygon = points
		streak.color = Color("#FFE600")
		_streaks.add_child(streak)
		var outline: Line2D = Line2D.new()
		outline.points = points
		outline.closed = true
		outline.width = 1.5
		outline.default_color = Color("#593619")
		streak.add_child(outline)


func _build_cell(table: Control, element: String, rect: Rect2, font: Font, core_texture: Texture2D, ray_texture: Texture2D) -> DiscoveryCell:
	var slot: Control = _make_layer(table, "CellSlot_" + element)
	slot.position = rect.position
	slot.size = rect.size
	var cell: DiscoveryCell = DiscoveryCell.new()
	var border_style: StyleBoxFlat = StyleBoxFlat.new()
	border_style.bg_color = Color(1, 0.75, 0.18, 0.12)
	border_style.border_color = Color("#D97706")
	border_style.set_border_width_all(2)
	cell.border = Panel.new()
	cell.border.name = "HighlightBorder"
	cell.border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.border.size = rect.size
	cell.border.modulate.a = 0.0
	cell.border.add_theme_stylebox_override("panel", border_style)
	slot.add_child(cell.border)
	var center: Vector2 = rect.size * 0.5
	cell.core = _add_texture(slot, "CoreDiamondFlash", core_texture, Rect2(center - Vector2(57, 57), Vector2(114, 114)))
	cell.rays = _add_texture(slot, "StarburstRays", ray_texture, Rect2(center - Vector2(71, 71), Vector2(142, 142)))
	cell.core.material = _additive
	cell.rays.material = _additive
	cell.core.modulate.a = 0.0
	cell.rays.modulate.a = 0.0
	cell.symbol = Label.new()
	cell.symbol.name = "ElementSymbolLabel"
	cell.symbol.text = element
	cell.symbol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.symbol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cell.symbol.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cell.symbol.add_theme_font_override("font", font)
	cell.symbol.add_theme_font_size_override("font_size", 29)
	cell.symbol.add_theme_color_override("font_color", Color("#1B1109"))
	cell.symbol.size = rect.size
	cell.symbol.pivot_offset = center
	cell.symbol.modulate.a = 0.0
	slot.add_child(cell.symbol)
	cell.sparks = CPUParticles2D.new()
	cell.sparks.name = "SparkParticles"
	cell.sparks.position = center
	cell.sparks.emitting = false
	cell.sparks.one_shot = true
	cell.sparks.amount = 22
	cell.sparks.lifetime = 0.55
	cell.sparks.explosiveness = 0.95
	cell.sparks.spread = 180.0
	cell.sparks.gravity = Vector2(0, 66)
	cell.sparks.initial_velocity_min = 38.0
	cell.sparks.initial_velocity_max = 115.0
	cell.sparks.scale_amount_min = 1.4
	cell.sparks.scale_amount_max = 3.2
	cell.sparks.color = Color("#FFE78B")
	cell.sparks.material = _additive
	slot.add_child(cell.sparks)
	return cell


func _make_light_texture(diamond: bool) -> ImageTexture:
	const EDGE: int = 96
	var pixels: Image = Image.create(EDGE, EDGE, false, Image.FORMAT_RGBA8)
	for y: int in range(EDGE):
		for x: int in range(EDGE):
			var point: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5)) / (EDGE * 0.5) - Vector2.ONE
			var radius: float = point.length()
			var power: float
			if diamond:
				power = pow(maxf(0.0, 1.0 - absf(point.x) - absf(point.y)), 1.65)
			else:
				var angle: float = point.angle()
				var spoke: float = pow(0.5 + 0.5 * cos(10.0 * angle), 9.0)
				var reach: float = 0.72 + 0.23 * sin(3.0 * angle + 0.4)
				power = maxf(0.0, 1.0 - radius / reach) * spoke
				power = maxf(power, pow(maxf(0.0, 1.0 - radius), 9.0))
			var tint: Color = Color("#FFD000").lerp(Color.WHITE, smoothstep(0.37, 0.76, power))
			tint.a = clampf(power * 1.65, 0.0, 1.0)
			pixels.set_pixel(x, y, tint)
	return ImageTexture.create_from_image(pixels)


func _build_button(overlay: Control) -> void:
	_next_button = Button.new()
	_next_button.name = "NextButton"
	_next_button.text = "Próximo"
	_next_button.position = Vector2(1042, 641)
	_next_button.size = Vector2(206, 48)
	_next_button.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_button.add_theme_font_size_override("font_size", 22)
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color("#98F5FF")
	normal.border_color = Color("#225566")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(24)
	normal.shadow_color = Color(0.06, 0.64, 0.75, 0.50)
	normal.shadow_size = 6
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#C9FBFF")
	hover.shadow_size = 9
	_next_button.add_theme_stylebox_override("normal", normal)
	_next_button.add_theme_stylebox_override("hover", hover)
	_next_button.add_theme_stylebox_override("pressed", hover)
	_next_button.add_theme_stylebox_override("focus", hover)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_next_button.add_theme_color_override(color_name, Color("#141020"))
	_next_button.hide()
	_next_button.disabled = true
	overlay.add_child(_next_button)
	UITheme.apply_button_juiciness(_next_button, 1.08, 0.95)
	_next_button.focus_mode = Control.FOCUS_ALL
	_next_button.pressed.connect(_on_next_pressed)


func _play_sequence() -> void:
	var intro: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	intro.tween_property(_fade, "color:a", 0.0, FADE_TIME)
	intro.tween_interval(0.35)
	await intro.finished
	for index: int in range(_cells.size()):
		var is_last: bool = index == _cells.size() - 1
		await _reveal_cell(_cells[index], is_last)
		if not is_last:
			await get_tree().create_timer(0.20, false).timeout

	var pulse: Tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	for cell: DiscoveryCell in _cells:
		pulse.parallel().tween_property(cell.border, "modulate:a", 0.75, 0.70)
	pulse.chain().tween_property(_cells[0].border, "modulate:a", 1.0, 0.70)
	for index: int in range(1, _cells.size()):
		pulse.parallel().tween_property(_cells[index].border, "modulate:a", 1.0, 0.70)
	_next_button.modulate.a = 0.0
	_next_button.scale = Vector2.ONE * 0.92
	_next_button.show()
	var appear: Tween = create_tween().set_parallel()
	appear.tween_property(_next_button, "modulate:a", 1.0, 0.25)
	appear.tween_property(_next_button, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await appear.finished
	_next_button.disabled = false


func _reveal_cell(cell: DiscoveryCell, is_last: bool) -> void:
	cell.core.scale = Vector2.ONE * 0.5
	cell.rays.scale = Vector2.ONE * 0.35
	cell.symbol.scale = Vector2.ONE * 0.60
	_streaks.scale = Vector2.ONE * 0.30
	var cycle: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	cycle.tween_property(cell.core, "modulate:a", 1.0, 0.25)
	cycle.tween_property(cell.core, "scale", Vector2.ONE * 1.15, 0.25)
	cycle.tween_property(cell.rays, "modulate:a", 0.95, 0.16).set_delay(0.25)
	cycle.tween_property(cell.rays, "scale", Vector2.ONE * 1.30, 0.60).set_delay(0.25)
	cycle.tween_property(cell.rays, "rotation_degrees", 15.0, 0.60).set_delay(0.25)
	cycle.tween_callback(cell.sparks.restart).set_delay(0.25)
	cycle.tween_property(cell.symbol, "modulate:a", 1.0, 0.12).set_delay(0.25)
	cycle.tween_property(cell.symbol, "scale", Vector2.ONE * 1.08, 0.18).set_delay(0.25).set_trans(Tween.TRANS_BACK)
	cycle.tween_property(cell.symbol, "scale", Vector2.ONE, 0.10).set_delay(0.43)
	cycle.tween_property(_face, "modulate:a", 1.0, 0.10).set_delay(0.25)
	cycle.tween_property(_streaks, "modulate:a", 1.0, 0.18).set_delay(0.25)
	cycle.tween_property(_streaks, "scale", Vector2.ONE * 1.12, 0.13).set_delay(0.25).set_trans(Tween.TRANS_BACK)
	cycle.tween_property(_streaks, "scale", Vector2.ONE, 0.32).set_delay(0.38).set_trans(Tween.TRANS_SINE)
	cycle.tween_property(cell.core, "modulate:a", 0.0, 0.35).set_delay(0.85)
	cycle.tween_property(cell.rays, "modulate:a", 0.0, 0.35).set_delay(0.85)
	cycle.tween_property(cell.border, "modulate:a", 1.0, 0.35).set_delay(0.85)
	if not is_last:
		cycle.tween_property(_face, "modulate:a", 0.0, 0.20).set_delay(1.0)
		cycle.tween_property(_streaks, "modulate:a", 0.0, 0.20).set_delay(1.0)
	await cycle.finished
	if is_last:
		var settle: Tween = create_tween().set_parallel()
		settle.tween_property(_face, "modulate:a", 0.0, 0.20).set_delay(0.30)
		settle.tween_property(_streaks, "modulate:a", 0.0, 0.20).set_delay(0.30)


func _on_next_pressed() -> void:
	if _is_transitioning or _next_button.disabled:
		return
	_is_transitioning = true
	_next_button.disabled = true
	var fade_out: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(_fade, "color:a", 1.0, FADE_TIME)
	await fade_out.finished
	get_tree().change_scene_to_file(NEXT_SCENE)


func _make_layer(parent: Control, layer_name: String) -> Control:
	var layer: Control = Control.new()
	layer.name = layer_name
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(layer)
	return layer


func _add_texture(parent: Control, texture_name: String, texture: Texture2D, rect: Rect2) -> TextureRect:
	var node: TextureRect = TextureRect.new()
	node.name = texture_name
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = rect.position
	node.size = rect.size
	node.pivot_offset = rect.size * 0.5
	parent.add_child(node)
	return node


func _add_overlay(overlay_name: String, color: Color) -> ColorRect:
	var overlay: ColorRect = ColorRect.new()
	overlay.name = overlay_name
	overlay.color = color
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return overlay
