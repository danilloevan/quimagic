class_name MainMenu
extends Control

## Tela Inicial (Home) — Rework alinhado ao protótipo interativo do Genially (Decisão 001)
## e refatorado sobre a arquitetura reutilizável de modais e temas (Decisão 003).

const CLASSROOM_INTRO_SCENE: String = "res://scenes/intro/classroom_intro.tscn"
const WORLD_SCENE: String = "res://scenes/world/world.tscn"

const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")
const TITLE_BG: Texture2D = preload("res://assets/sprites/intro/title_screen_bg.png")
const ICON_SETTINGS: Texture2D = preload("res://assets/sprites/intro/icon_settings.svg")
const ICON_QUESTION: Texture2D = preload("res://assets/sprites/intro/icon_question_mark.svg")

# Paleta extraída diretamente do protótipo Genially (Decisão 001)
const COLOR_BTN_NORMAL_BG := Color("#ede8ff")
const COLOR_BTN_NORMAL_BORDER := Color("#b89eff")
const COLOR_BTN_PRIMARY_HOVER_BG := Color("#ffffff")
const COLOR_BTN_PRIMARY_HOVER_BORDER := Color("#e2d6ff")
const COLOR_BTN_SECONDARY_HOVER_BG := Color("#6c6580")
const COLOR_BTN_SECONDARY_HOVER_BORDER := Color("#544d66")
const COLOR_BTN_TEXT := Color("#221344")

const COLOR_ICON_NORMAL_BG := Color("#7b00b0")
const COLOR_ICON_HOVER_BG := Color("#a21ee0")

var _ui_layer: Control
var _modal: BaseModal
var _is_transitioning: bool = false

var _menu_btn_styles: Dictionary = {}
var _circle_btn_styles: Dictionary = {}


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# Arte de fundo limpa em pixel art (1280x720, sem botões estáticos desenhados)
	var bg := TextureRect.new()
	bg.name = "Background"
	bg.texture = TITLE_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	# Container de referência centralizado em 1280x720 para manter alinhamento proporcional
	var safe_frame := Control.new()
	safe_frame.name = "SafeFrame"
	safe_frame.custom_minimum_size = Vector2(1280, 720)
	safe_frame.size = Vector2(1280, 720)
	safe_frame.set_anchors_preset(Control.PRESET_CENTER)
	safe_frame.position = Vector2(-640, -360)
	add_child(safe_frame)
	_ui_layer = safe_frame

	# Coluna esquerda com os 4 botões do rework (sem duplicidade de Opções)
	var buttons_data: Array[Dictionary] = [
		{
			"name": "PlayButton",
			"text": "Jogar",
			"rect": Rect2(84, 228, 260, 58),
			"is_primary": true,
			"action": _on_play_pressed,
		},
		{
			"name": "ContinueButton",
			"text": "Continuar",
			"rect": Rect2(84, 326, 260, 58),
			"is_primary": false,
			"action": _on_continue_pressed,
		},
		{
			"name": "CreditsButton",
			"text": "Créditos",
			"rect": Rect2(84, 424, 260, 58),
			"is_primary": false,
			"action": _on_credits_pressed,
		},
		{
			"name": "QuitButton",
			"text": "Sair",
			"rect": Rect2(84, 522, 260, 58),
			"is_primary": false,
			"action": _on_quit_pressed,
		},
	]

	for b_info: Dictionary in buttons_data:
		var b_name: String = String(b_info["name"])
		var b_text: String = String(b_info["text"])
		var b_rect: Rect2 = b_info["rect"] as Rect2
		var b_primary: bool = bool(b_info["is_primary"])
		var b_action: Callable = b_info["action"] as Callable
		var btn: Button = _create_menu_button(b_name, b_text, b_rect, b_primary)
		btn.pressed.connect(b_action)
		_ui_layer.add_child(btn)

	# Botões circulares roxos com borda branca no canto superior direito
	var settings_btn: Button = _create_circle_icon_button(
		"SettingsButton",
		ICON_SETTINGS,
		Rect2(1042, 54, 52, 52),
		Vector2(28, 28),
		"Configurações e Controles"
	)
	settings_btn.pressed.connect(_on_options_pressed)
	_ui_layer.add_child(settings_btn)

	var help_btn: Button = _create_circle_icon_button(
		"HelpButton",
		ICON_QUESTION,
		Rect2(1132, 54, 52, 52),
		Vector2(28, 28),
		"Como Jogar"
	)
	help_btn.pressed.connect(_on_help_pressed)
	_ui_layer.add_child(help_btn)

	_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	_modal.preset = UITheme.WindowPreset.ALCHEMICAL_PURPLE
	add_child(_modal)


