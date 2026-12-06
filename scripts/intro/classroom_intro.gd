class_name ClassroomIntro
extends Control

## Segunda Tela: Diálogo na Sala de Aula — Rework alinhado ao protótipo Genially (Decisão 002).
## Encena as 8 falas entre a Professora Miriam e a Hidro diretamente na sala de aula
## por meio de balões dinâmicos com pontinha direcional, efeito typewriter,
## avanço manual (Próximo / Teclado / Clique no balão) e modo automático (Play / Pause).

const NEXT_SCENE := "res://scenes/world/world.tscn"

const PIXEL_FONT := preload("res://assets/fonts/PixelifySans-Bold.ttf")
const CLASSROOM_BG := preload("res://assets/sprites/intro/classroom_dialogue_bg.png")
const ICON_PLAY := preload("res://assets/sprites/intro/icon_play.svg")
const ICON_PAUSE := preload("res://assets/sprites/intro/icon_pause.svg")

enum Speaker {
	MIRIAM,
	HIDRO,
}

# Paleta visual dos balões e controles (Decisões 001 e 002)
const COLOR_BUBBLE_BG := Color("#ffffff")
const COLOR_BUBBLE_BORDER := Color("#141020")
const COLOR_BUBBLE_TEXT := Color("#141020")
const COLOR_BUBBLE_SHADOW := Color(0.08, 0.04, 0.14, 0.28)

const COLOR_MIRIAM_BADGE_BG := Color("#ffe6f2")
const COLOR_MIRIAM_BADGE_BORDER := Color("#c82576")
const COLOR_MIRIAM_BADGE_TEXT := Color("#a81860")

const COLOR_HIDRO_BADGE_BG := Color("#e4f2ff")
const COLOR_HIDRO_BADGE_BORDER := Color("#1d63dc")
const COLOR_HIDRO_BADGE_TEXT := Color("#154bb0")

const COLOR_PLAY_NORMAL_BG := Color("#7b00b0")
const COLOR_PLAY_HOVER_BG := Color("#a21ee0")

const COLOR_NEXT_NORMAL_BG := Color("#98f5ff")
const COLOR_NEXT_HOVER_BG := Color("#c9fbff")
const COLOR_NEXT_BORDER := Color("#141020")
const COLOR_NEXT_TEXT := Color("#141020")

const CHAR_REVEAL_INTERVAL := 0.024
const HOVER_DURATION := 0.14
const PRESS_DURATION := 0.07
const BUBBLE_POP_DURATION := 0.14

const AUTO_READ_MIN_SECONDS := 2.2
const AUTO_READ_MAX_SECONDS := 4.8
const AUTO_READ_BASE_SECONDS := 1.35
const AUTO_READ_PER_CHAR_SECONDS := 0.022

# Geometria de referência (1280x720)
const MIRIAM_BUBBLE_RECT := Rect2(36, 36, 706, 174)
const HIDRO_BUBBLE_RECT := Rect2(322, 110, 472, 128)
const HIDRO_HEAD_X := 576.0

## Roteiro completo e padronizado das 8 falas da Sala de Aula (Decisão 002).
const DIALOGUE_LINES: Array[Dictionary] = [
	{
		"speaker": Speaker.MIRIAM,
		"name": "Professora Miriam",
		"text": "Oi, pessoal! Meu nome é Miriam e sou professora de Química aqui da escola. Hoje vamos começar nossa aula falando sobre uma molécula muito importante para a vida: a molécula da água!",
	},
	{
		"speaker": Speaker.MIRIAM,
		"name": "Professora Miriam",
		"text": "Turma, hoje teremos uma aula prática! Vamos ao laboratório conhecer os equipamentos de segurança. Preparados? Então, vamos lá!",
	},
	{
		"speaker": Speaker.MIRIAM,
		"name": "Professora Miriam",
		"text": "Hidro, por que você veio de short para a aula prática?",
	},
	{
		"speaker": Speaker.HIDRO,
		"name": "Hidro",
		"text": "Professora, minha calça estava suja!",
	},
	{
		"speaker": Speaker.MIRIAM,
		"name": "Professora Miriam",
		"text": "Tudo bem, mas você sabe que não é permitido usar shorts no laboratório, não é? Suas pernas ficam expostas a possíveis respingos de substâncias químicas e outros acidentes.",
	},
	{
		"speaker": Speaker.HIDRO,
		"name": "Hidro",
		"text": "Ah, professora! E agora?",
	},
	{
		"speaker": Speaker.MIRIAM,
		"name": "Professora Miriam",
		"text": "Hoje você ficará como observadora. Não poderá participar dos experimentos práticos. Na próxima aula, venha com a roupa adequada, combinado?",
	},
	{
		"speaker": Speaker.HIDRO,
		"name": "Hidro",
		"text": "Ahhh, professora! Assim é muito chato! Eu queria fazer os experimentos!",
	},
]

