extends Control

## Despedida na clareira e entrega do Mapa do Reino.

const NEXT_SCENE: String = "res://scenes/world/world.tscn"
const DESIGN_SIZE: Vector2 = Vector2(1280, 720)
const ART_SCALE: float = 1280.0 / 818.0
# A arte original começa abaixo da extensão da copa.
const ART_OFFSET: Vector2 = Vector2(0, 144)
const ART_PATH: String = "res://assets/sprites/intro/mendeleev_map_handover/"
const BACKGROUND: Texture2D = preload(ART_PATH + "mendeleev_map_handover_bg.png")
const MAP_PATCH: Texture2D = preload(ART_PATH + "hidra_held_map_patch.png")
const TOKEN: Texture2D = preload(ART_PATH + "rolled_map_token.png")
const FAIRY_BODY: Texture2D = preload(ART_PATH + "miriam_fairy_body.png")
const WING_LEFT: Texture2D = preload(ART_PATH + "miriam_wing_left.png")
const WING_RIGHT: Texture2D = preload(ART_PATH + "miriam_wing_right.png")
const STREAKS: Texture2D = preload(ART_PATH + "miriam_excitement_streaks.png")
const ICON_PLAY: Texture2D = preload("res://assets/sprites/intro/icon_play.svg")
const ICON_PAUSE: Texture2D = preload("res://assets/sprites/intro/icon_pause.svg")

const MAP_START: Vector2 = Vector2(431, 552)
const MAP_END: Vector2 = Vector2(802, 646)
const HIDRA_RECT: Rect2 = Rect2(396, 22, 616, 176)
const HIDRA_TAIL: Vector2 = Vector2(800, 440)
const DIALOGUE_LINES: Array[Dictionary] = [
	{
		"speaker": "mendeleev",
		"rect": Rect2(34, 18, 730, 180),
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": Vector2(361, 352),
		"text": "Obrigado, Hidra! Espero que consiga encontrar os outros elementos. Já estou muito velhinho e conto com a sua ajuda, minha jovem. Entrego a você o mapa do meu reino. Que ele guie seus passos e que tenha muita sorte nessa jornada!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL,
		"text": "Muito obrigada, Mendeleev! Eu vou conseguir! Com a ajuda da minha professora Miriam e dos meus amigos magos, vamos encontrar os elementos que faltam e completar a Tabela Periódica!",
	},
	{
		"speaker": "miriam",
		"rect": Rect2(714, 126, 360, 150),
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": Vector2(1110, 426),
		"text": "E pode contar comigo também! Ainda temos muitas descobertas pela frente!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL,
		"text": "Obrigada por todo o aprendizado até aqui, Mendeleev! Nossa aventura está apenas começando!",
	},
]

var _safe_frame: Control
var _fade: ColorRect
var _dialogue: DialogueController
var _play_button: Button
var _play_icon: TextureRect
var _next_button: Button
var _fairy_rig: Control
var _fairy_reaction: Control
var _streaks: TextureRect
var _handshake_glow: TextureRect
var _token: Control
var _trail: CPUParticles2D
var _held_map: TextureRect
var _flash: TextureRect
var _sparkles: CPUParticles2D
var _handover_tween: Tween
var _additive: CanvasItemMaterial = CanvasItemMaterial.new()
var _puff: GradientTexture2D
var _is_transitioning: bool = false


func _ready() -> void:
	_additive.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_puff = _make_puff()
	_build_stage()
	resized.connect(_sync_stage_transform)
	_sync_stage_transform()

	var fade_in: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(_fade, "color:a", 0.0, 0.35)
	await fade_in.finished
	_play_button.disabled = false
	_next_button.disabled = false
	_dialogue.start_dialogue(DIALOGUE_LINES)


func _build_stage() -> void:
	_add_overlay("StageBackdrop", Color("#2B163B"))
	_safe_frame = _layer(self, "SafeFrame")
	_safe_frame.size = DESIGN_SIZE
	var stage: Control = _layer(_safe_frame, "StageRoot")
	stage.size = DESIGN_SIZE
	stage.clip_contents = true
	_texture(stage, "Background", BACKGROUND, Rect2(Vector2.ZERO, DESIGN_SIZE))
	_build_ambient(_layer(stage, "AmbientLayer"))
	_build_fairy(_layer(stage, "MiriamFairyLayer"))
	_build_handover(_layer(stage, "MapHandoverLayer"))
	_build_ui(_layer(_safe_frame, "UiOverlay"))
	_fade = _add_overlay("FadeOverlay", Color.BLACK)
	_fade.z_index = 100


