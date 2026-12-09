class_name PeriodicTableParchment
extends Control

## Pergaminho reutiliz?vel com revela??o e inspe??o dos elementos descobertos.

signal element_selected(element_id: String)

enum CellState { UNDISCOVERED, DISCOVERED }

const CELL_RECTS: Dictionary[String, Rect2] = {
	"H": Rect2(54, 209, 73, 32),
	"Na": Rect2(54, 273, 73, 36),
	"Zn": Rect2(338, 309, 71, 37),
}
const SYMBOL_FONT_FILE: Font = preload("res://assets/fonts/EBGaramond.ttf")
const FRAME: Texture2D = preload("res://assets/sprites/intro/mendeleev_discovery/cell_ornate_frame_9patch.png")
const WASH: Texture2D = preload("res://assets/sprites/intro/mendeleev_discovery/cell_ink_wash_mask.png")
const SHIMMER: Shader = preload("res://assets/shaders/parchment_shimmer.gdshader")

class DiscoveryCell:
	var state: CellState = CellState.UNDISCOVERED
	var revealing: bool = false
	var wash: TextureRect
	var frame: NinePatchRect
	var aura: TextureRect
	var shimmer: ShaderMaterial
	var core: TextureRect
	var rays: TextureRect
	var symbol: Label
	var sparks: CPUParticles2D
	var hit: Button
	var idle: Tween
	var sweep: Tween
	var hover: Tween

var _cells: Dictionary[String, DiscoveryCell] = {}
var _symbol_font: FontVariation = FontVariation.new()
var _interactive: bool = false
var _additive: CanvasItemMaterial = CanvasItemMaterial.new()


func _ready() -> void:
	_symbol_font.base_font = SYMBOL_FONT_FILE
	_symbol_font.variation_opentype = { TextServerManager.get_primary_interface().name_to_tag("wght"): 700 }
	_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var core: Texture2D = _make_light_texture(true)
	var rays: Texture2D = _make_light_texture(false)
	var glow: GradientTexture2D = GradientTexture2D.new()
	var gradient: Gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color("#FFE394"), Color(1.0, 0.68, 0.25, 0.0)])
	glow.gradient = gradient
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 0.5)
	for element_id: String in CELL_RECTS:
		_cells[element_id] = _build_cell(element_id, CELL_RECTS[element_id], core, rays, glow)
		set_cell_state(element_id, CellState.UNDISCOVERED)
	var light: TextureRect = _add_texture(self, "TableLightOverlay", glow, Rect2(348, 180, 390, 280))
	light.material = _additive
	light.modulate.a = 0.12


func set_interactive(enabled: bool) -> void:
	_interactive = enabled
	for cell: DiscoveryCell in _cells.values():
		_update_hit(cell)
		_set_hover(cell, false)


func set_cell_state(element_id: String, state: CellState) -> void:
	var cell: DiscoveryCell = _cells.get(element_id)
	if cell == null or cell.revealing:
		return
	if cell.idle:
		cell.idle.kill()
	if cell.sweep:
		cell.sweep.kill()
	if cell.hover:
		cell.hover.kill()
	cell.state = state
	var discovered: bool = state == CellState.DISCOVERED
	cell.wash.modulate.a = 0.32 if discovered else 0.0
	cell.frame.modulate = Color(1, 1, 1, 0.88 if discovered else 0.0)
	cell.aura.modulate.a = 0.38 if discovered else 0.0
	cell.symbol.modulate.a = 1.0 if discovered else 0.0
	cell.symbol.scale = Vector2.ONE
	cell.shimmer.set_shader_parameter("sweep_progress", 0.0)
	_update_hit(cell)
	if discovered:
		_start_idle(cell)


func reveal_element(element_id: String) -> void:
	var cell: DiscoveryCell = _cells.get(element_id)
	if cell == null or cell.revealing or cell.state == CellState.DISCOVERED:
		return
	cell.revealing = true
	cell.core.scale = Vector2.ONE * 0.5
	cell.rays.scale = Vector2.ONE * 0.35
	cell.symbol.scale = Vector2.ONE * 0.72
	var cycle: Tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	cycle.tween_property(cell.core, "modulate:a", 1.0, 0.25)
	cycle.tween_property(cell.core, "scale", Vector2.ONE * 1.15, 0.25)
	cycle.tween_property(cell.rays, "modulate:a", 0.95, 0.16).set_delay(0.25)
	cycle.tween_property(cell.rays, "scale", Vector2.ONE * 1.30, 0.60).set_delay(0.25)
	cycle.tween_property(cell.rays, "rotation_degrees", 15.0, 0.60).set_delay(0.25)
	cycle.tween_callback(cell.sparks.restart).set_delay(0.55)
	cycle.tween_property(cell.symbol, "modulate:a", 1.0, 0.15).set_delay(0.25)
	cycle.tween_property(cell.symbol, "scale", Vector2.ONE * 1.06, 0.18).set_delay(0.25).set_trans(Tween.TRANS_BACK)
	cycle.tween_property(cell.symbol, "scale", Vector2.ONE, 0.10).from(Vector2.ONE * 1.06).set_delay(0.43)
	cycle.tween_property(cell.core, "modulate:a", 0.0, 0.35).from(1.0).set_delay(0.85)
	cycle.tween_property(cell.rays, "modulate:a", 0.0, 0.35).from(0.95).set_delay(0.85)

	cycle.tween_property(cell.wash, "modulate:a", 0.32, 0.35).set_delay(0.85)
	cycle.tween_property(cell.frame, "modulate:a", 0.88, 0.35).set_delay(0.85)
	cycle.tween_property(cell.aura, "modulate:a", 0.38, 0.35).set_delay(0.85)
	cycle.tween_callback(_play_sweep.bind(cell, 0.45)).set_delay(0.85)
	await cycle.finished
	cell.revealing = false
	cell.state = CellState.DISCOVERED
	_update_hit(cell)
	_start_idle(cell)