func _create_menu_button(node_name: String, label_text: String, rect: Rect2, is_primary: bool) -> Button:
	var btn := Button.new()
	btn.name = node_name
	btn.text = label_text
	btn.position = rect.position
	btn.size = rect.size

	btn.add_theme_font_override("font", UITheme.PIXEL_FONT)
	btn.add_theme_font_size_override("font_size", 32)
	btn.add_theme_color_override("font_color", COLOR_BTN_TEXT)
	btn.add_theme_color_override("font_hover_color", COLOR_BTN_TEXT)
	btn.add_theme_color_override("font_pressed_color", COLOR_BTN_TEXT)
	btn.add_theme_color_override("font_focus_color", COLOR_BTN_TEXT)

	var styles: Dictionary = _get_menu_button_styles(is_primary)
	var normal_style: StyleBoxFlat = styles["normal"] as StyleBoxFlat
	var hover_style: StyleBoxFlat = styles["hover"] as StyleBoxFlat

	btn.add_theme_stylebox_override("normal", normal_style)
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_stylebox_override("pressed", hover_style)
	btn.add_theme_stylebox_override("focus", normal_style)

	UITheme.apply_button_juiciness(btn, 1.08, 0.96, Color.WHITE)
	return btn


func _create_circle_icon_button(
	node_name: String,
	icon_tex: Texture2D,
	rect: Rect2,
	icon_size: Vector2,
	tooltip: String
) -> Button:
	var btn := Button.new()
	btn.name = node_name
	btn.position = rect.position
	btn.size = rect.size
	btn.tooltip_text = tooltip

	var radius: int = int(round(rect.size.x * 0.5))
	var styles: Dictionary = _get_circle_button_styles(radius)
	var normal_style: StyleBoxFlat = styles["normal"] as StyleBoxFlat
	var hover_style: StyleBoxFlat = styles["hover"] as StyleBoxFlat

	btn.add_theme_stylebox_override("normal", normal_style)
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_stylebox_override("pressed", hover_style)
	btn.add_theme_stylebox_override("focus", normal_style)

	var icon_rect := TextureRect.new()
	icon_rect.texture = icon_tex
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size = icon_size
	icon_rect.position = (rect.size - icon_size) * 0.5
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(icon_rect)

	UITheme.apply_button_juiciness(btn, 1.12, 0.94, Color.WHITE)
	return btn


func _get_menu_button_styles(is_primary: bool) -> Dictionary:
	var key: String = "primary" if is_primary else "secondary"
	if _menu_btn_styles.has(key):
		return _menu_btn_styles[key]

	var normal := StyleBoxFlat.new()
	normal.bg_color = COLOR_BTN_NORMAL_BG
	normal.border_color = COLOR_BTN_NORMAL_BORDER
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(12)
	normal.shadow_color = Color(0.08, 0.02, 0.18, 0.28)
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(0, 3)

	var hover := StyleBoxFlat.new()
	hover.bg_color = COLOR_BTN_PRIMARY_HOVER_BG if is_primary else COLOR_BTN_SECONDARY_HOVER_BG
	hover.border_color = COLOR_BTN_PRIMARY_HOVER_BORDER if is_primary else COLOR_BTN_SECONDARY_HOVER_BORDER
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(12)
	hover.shadow_color = Color(1.0, 1.0, 1.0, 0.35) if is_primary else Color(0.05, 0.02, 0.12, 0.42)
	hover.shadow_size = 4
	hover.shadow_offset = Vector2(0, 3)

	var entry: Dictionary = {"normal": normal, "hover": hover}
	_menu_btn_styles[key] = entry
	return entry


func _get_circle_button_styles(radius: int) -> Dictionary:
	if _circle_btn_styles.has(radius):
		return _circle_btn_styles[radius]

	var normal := StyleBoxFlat.new()
	normal.bg_color = COLOR_ICON_NORMAL_BG
	normal.border_color = Color.WHITE
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(radius)
	normal.anti_aliasing = true
	normal.anti_aliasing_size = 1.0
	normal.shadow_color = Color(0.06, 0.0, 0.14, 0.35)
	normal.shadow_size = 4
	normal.shadow_offset = Vector2(0, 2)

	var hover := StyleBoxFlat.new()
	hover.bg_color = COLOR_ICON_HOVER_BG
	hover.border_color = Color.WHITE
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(radius)
	hover.anti_aliasing = true
	hover.anti_aliasing_size = 1.0
	hover.shadow_color = Color(0.85, 0.45, 1.0, 0.45)
	hover.shadow_size = 4
	hover.shadow_offset = Vector2(0, 2)

	var entry: Dictionary = {"normal": normal, "hover": hover}
	_circle_btn_styles[radius] = entry
	return entry