func _sync_stage_transform() -> void:
	var ratio: float = minf(size.x / DESIGN_SIZE.x, size.y / DESIGN_SIZE.y)
	_safe_frame.scale = Vector2.ONE * ratio
	_safe_frame.position = (size - DESIGN_SIZE * ratio) * 0.5


func _build_ambient(layer: Control) -> void:
	var portal: TextureRect = _glow(layer, "ArchPortalGlow", Vector2(562, 441), Vector2(85, 188), Color(0.20, 0.73, 1.0, 0.18))
	var pulse: Tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(portal, "modulate:a", 0.38, 1.5)
	pulse.tween_property(portal, "modulate:a", 0.18, 1.5)

	var pollen: CPUParticles2D = _particles(layer, "ForestPollenParticles", Vector2(640, 429), 34, 4.0, Color("#FFE6A0"))
	pollen.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pollen.emission_rect_extents = Vector2(590, 220)
	pollen.gravity = Vector2(2, -6)
	pollen.initial_velocity_min = 3.0
	pollen.initial_velocity_max = 12.0
	pollen.scale_amount_min = 0.12
	pollen.scale_amount_max = 0.30
	pollen.preprocess = 4.0
	pollen.emitting = true


func _build_fairy(layer: Control) -> void:
	_fairy_rig = _layer(layer, "MiriamFairyRig")
	_fairy_reaction = _layer(_fairy_rig, "MiriamReaction")
	var aura: TextureRect = _glow(_fairy_reaction, "MiriamAuraGlow", Vector2(1140, 505), Vector2(308, 350), Color(0.42, 0.82, 1.0, 0.14))
	var left: TextureRect = _sprite(_fairy_reaction, "WingLeft", WING_LEFT, Vector2(653, 200))
	var right: TextureRect = _sprite(_fairy_reaction, "WingRight", WING_RIGHT, Vector2(727, 162))
	left.pivot_offset = Vector2(39, 42) * ART_SCALE
	right.pivot_offset = Vector2(8, 83) * ART_SCALE
	_sprite(_fairy_reaction, "FairyBody", FAIRY_BODY, Vector2(652, 112))
	_streaks = _sprite(_fairy_reaction, "ExcitementStreaks", STREAKS, Vector2(634, 114))
	_streaks.hide()
	_flap_wing(left, -1.0)
	_flap_wing(right, 1.0)

	var hover: Tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_fairy_rig.position.y = 2.5
	hover.tween_property(_fairy_rig, "position:y", -2.5, 0.70)
	hover.parallel().tween_property(aura, "modulate:a", 0.24, 0.70)
	hover.tween_property(_fairy_rig, "position:y", 2.5, 0.70)
	hover.parallel().tween_property(aura, "modulate:a", 0.14, 0.70)


func _flap_wing(wing: TextureRect, direction: float) -> void:
	wing.rotation_degrees = 8.0 * direction
	var flap: Tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flap.tween_property(wing, "scale:x", 0.42, 0.10)
	flap.parallel().tween_property(wing, "rotation_degrees", -10.0 * direction, 0.10)
	flap.parallel().tween_property(wing, "self_modulate:a", 0.80, 0.10)
	flap.tween_property(wing, "scale:x", 1.0, 0.10)
	flap.parallel().tween_property(wing, "rotation_degrees", 8.0 * direction, 0.10)
	flap.parallel().tween_property(wing, "self_modulate:a", 1.0, 0.10)


func _build_handover(layer: Control) -> void:
	_handshake_glow = _glow(layer, "HandshakeGlow", Vector2(548, 649), Vector2(160, 145), Color(1, 0.72, 0.26, 0))
	_token = _layer(layer, "RolledMapToken")
	_token.position = MAP_START
	_glow(_token, "TokenGlow", Vector2.ZERO, Vector2(160, 110), Color(1, 0.66, 0.16, 0.65))
	_texture(_token, "TokenSprite", TOKEN, Rect2(-48, -24, 96, 48))
	_trail = _particles(_token, "MapTrailParticles", Vector2.ZERO, 20, 0.4, Color("#FFD572"))
	_trail.gravity = Vector2(0, 35)
	_trail.initial_velocity_min = 8.0
	_trail.initial_velocity_max = 28.0
	_held_map = _sprite(layer, "HidraHeldMapPatch", MAP_PATCH, Vector2(434, 278))
	_flash = _glow(layer, "MapRevealFlash", MAP_END, Vector2(285, 230), Color(1, 0.75, 0.30, 0))
	_flash.texture = _make_flash()
	_sparkles = _particles(layer, "MapSparkleParticles", MAP_END, 32, 0.55, Color("#FFE184"))
	_sparkles.one_shot = true
	_sparkles.explosiveness = 0.95
	_sparkles.gravity = Vector2(0, 85)
	_sparkles.initial_velocity_min = 65.0
	_sparkles.initial_velocity_max = 225.0
	for item: Control in [_handshake_glow, _token, _held_map, _flash]:
		_hide_effect(item)