var _ui_layer: Control
var _bubble_root: Control
var _bubble_panel: Panel
var _tail_border_poly: Polygon2D
var _tail_fill_poly: Polygon2D
var _speaker_badge: PanelContainer
var _speaker_badge_style: StyleBoxFlat
var _speaker_label: Label
var _dialogue_label: RichTextLabel
var _continue_chevron: Polygon2D

var _play_btn: Button
var _play_icon_rect: TextureRect
var _next_btn: Button
var _fade_rect: ColorRect

var _dialogue_index: int = 0
var _is_typing: bool = false
var _char_timer: float = 0.0
var _full_current_text: String = ""

var _auto_play: bool = false
var _auto_wait_timer: float = 0.0
var _auto_wait_target: float = AUTO_READ_MIN_SECONDS

var _is_transitioning: bool = false
var _bubble_tween: Tween
var _chevron_tween: Tween
var _button_tweens: Dictionary = {}


func _ready() -> void:
	_build_ui()
	_show_dialogue_line(0, true)


func _process(delta: float) -> void:
	if _is_transitioning:
		return

	if _is_typing:
		_char_timer += delta
		var chars_to_add := int(_char_timer / CHAR_REVEAL_INTERVAL)
		if chars_to_add > 0:
			_char_timer = fmod(_char_timer, CHAR_REVEAL_INTERVAL)
			_dialogue_label.visible_characters += chars_to_add
			if _dialogue_label.visible_characters >= _full_current_text.length():
				_finish_typing()
		return

	if _auto_play:
		_auto_wait_timer += delta
		if _auto_wait_timer >= _auto_wait_target:
			_auto_wait_timer = 0.0
			if _dialogue_index + 1 < DIALOGUE_LINES.size():
				_dialogue_index += 1
				_show_dialogue_line(_dialogue_index, true)
			else:
				_set_auto_play(false)


func _unhandled_input(event: InputEvent) -> void:
	if _is_transitioning:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_RIGHT]:
			_on_next_pressed()
			get_viewport().set_input_as_handled()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# 1. Cenário limpo em pixel art (1280x720, sem balão ou botões estáticos)
	var bg := TextureRect.new()
	bg.name = "Background"
	bg.texture = CLASSROOM_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	# 2. Container proporcional 1280x720 centralizado (padrão Decisão 001)
	var safe_frame := Control.new()
	safe_frame.name = "SafeFrame"
	safe_frame.custom_minimum_size = Vector2(1280, 720)
	safe_frame.size = Vector2(1280, 720)
	safe_frame.set_anchors_preset(Control.PRESET_CENTER)
	safe_frame.position = Vector2(-640, -360)
	safe_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe_frame)
	_ui_layer = safe_frame

	# 3. Balão de conversa dinâmico (reposicionado conforme quem fala)
	_build_speech_bubble()

	# 4. Botão circular roxo Play / Pause na área superior direita da lousa
	_build_play_pause_button()

	# 5. Botão pílula azul-ciano "Próximo" no canto inferior direito
	_build_next_button()

	# 6. Camada superior de fade para entrada e saída suaves
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeOverlay"
	_fade_rect.color = Color(0, 0, 0, 1)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)

	var fade_in := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.28)