func _show_modal(title: String, bbcode_text: String) -> void:
	_modal.show_info({
		"preset": UITheme.WindowPreset.ALCHEMICAL_PURPLE,
		"min_size": Vector2(580, 350),
		"title": title,
		"title_font_size": 32,
		"body_font_size": 18,
		"bbcode": bbcode_text,
		"actions": [
			{
				"text": "Fechar",
				"primary": true,
				"min_size": Vector2(180, 48),
				"font_size": 24,
			},
		],
	})


func _on_play_pressed() -> void:
	_transition_to_scene(CLASSROOM_INTRO_SCENE)


func _on_continue_pressed() -> void:
	_transition_to_scene(WORLD_SCENE)


func _on_options_pressed() -> void:
	_show_modal(
		"Configurações e Controles",
		"[b]Controles do Jogo:[/b]\n" +
		"• [b]W, A, S, D[/b] ou [b]Setas[/b]: Movimentar Hidra pelo mapa\n" +
		"• [b]Tecla B[/b]: Abrir / Fechar a Bancada Alquímica\n" +
		"• [b]Tecla E[/b]: Interagir com elementos e barreiras\n" +
		"• [b]Mouse (Clique / Arrastar)[/b]: Avançar diálogos e combinar reagentes no caldeirão\n\n" +
		"[i]Dica: Clique em [b]Jogar[/b] para acompanhar a história inicial na sala de aula ou em [b]Continuar[/b] para ir direto ao mapa![/i]"
	)


func _on_credits_pressed() -> void:
	_show_modal(
		"Créditos",
		"[center][b]QUIMAGIC — Master of Alchemical Wonders[/b]\n\n" +
		"RPG educativo de alquimia e Química onde você ajuda o mago Mendeleev a reconstruir o conhecimento dos elementos!\n\n" +
		"[b]Game Design:[/b] Hiago e Mariane\n" +
		"[b]Programação:[/b] Danillo e Caio\n" +
		"[b]Ilustração e Arte:[/b] Mayrom\n" +
		"[b]Gestão de Projeto:[/b] Bruna e Ravel[/center]"
	)


func _on_help_pressed() -> void:
	_show_modal(
		"Como Jogar",
		"1. [b]Sala de Aula:[/b] Acompanhe a conversa entre a Professora Miriam e a Hidra sobre a molécula da Água ([b]H₂O[/b]) e as regras de segurança usando [b]Próximo[/b] ou o modo [b]Play (▶)[/b].\n\n" +
		"2. [b]Laboratório Escolar:[/b] Arraste cada vidraria até o seu nome correspondente na bancada e depois clique nos EPIs, equipamentos e reagentes com a Hidra para descobrir suas funções e cuidados de segurança.\n\n" +
		"3. [b]Acidente e Transporte Mágico:[/b] Veja as consequências do experimento imprudente com dicromato de amônio (cromo VI) na sala de aula e o fenômeno que transporta Hidra e Miriam para o mundo alquímico.\n\n" +
		"4. [b]Oficina do Mago Mendeleev:[/b] Hidra desperta como aprendiz diante do Mago Mendeleev, descobre a [b]Tabela Periódica[/b] e recebe a missão de liberar o [b]Hidrogênio[/b] ao lado da Professora Miriam.\n\n" +
		"5. [b]Reencontro com a Fada Miriam:[/b] Converse com a Professora Miriam transformada em fada e arraste o [b]Zinco[/b] até o caldeirão aquecido para observar a liberação de gás [b]Hidrogênio (H₂)[/b].\n\n" +
		"6. [b]Exploração e Alquimia:[/b] Colete Hidrogênio ([b]H[/b]) e Oxigênio ([b]O[/b]) pelo mapa e pressione [b][B][/b] para sintetizar Água ([b]H₂O[/b]) no caldeirão!"
	)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _transition_to_scene(scene_path: String) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	var fade := ColorRect.new()
	fade.color = Color(0, 0, 0, 0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fade)
	var tween := create_tween()
	tween.tween_property(fade, "color:a", 1.0, 0.35)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(scene_path))