func _build_ui(layer: Control) -> void:
	layer.size = DESIGN_SIZE
	_dialogue = DialogueController.new()
	_dialogue.name = "DialogueController"
	_dialogue.auto_finish = true
	_dialogue.line_changed.connect(_on_line_changed)
	_dialogue.dialogue_finished.connect(_on_dialogue_finished)
	_dialogue.auto_play_changed.connect(_update_play_icon)
	layer.add_child(_dialogue)

	_play_button = _button(layer, "PlayPauseButton", Rect2(1034, 60, 54, 54), Color("#7B00B0"), Color("#A21EE0"), Color("#44046B"), 1.12)
	_play_icon = _texture(_play_button, "Icon", ICON_PLAY, Rect2(13, 13, 28, 28))
	_update_play_icon(false)
	_play_button.pressed.connect(_dialogue.toggle_auto_play)

	_next_button = _button(layer, "NextButton", Rect2(1042, 594, 206, 48), Color("#98F5FF"), Color("#C9FBFF"), Color("#225566"), 1.08)
	_next_button.text = "Próximo"
	_next_button.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_button.add_theme_font_size_override("font_size", 22)
	for key: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		_next_button.add_theme_color_override(key, Color("#141020"))
	_next_button.pressed.connect(_dialogue.advance)


func _button(parent: Control, node_name: String, rect: Rect2, fill: Color, hover_fill: Color, border: Color, hover_scale: float) -> Button:
	var button: Button = Button.new()
	button.name = node_name
	button.position = rect.position
	button.size = rect.size
	button.disabled = true
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(int(rect.size.y * 0.5))
	style.shadow_color = Color(fill, 0.50)
	style.shadow_size = 5
	var hover: StyleBoxFlat = style.duplicate() as StyleBoxFlat
	hover.bg_color = hover_fill
	hover.shadow_size = 9
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("disabled", style)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	parent.add_child(button)
	UITheme.apply_button_juiciness(button, hover_scale, 0.95, Color.WHITE)
	return button


func _update_play_icon(enabled: bool) -> void:
	_play_icon.texture = ICON_PAUSE if enabled else ICON_PLAY
	_play_button.tooltip_text = "Pausar reprodução automática" if enabled else "Reproduzir diálogo automaticamente"


func _on_line_changed(index: int, _line: Dictionary) -> void:
	match index:
		0:
			_play_map_handover()
		1:
			if _handover_tween.is_running():
				_handover_tween.kill()
				_settle_map()
			var highlight: Tween = create_tween().set_trans(Tween.TRANS_SINE)
			highlight.tween_property(_held_map, "self_modulate", Color(1.10, 1.05, 0.85), 0.12)
			highlight.tween_property(_held_map, "self_modulate", Color.WHITE, 0.18)
		2:
			_play_miriam_reaction()