func _build_speech_bubble() -> void:
	_bubble_root = Control.new()
	_bubble_root.name = "SpeechBubble"
	_bubble_root.position = MIRIAM_BUBBLE_RECT.position
	_bubble_root.size = MIRIAM_BUBBLE_RECT.size
	_bubble_root.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ui_layer.add_child(_bubble_root)

	# Camada 1: Contorno preto externo da pontinha direcional (atrás do painel)
	_tail_border_poly = Polygon2D.new()
	_tail_border_poly.name = "TailBorder"
	_tail_border_poly.color = COLOR_BUBBLE_BORDER
	_bubble_root.add_child(_tail_border_poly)

	# Camada 2: Corpo principal arredondado branco com borda preta 4px e sombra suave
	_bubble_panel = Panel.new()
	_bubble_panel.name = "BubblePanel"
	_bubble_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bubble_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = COLOR_BUBBLE_BG
	panel_style.border_color = COLOR_BUBBLE_BORDER
	panel_style.set_border_width_all(4)
	panel_style.set_corner_radius_all(14)
	panel_style.shadow_color = COLOR_BUBBLE_SHADOW
	panel_style.shadow_size = 6
	panel_style.shadow_offset = Vector2(0, 4)
	_bubble_panel.add_theme_stylebox_override("panel", panel_style)
	_bubble_panel.gui_input.connect(_on_bubble_gui_input)
	_bubble_root.add_child(_bubble_panel)

	# Camada 3: Preenchimento branco da pontinha sobrepondo a borda interna sem costura
	_tail_fill_poly = Polygon2D.new()
	_tail_fill_poly.name = "TailFill"
	_tail_fill_poly.color = COLOR_BUBBLE_BG
	_bubble_root.add_child(_tail_fill_poly)

	# Etiqueta discreta no topo identificando quem fala
	_speaker_badge = PanelContainer.new()
	_speaker_badge.name = "SpeakerBadge"
	_speaker_badge.position = Vector2(20, 12)
	_speaker_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaker_badge_style = StyleBoxFlat.new()
	_speaker_badge_style.bg_color = COLOR_MIRIAM_BADGE_BG
	_speaker_badge_style.border_color = COLOR_MIRIAM_BADGE_BORDER
	_speaker_badge_style.set_border_width_all(2)
	_speaker_badge_style.set_corner_radius_all(8)
	_speaker_badge_style.content_margin_left = 10
	_speaker_badge_style.content_margin_right = 10
	_speaker_badge_style.content_margin_top = 2
	_speaker_badge_style.content_margin_bottom = 2
	_speaker_badge.add_theme_stylebox_override("panel", _speaker_badge_style)
	_bubble_root.add_child(_speaker_badge)

	_speaker_label = Label.new()
	_speaker_label.name = "SpeakerLabel"
	_speaker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_speaker_label.add_theme_font_override("font", PIXEL_FONT)
	_speaker_label.add_theme_font_size_override("font_size", 18)
	_speaker_label.add_theme_color_override("font_color", COLOR_MIRIAM_BADGE_TEXT)
	_speaker_badge.add_child(_speaker_label)

	# Texto principal da fala com efeito typewriter
	_dialogue_label = RichTextLabel.new()
	_dialogue_label.name = "DialogueText"
	_dialogue_label.bbcode_enabled = false
	_dialogue_label.scroll_active = false
	_dialogue_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_label.add_theme_font_override("normal_font", PIXEL_FONT)
	_dialogue_label.add_theme_font_size_override("normal_font_size", 21)
	_dialogue_label.add_theme_color_override("default_color", COLOR_BUBBLE_TEXT)
	_dialogue_label.add_theme_constant_override("line_separation", 2)
	_bubble_root.add_child(_dialogue_label)

	# Indicador discreto no canto inferior direito do balão quando a fala termina
	_continue_chevron = Polygon2D.new()
	_continue_chevron.name = "ContinueChevron"
	_continue_chevron.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(14, 0),
		Vector2(7, 9),
	])
	_continue_chevron.color = COLOR_MIRIAM_BADGE_BORDER
	_continue_chevron.visible = false
	_bubble_root.add_child(_continue_chevron)
	_start_chevron_bob()