func _start_idle(cell: DiscoveryCell) -> void:
	cell.idle = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	cell.idle.tween_property(cell.aura, "modulate:a", 0.24, 1.10)
	cell.idle.tween_property(cell.aura, "modulate:a", 0.44, 1.10)
	if not cell.sweep or not cell.sweep.is_running():
		_start_idle_sweep(cell)


func _start_idle_sweep(cell: DiscoveryCell) -> void:
	cell.sweep = create_tween().set_loops()
	cell.sweep.tween_interval(3.55)
	cell.sweep.tween_method(_set_sweep.bind(cell), 0.0, 1.0, 0.45)


func _play_sweep(cell: DiscoveryCell, duration: float) -> void:
	if cell.sweep:
		cell.sweep.kill()
	cell.sweep = create_tween()
	cell.sweep.tween_method(_set_sweep.bind(cell), 0.0, 1.0, duration)
	cell.sweep.tween_callback(_start_idle_sweep.bind(cell))


func _set_sweep(progress: float, cell: DiscoveryCell) -> void:
	cell.shimmer.set_shader_parameter("sweep_progress", progress)


func _update_hit(cell: DiscoveryCell) -> void:
	cell.hit.visible = _interactive and cell.state == CellState.DISCOVERED


func _set_hover(cell: DiscoveryCell, hovered: bool) -> void:
	if cell.state != CellState.DISCOVERED:
		return
	if cell.hover:
		cell.hover.kill()
	if cell.idle:
		cell.idle.kill()
	cell.hover = create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	cell.hover.tween_property(cell.aura, "modulate:a", 0.65 if hovered else 0.38, 0.15)
	cell.hover.tween_property(cell.frame, "modulate", Color(1, 0.89, 0.54, 0.88) if hovered else Color(1, 1, 1, 0.88), 0.15)
	cell.hover.tween_property(cell.symbol, "scale", Vector2.ONE * (1.06 if hovered else 1.0), 0.15)
	if not hovered:
		cell.hover.chain().tween_callback(_start_idle.bind(cell))


func _select_element(element_id: String, cell: DiscoveryCell) -> void:
	_play_sweep(cell, 0.10)
	element_selected.emit(element_id)


func _build_cell(element: String, rect: Rect2, core_texture: Texture2D, ray_texture: Texture2D, glow: Texture2D) -> DiscoveryCell:
	var slot: Control = Control.new()
	slot.name = "ElementCell_" + element
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.position = rect.position
	slot.size = rect.size
	$ParchmentGrid.add_child(slot)
	var cell: DiscoveryCell = DiscoveryCell.new()
	var bounds: Rect2 = Rect2(Vector2.ZERO, rect.size)
	cell.wash = _add_texture(slot, "InkWashFill", WASH, bounds)
	cell.wash.self_modulate = Color("#BE761C")
	cell.frame = NinePatchRect.new()
	cell.frame.name = "OrnateFrame"
	cell.frame.texture = FRAME
	cell.frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.frame.size = rect.size
	for side: Side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		cell.frame.set_patch_margin(side, 14)
	slot.add_child(cell.frame)
	var shimmer: ColorRect = ColorRect.new()
	shimmer.name = "ShimmerSweep"
	shimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shimmer.size = rect.size
	cell.shimmer = ShaderMaterial.new()
	cell.shimmer.shader = SHIMMER
	shimmer.material = cell.shimmer
	cell.aura = _add_texture(slot, "CellAuraGlow", glow, bounds)
	cell.aura.material = _additive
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
	cell.symbol.add_theme_font_override("font", _symbol_font)
	cell.symbol.add_theme_font_size_override("font_size", 29)
	cell.symbol.add_theme_color_override("font_color", Color("#23140A"))
	cell.symbol.add_theme_constant_override("outline_size", 1)
	cell.symbol.add_theme_color_override("font_outline_color", Color(0.96, 0.78, 0.42, 0.35))
	cell.symbol.position.y = -2.0
	cell.symbol.size = rect.size
	cell.symbol.pivot_offset = center
	cell.symbol.modulate.a = 0.0
	slot.add_child(cell.symbol)
	slot.add_child(shimmer)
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

	cell.hit = Button.new()
	cell.hit.name = "HitButton"
	cell.hit.flat = true
	cell.hit.tooltip_text = element
	cell.hit.size = rect.size
	for style: String in ["normal", "hover", "pressed", "focus"]:
		cell.hit.add_theme_stylebox_override(style, StyleBoxEmpty.new())
	cell.hit.mouse_entered.connect(_set_hover.bind(cell, true))
	cell.hit.mouse_exited.connect(_set_hover.bind(cell, false))
	cell.hit.focus_entered.connect(_set_hover.bind(cell, true))
	cell.hit.focus_exited.connect(_set_hover.bind(cell, false))
	cell.hit.pressed.connect(_select_element.bind(element, cell))
	slot.add_child(cell.hit)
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


