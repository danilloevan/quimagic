extends Control

## Revela H, Na e Zn na tabela de Mendeleev antes da despedida na clareira.

const NEXT_SCENE: String = "res://scenes/intro/mendeleev_map_handover_intro.tscn"
const DESIGN_SIZE: Vector2 = Vector2(1280, 720)
const ART_SIZE: Vector2 = Vector2(1140, 641)
const BACKGROUND: Texture2D = preload("res://assets/sprites/intro/mendeleev_discovery/mendeleev_room_board_bg.png")
const FACE_PATCH: Texture2D = preload("res://assets/sprites/intro/mendeleev_discovery/mendeleev_eureka_face_patch.png")
const SFX_DISCOVERY_PATH: String = "res://assets/audio/sfx_element_sparkle.ogg"
const FADE_TIME: float = 0.45

var _safe_frame: Control
var _fade: ColorRect
var _face: TextureRect
var _streaks: Control
var _next_button: Button
var _discovery_sound: AudioStreamPlayer
const PERIODIC_TABLE: PackedScene = preload("res://scenes/ui/components/periodic_table_parchment.tscn")
const ELEMENT_IDS: Array[String] = ["H", "Na", "Zn"]

var _periodic_table: PeriodicTableParchment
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
	stage.clip_contents = true
	stage.scale = DESIGN_SIZE / ART_SIZE
	_add_texture(stage, "Background", BACKGROUND, Rect2(Vector2.ZERO, ART_SIZE))
	_build_ambient(_make_layer(stage, "AmbientLayer"))
	_build_reaction(_make_layer(stage, "MendeleevReactionLayer"))
	var mount: Control = _make_layer(stage, "PeriodicTableMount")
	mount.position = Vector2(348, 0)
	_periodic_table = PERIODIC_TABLE.instantiate() as PeriodicTableParchment
	mount.add_child(_periodic_table)
	_periodic_table.set_interactive(false)
	_build_button(_make_layer(_safe_frame, "UiOverlay"))
	_fade = _add_overlay("FadeOverlay", Color.BLACK)
	_fade.z_index = 100
	_discovery_sound = AudioStreamPlayer.new()
	_discovery_sound.name = "SfxDiscoveryPlayer"
	if ResourceLoader.exists(SFX_DISCOVERY_PATH):
		_discovery_sound.stream = load(SFX_DISCOVERY_PATH) as AudioStream
	add_child(_discovery_sound)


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
	for index: int in range(ELEMENT_IDS.size()):
		var is_last: bool = index == ELEMENT_IDS.size() - 1
		if _discovery_sound.stream:
			_discovery_sound.pitch_scale = 1.0 + 0.08 * index
			_discovery_sound.play()
		_trigger_mendeleev_eureka(is_last)
		await _periodic_table.reveal_element(ELEMENT_IDS[index])
		if not is_last:
			await get_tree().create_timer(0.20, false).timeout

	_next_button.modulate.a = 0.0
	_next_button.scale = Vector2.ONE * 0.92
	_next_button.show()
	var appear: Tween = create_tween().set_parallel()
	appear.tween_property(_next_button, "modulate:a", 1.0, 0.25)
	appear.tween_property(_next_button, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await appear.finished
	_next_button.disabled = false


func _trigger_mendeleev_eureka(is_last: bool) -> void:
	_streaks.scale = Vector2.ONE * 0.30
	var reaction: Tween = create_tween().set_parallel()
	reaction.tween_property(_face, "modulate:a", 1.0, 0.10).set_delay(0.25)
	reaction.tween_property(_streaks, "modulate:a", 1.0, 0.18).set_delay(0.25)
	reaction.tween_property(_streaks, "scale", Vector2.ONE * 1.12, 0.12).set_delay(0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reaction.tween_property(_streaks, "scale", Vector2.ONE, 0.06).from(Vector2.ONE * 1.12).set_delay(0.37)
	var settle_delay: float = 1.30 if is_last else 1.0
	reaction.tween_property(_face, "modulate:a", 0.0, 0.20).from(1.0).set_delay(settle_delay)
	reaction.tween_property(_streaks, "modulate:a", 0.0, 0.20).from(1.0).set_delay(settle_delay)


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