func _build_play_pause_button() -> void:
	var rect := Rect2(1034, 60, 54, 54)
	_play_btn = Button.new()
	_play_btn.name = "PlayPauseButton"
	_play_btn.position = rect.position
	_play_btn.size = rect.size
	_play_btn.pivot_offset = rect.size * 0.5
	_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"
	_play_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_play_btn.focus_mode = Control.FOCUS_NONE

	var radius := int(round(rect.size.x * 0.5))
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_PLAY_NORMAL_BG
	style.border_color = Color.WHITE
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.0
	style.shadow_color = Color(0.06, 0.0, 0.14, 0.38)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)

	_play_btn.add_theme_stylebox_override("normal", style)
	_play_btn.add_theme_stylebox_override("hover", style)
	_play_btn.add_theme_stylebox_override("pressed", style)
	_play_btn.add_theme_stylebox_override("focus", style)

	var icon_size := Vector2(28, 28)
	_play_icon_rect = TextureRect.new()
	_play_icon_rect.name = "Icon"
	_play_icon_rect.texture = ICON_PLAY
	_play_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_play_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_play_icon_rect.size = icon_size
	_play_icon_rect.position = (rect.size - icon_size) * 0.5
	_play_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_btn.add_child(_play_icon_rect)

	_play_btn.mouse_entered.connect(func() -> void:
		_animate_button(
			_play_btn,
			style,
			Vector2(1.12, 1.12),
			COLOR_PLAY_HOVER_BG,
			Color(0.85, 0.45, 1.0, 0.48),
			HOVER_DURATION
		)
	)
	_play_btn.mouse_exited.connect(func() -> void:
		_animate_button(
			_play_btn,
			style,
			Vector2.ONE,
			COLOR_PLAY_NORMAL_BG,
			Color(0.06, 0.0, 0.14, 0.38),
			HOVER_DURATION
		)
	)
	_play_btn.button_down.connect(func() -> void:
		_animate_button_scale(_play_btn, Vector2(0.95, 0.95), PRESS_DURATION)
	)
	_play_btn.button_up.connect(func() -> void:
		var target_scale := Vector2(1.12, 1.12) if _play_btn.is_hovered() else Vector2.ONE
		_animate_button_scale(_play_btn, target_scale, PRESS_DURATION)
	)
	_play_btn.pressed.connect(_on_play_pause_pressed)
	_ui_layer.add_child(_play_btn)


func _build_next_button() -> void:
	var rect := Rect2(1042, 594, 206, 48)
	_next_btn = Button.new()
	_next_btn.name = "NextButton"
	_next_btn.text = "Próximo"
	_next_btn.position = rect.position
	_next_btn.size = rect.size
	_next_btn.pivot_offset = rect.size * 0.5
	_next_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_next_btn.focus_mode = Control.FOCUS_NONE

	_next_btn.add_theme_font_override("font", PIXEL_FONT)
	_next_btn.add_theme_font_size_override("font_size", 27)
	_next_btn.add_theme_color_override("font_color", COLOR_NEXT_TEXT)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_NEXT_TEXT)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_NEXT_TEXT)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_NEXT_TEXT)

	var pill_radius := int(round(rect.size.y * 0.5))
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_NEXT_NORMAL_BG
	style.border_color = COLOR_NEXT_BORDER
	style.set_border_width_all(3)
	style.set_corner_radius_all(pill_radius)
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.0
	style.shadow_color = Color(0.08, 0.04, 0.16, 0.28)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0, 3)

	_next_btn.add_theme_stylebox_override("normal", style)
	_next_btn.add_theme_stylebox_override("hover", style)
	_next_btn.add_theme_stylebox_override("pressed", style)
	_next_btn.add_theme_stylebox_override("focus", style)

	_next_btn.mouse_entered.connect(func() -> void:
		_animate_button(
			_next_btn,
			style,
			Vector2(1.08, 1.08),
			COLOR_NEXT_HOVER_BG,
			Color(0.25, 0.85, 0.95, 0.42),
			HOVER_DURATION
		)
	)
	_next_btn.mouse_exited.connect(func() -> void:
		_animate_button(
			_next_btn,
			style,
			Vector2.ONE,
			COLOR_NEXT_NORMAL_BG,
			Color(0.08, 0.04, 0.16, 0.28),
			HOVER_DURATION
		)
	)
	_next_btn.button_down.connect(func() -> void:
		_animate_button_scale(_next_btn, Vector2(0.95, 0.95), PRESS_DURATION)
	)
	_next_btn.button_up.connect(func() -> void:
		var target_scale := Vector2(1.08, 1.08) if _next_btn.is_hovered() else Vector2.ONE
		_animate_button_scale(_next_btn, target_scale, PRESS_DURATION)
	)
	_next_btn.pressed.connect(_on_next_pressed)
	_ui_layer.add_child(_next_btn)