func _play_map_handover() -> void:
	_handover_tween = create_tween()
	_handover_tween.tween_interval(0.45)
	_handover_tween.tween_callback(_show_token)
	_handover_tween.tween_property(_handshake_glow, "modulate:a", 0.45, 0.20)
	_handover_tween.parallel().tween_property(_token, "modulate:a", 1.0, 0.20)
	_handover_tween.parallel().tween_property(_token, "scale", Vector2.ONE, 0.20)
	_handover_tween.tween_method(_move_token, 0.0, 1.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_handover_tween.tween_callback(_reveal_map)
	_handover_tween.tween_property(_token, "modulate:a", 0.0, 0.12)
	_handover_tween.parallel().tween_property(_token, "scale", Vector2.ONE * 1.15, 0.12)
	_handover_tween.parallel().tween_property(_handshake_glow, "modulate:a", 0.0, 0.30)
	_handover_tween.parallel().tween_property(_flash, "modulate:a", 0.90, 0.08)
	_handover_tween.parallel().tween_property(_flash, "modulate:a", 0.0, 0.24).set_delay(0.08)
	_handover_tween.parallel().tween_property(_held_map, "scale", Vector2.ONE * 1.06, 0.17).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_handover_tween.parallel().tween_property(_held_map, "scale", Vector2.ONE, 0.13).set_delay(0.17)
	_handover_tween.tween_callback(_settle_map)


func _show_token() -> void:
	_handshake_glow.show()
	_token.scale = Vector2.ONE * 0.4
	_token.rotation_degrees = -20.0
	_token.show()
	_trail.emitting = true


func _move_token(progress: float) -> void:
	_token.position = MAP_START.lerp(MAP_END, progress) - Vector2(0, 400 * progress * (1.0 - progress))
	_token.rotation_degrees = lerpf(-20.0, 4.0, progress)


func _reveal_map() -> void:
	_trail.emitting = false
	_flash.show()
	_sparkles.restart()
	_held_map.scale = Vector2.ONE * 0.72
	_held_map.modulate.a = 1.0
	_held_map.show()


func _settle_map() -> void:
	_trail.emitting = false
	_hide_effect(_token)
	_hide_effect(_handshake_glow)
	_hide_effect(_flash)
	_held_map.scale = Vector2.ONE
	_held_map.modulate.a = 1.0
	_held_map.show()


func _play_miriam_reaction() -> void:
	_streaks.scale = Vector2.ONE * 0.50
	_streaks.modulate.a = 1.0
	_streaks.show()
	var reaction: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	reaction.tween_property(_fairy_reaction, "position:y", -8.0, 0.11)
	reaction.parallel().tween_property(_streaks, "scale", Vector2.ONE * 1.18, 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	reaction.parallel().tween_property(_fairy_reaction, "position:y", 0.0, 0.15).set_delay(0.11)
	reaction.parallel().tween_property(_streaks, "scale", Vector2.ONE, 0.11).set_delay(0.13)
	reaction.tween_interval(0.45)
	reaction.tween_property(_streaks, "modulate:a", 0.0, 0.20)
	reaction.tween_callback(_streaks.hide)


func _on_dialogue_finished() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_play_button.disabled = true
	_next_button.disabled = true
	var fade_out: Tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(_fade, "color:a", 1.0, 0.45)
	await fade_out.finished
	get_tree().change_scene_to_file(NEXT_SCENE)


func _layer(parent: Control, node_name: String) -> Control:
	var item: Control = Control.new()
	item.name = node_name
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(item)
	return item


func _add_overlay(node_name: String, color: Color) -> ColorRect:
	var overlay: ColorRect = ColorRect.new()
	overlay.name = node_name
	overlay.color = color
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return overlay


func _texture(parent: Control, node_name: String, art: Texture2D, rect: Rect2) -> TextureRect:
	var item: TextureRect = TextureRect.new()
	item.name = node_name
	item.texture = art
	item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.position = rect.position
	item.size = rect.size
	item.pivot_offset = rect.size * 0.5
	parent.add_child(item)
	return item


func _sprite(parent: Control, node_name: String, art: Texture2D, origin: Vector2) -> TextureRect:
	var sprite: TextureRect = _texture(parent, node_name, art, Rect2(ART_OFFSET + origin * ART_SCALE, art.get_size() * ART_SCALE))
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sprite


func _glow(parent: Control, node_name: String, center: Vector2, extent: Vector2, tint: Color) -> TextureRect:
	var item: TextureRect = _texture(parent, node_name, _puff, Rect2(center - extent * 0.5, extent))
	item.material = _additive
	item.modulate = tint
	return item


func _make_puff() -> GradientTexture2D:
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.31), Color(1, 1, 1, 0)])
	var light: GradientTexture2D = GradientTexture2D.new()
	light.gradient = gradient
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(1.0, 0.5)
	return light


func _make_flash() -> ImageTexture:
	const EDGE: int = 96
	var pixels: Image = Image.create(EDGE, EDGE, false, Image.FORMAT_RGBA8)
	for y: int in range(EDGE):
		for x: int in range(EDGE):
			var point: Vector2 = (Vector2(x, y) + Vector2(0.5, 0.5)) / (EDGE * 0.5) - Vector2.ONE
			var diamond: float = maxf(0.0, 1.0 - absf(point.x) - absf(point.y))
			var halo: float = maxf(0.0, 1.0 - point.length())
			var alpha: float = maxf(diamond * diamond, 0.24 * halo * halo)
			pixels.set_pixel(x, y, Color(1, 1, 1, alpha))
	return ImageTexture.create_from_image(pixels)


func _particles(parent: Control, node_name: String, origin: Vector2, amount: int, lifetime: float, tint: Color) -> CPUParticles2D:
	var particles: CPUParticles2D = CPUParticles2D.new()
	particles.name = node_name
	particles.position = origin
	particles.texture = _puff
	particles.material = _additive
	particles.emitting = false
	particles.amount = amount
	particles.lifetime = lifetime
	particles.spread = 180.0
	particles.scale_amount_min = 0.05
	particles.scale_amount_max = 0.16
	var fade: Gradient = Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.19, 0.56, 1.0])
	fade.colors = PackedColorArray([Color(tint, 0.0), tint, tint, Color(tint, 0.0)])
	particles.color_ramp = fade
	parent.add_child(particles)
	return particles


func _hide_effect(item: Control) -> void:
	item.hide()
	item.modulate.a = 0.0
