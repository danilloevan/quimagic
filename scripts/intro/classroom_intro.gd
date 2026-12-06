class_name ClassroomIntro
extends Control

## Segunda Tela: Diálogo na Sala de Aula — Rework alinhado ao protótipo Genially (Decisão 002)
## e refatorado sobre SpeechBubble + DialogueController em modo SCREEN_RECT (Decisão 003).

const NEXT_SCENE: String = "res://scenes/intro/lab_glassware_intro.tscn"

const CLASSROOM_BG: Texture2D = preload("res://assets/sprites/intro/classroom_dialogue_bg.png")
const ICON_PLAY: Texture2D = preload("res://assets/sprites/intro/icon_play.svg")
const ICON_PAUSE: Texture2D = preload("res://assets/sprites/intro/icon_pause.svg")

const COLOR_PLAY_NORMAL_BG := Color("#7b00b0")
const COLOR_PLAY_HOVER_BG := Color("#a21ee0")

const COLOR_NEXT_NORMAL_BG := Color("#98f5ff")
const COLOR_NEXT_HOVER_BG := Color("#c9fbff")
const COLOR_NEXT_BORDER := Color("#141020")
const COLOR_NEXT_TEXT := Color("#141020")

# Geometria de referência (1280x720)
const MIRIAM_BUBBLE_RECT := Rect2(36, 36, 706, 174)
const MIRIAM_TAIL_TARGET := Vector2(766.0, 144.0)

const HIDRA_BUBBLE_RECT := Rect2(322, 110, 472, 128)
const HIDRA_TAIL_TARGET := Vector2(576.0, 260.0)

## Roteiro completo e padronizado das 8 falas da Sala de Aula (Decisões 002 e 003)
const DIALOGUE_LINES: Array[Dictionary] = [
	{
		"speaker": "miriam",
		"rect": MIRIAM_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Oi, pessoal! Meu nome é Miriam e sou professora de Química aqui da escola. Hoje vamos começar nossa aula falando sobre uma molécula muito importante para a vida: a molécula da água!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Turma, hoje teremos uma aula prática! Vamos ao laboratório conhecer os equipamentos de segurança. Preparados? Então, vamos lá!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Hidra, por que você veio de short para a aula prática?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Professora, minha calça estava suja!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Tudo bem, mas você sabe que não é permitido usar shorts no laboratório, não é? Suas pernas ficam expostas a possíveis respingos de substâncias químicas e outros acidentes.",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Ah, professora! E agora?",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Hoje você ficará como observadora. Não poderá participar dos experimentos práticos. Na próxima aula, venha com a roupa adequada, combinado?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Ahhh, professora! Assim é muito chato! Eu queria fazer os experimentos!",
	},
]

var _ui_layer: Control
var _dialogue_controller: DialogueController
var _play_btn: Button
var _play_icon_rect: TextureRect
var _next_btn: Button
var _fade_rect: ColorRect
var _is_transitioning: bool = false


func _ready() -> void:
	_build_ui()
	_dialogue_controller.start_dialogue(DIALOGUE_LINES)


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

	# 3. Controlador compartilhado de diálogo em modo SCREEN_RECT
	_dialogue_controller = DialogueController.new()
	_dialogue_controller.name = "DialogueController"
	_dialogue_controller.anchor_mode = DialogueController.AnchorMode.SCREEN_RECT
	_dialogue_controller.hide_bubble_on_finish = false
	_dialogue_controller.auto_play_changed.connect(_on_auto_play_changed)
	_dialogue_controller.dialogue_finished.connect(_transition_to_next_scene)
	_ui_layer.add_child(_dialogue_controller)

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