func _show_dialogue_line(index: int, animate_pop: bool) -> void:
	var line_data: Dictionary = DIALOGUE_LINES[index]
	var speaker: int = line_data["speaker"]
	var speaker_name: String = line_data["name"]
	_full_current_text = line_data["text"]

	_apply_bubble_layout_for_speaker(speaker, speaker_name)

	_dialogue_label.text = _full_current_text
	_dialogue_label.visible_characters = 0
	_char_timer = 0.0
	_auto_wait_timer = 0.0
	_auto_wait_target = clampf(
		AUTO_READ_BASE_SECONDS + float(_full_current_text.length()) * AUTO_READ_PER_CHAR_SECONDS,
		AUTO_READ_MIN_SECONDS,
		AUTO_READ_MAX_SECONDS
	)
	_is_typing = true
	_continue_chevron.visible = false

	if animate_pop:
		if _bubble_tween and _bubble_tween.is_valid():
			_bubble_tween.kill()
		_bubble_root.scale = Vector2(0.95, 0.95)
		_bubble_root.modulate.a = 0.0
		_bubble_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_bubble_tween.tween_property(_bubble_root, "scale", Vector2.ONE, BUBBLE_POP_DURATION)
		_bubble_tween.tween_property(_bubble_root, "modulate:a", 1.0, BUBBLE_POP_DURATION)


func _apply_bubble_layout_for_speaker(speaker: int, speaker_name: String) -> void:
	_speaker_label.text = speaker_name

	if speaker == Speaker.MIRIAM:
		var rect := MIRIAM_BUBBLE_RECT
		_bubble_root.position = rect.position
		_bubble_root.size = rect.size
		_bubble_root.pivot_offset = Vector2(rect.size.x * 0.85, rect.size.y * 0.55)

		_speaker_badge_style.bg_color = COLOR_MIRIAM_BADGE_BG
		_speaker_badge_style.border_color = COLOR_MIRIAM_BADGE_BORDER
		_speaker_label.add_theme_color_override("font_color", COLOR_MIRIAM_BADGE_TEXT)
		_continue_chevron.color = COLOR_MIRIAM_BADGE_BORDER

		# Pontinha voltada para a direita apontando para a Professora Miriam
		var w := rect.size.x
		var tail_y := 106.0
		_tail_border_poly.polygon = PackedVector2Array([
			Vector2(w - 6.0, tail_y - 16.0),
			Vector2(w + 24.0, tail_y + 2.0),
			Vector2(w - 6.0, tail_y + 20.0),
		])
		_tail_fill_poly.polygon = PackedVector2Array([
			Vector2(w - 5.0, tail_y - 11.0),
			Vector2(w + 17.0, tail_y + 2.0),
			Vector2(w - 5.0, tail_y + 15.0),
		])
	else:
		var rect := HIDRO_BUBBLE_RECT
		_bubble_root.position = rect.position
		_bubble_root.size = rect.size
		var tail_x := HIDRO_HEAD_X - rect.position.x
		_bubble_root.pivot_offset = Vector2(tail_x, rect.size.y)

		_speaker_badge_style.bg_color = COLOR_HIDRO_BADGE_BG
		_speaker_badge_style.border_color = COLOR_HIDRO_BADGE_BORDER
		_speaker_label.add_theme_color_override("font_color", COLOR_HIDRO_BADGE_TEXT)
		_continue_chevron.color = COLOR_HIDRO_BADGE_BORDER

		# Pontinha voltada para baixo apontando diretamente para a Hidro
		var h := rect.size.y
		_tail_border_poly.polygon = PackedVector2Array([
			Vector2(tail_x - 18.0, h - 6.0),
			Vector2(tail_x + 18.0, h - 6.0),
			Vector2(tail_x, h + 22.0),
		])
		_tail_fill_poly.polygon = PackedVector2Array([
			Vector2(tail_x - 13.0, h - 5.0),
			Vector2(tail_x + 13.0, h - 5.0),
			Vector2(tail_x, h + 15.0),
		])

	_dialogue_label.position = Vector2(22, 48)
	_dialogue_label.size = Vector2(_bubble_root.size.x - 44.0, _bubble_root.size.y - 60.0)
	_continue_chevron.position = Vector2(_bubble_root.size.x - 28.0, _bubble_root.size.y - 20.0)


func _finish_typing() -> void:
	_is_typing = false
	_dialogue_label.visible_characters = -1
	_auto_wait_timer = 0.0
	_continue_chevron.visible = true


func _on_bubble_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_next_pressed()
		accept_event()


func _on_next_pressed() -> void:
	if _is_transitioning:
		return

	if _is_typing:
		_finish_typing()
		return

	if _dialogue_index + 1 < DIALOGUE_LINES.size():
		_dialogue_index += 1
		_show_dialogue_line(_dialogue_index, true)
	else:
		_set_auto_play(false)
		_transition_to_next_scene()


func _on_play_pause_pressed() -> void:
	if _is_transitioning:
		return
	_set_auto_play(not _auto_play)


func _set_auto_play(enabled: bool) -> void:
	_auto_play = enabled
	_auto_wait_timer = 0.0
	if _auto_play:
		_play_icon_rect.texture = ICON_PAUSE
		_play_btn.tooltip_text = "Pausar reprodução automática"
		if not _is_typing and _dialogue_index >= DIALOGUE_LINES.size() - 1:
			# Se o jogador acionar Play já na 8ª fala concluída, aguarda breve leitura e encerra o modo auto
			_auto_wait_target = AUTO_READ_MIN_SECONDS
	else:
		_play_icon_rect.texture = ICON_PLAY
		_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"


func _start_chevron_bob() -> void:
	if _chevron_tween and _chevron_tween.is_valid():
		_chevron_tween.kill()
	_chevron_tween = create_tween().set_loops()
	_chevron_tween.tween_property(_continue_chevron, "offset:y", 3.0, 0.45).set_trans(Tween.TRANS_SINE)
	_chevron_tween.tween_property(_continue_chevron, "offset:y", 0.0, 0.45).set_trans(Tween.TRANS_SINE)


func _animate_button(
	btn: Control,
	style: StyleBoxFlat,
	target_scale: Vector2,
	target_bg: Color,
	target_shadow: Color,
	duration: float
) -> void:
	_kill_button_tween(btn)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target_scale, duration)
	tw.tween_property(style, "bg_color", target_bg, duration)
	tw.tween_property(style, "shadow_color", target_shadow, duration)
	_button_tweens[btn.get_instance_id()] = tw


func _animate_button_scale(btn: Control, target_scale: Vector2, duration: float) -> void:
	_kill_button_tween(btn)
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target_scale, duration)
	_button_tweens[btn.get_instance_id()] = tw


func _kill_button_tween(btn: Control) -> void:
	var id := btn.get_instance_id()
	if _button_tweens.has(id):
		var old_tw: Tween = _button_tweens[id]
		if old_tw and old_tw.is_valid():
			old_tw.kill()


func _transition_to_next_scene() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.35)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(NEXT_SCENE))