func _build_play_pause_button() -> void:
	var rect := Rect2(1034, 60, 54, 54)
	_play_btn = Button.new()
	_play_btn.name = "PlayPauseButton"
	_play_btn.position = rect.position
	_play_btn.size = rect.size
	_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"

	var radius: int = int(round(rect.size.x * 0.5))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = COLOR_PLAY_NORMAL_BG
	normal_style.border_color = Color.WHITE
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(radius)
	normal_style.anti_aliasing = true
	normal_style.anti_aliasing_size = 1.0
	normal_style.shadow_color = Color(0.06, 0.0, 0.14, 0.38)
	normal_style.shadow_size = 4
	normal_style.shadow_offset = Vector2(0, 2)

	var hover_style := StyleBoxFlat.new()
	hover_style.bg_color = COLOR_PLAY_HOVER_BG
	hover_style.border_color = Color.WHITE
	hover_style.set_border_width_all(3)
	hover_style.set_corner_radius_all(radius)
	hover_style.anti_aliasing = true
	hover_style.anti_aliasing_size = 1.0
	hover_style.shadow_color = Color(0.85, 0.45, 1.0, 0.48)
	hover_style.shadow_size = 4
	hover_style.shadow_offset = Vector2(0, 2)

	_play_btn.add_theme_stylebox_override("normal", normal_style)
	_play_btn.add_theme_stylebox_override("hover", hover_style)
	_play_btn.add_theme_stylebox_override("pressed", hover_style)
	_play_btn.add_theme_stylebox_override("focus", normal_style)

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

	UITheme.apply_button_juiciness(_play_btn, 1.12, 0.95, Color.WHITE)
	_play_btn.pressed.connect(_on_play_pause_pressed)
	_ui_layer.add_child(_play_btn)


func _build_next_button() -> void:
	var rect := Rect2(1042, 594, 206, 48)
	_next_btn = Button.new()
	_next_btn.name = "NextButton"
	_next_btn.text = "Próximo"
	_next_btn.position = rect.position
	_next_btn.size = rect.size

	_next_btn.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_btn.add_theme_font_size_override("font_size", 27)
	_next_btn.add_theme_color_override("font_color", COLOR_NEXT_TEXT)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_NEXT_TEXT)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_NEXT_TEXT)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_NEXT_TEXT)

	var pill_radius: int = int(round(rect.size.y * 0.5))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = COLOR_NEXT_NORMAL_BG
	normal_style.border_color = COLOR_NEXT_BORDER
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(pill_radius)
	normal_style.anti_aliasing = true
	normal_style.anti_aliasing_size = 1.0
	normal_style.shadow_color = Color(0.08, 0.04, 0.16, 0.28)
	normal_style.shadow_size = 5
	normal_style.shadow_offset = Vector2(0, 3)

	var hover_style := StyleBoxFlat.new()
	hover_style.bg_color = COLOR_NEXT_HOVER_BG
	hover_style.border_color = COLOR_NEXT_BORDER
	hover_style.set_border_width_all(3)
	hover_style.set_corner_radius_all(pill_radius)
	hover_style.anti_aliasing = true
	hover_style.anti_aliasing_size = 1.0
	hover_style.shadow_color = Color(0.25, 0.85, 0.95, 0.42)
	hover_style.shadow_size = 5
	hover_style.shadow_offset = Vector2(0, 3)

	_next_btn.add_theme_stylebox_override("normal", normal_style)
	_next_btn.add_theme_stylebox_override("hover", hover_style)
	_next_btn.add_theme_stylebox_override("pressed", hover_style)
	_next_btn.add_theme_stylebox_override("focus", normal_style)

	UITheme.apply_button_juiciness(_next_btn, 1.08, 0.95, Color.WHITE)
	_next_btn.pressed.connect(_on_next_pressed)
	_ui_layer.add_child(_next_btn)


func _on_next_pressed() -> void:
	if _is_transitioning:
		return
	_dialogue_controller.advance()


func _on_play_pause_pressed() -> void:
	if _is_transitioning:
		return
	_dialogue_controller.toggle_auto_play()


func _on_auto_play_changed(enabled: bool) -> void:
	if enabled:
		_play_icon_rect.texture = ICON_PAUSE
		_play_btn.tooltip_text = "Pausar reprodução automática"
	else:
		_play_icon_rect.texture = ICON_PLAY
		_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"


func _transition_to_next_scene() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.35)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(NEXT_SCENE))
