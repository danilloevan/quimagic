class_name MainMenu
extends Control

## Tela Inicial (Home) — Rework alinhado ao protótipo interativo do Genially (Decisão 001).
## Apresenta os 4 botões principais à esquerda (Jogar, Continuar, Créditos, Sair)
## e os 2 botões circulares superiores à direita (Configurações e Como Jogar),
## todos com microinterações suaves de escala (pivô central) e transição cromática.

const CLASSROOM_INTRO_SCENE := "res://scenes/intro/classroom_intro.tscn"
const WORLD_SCENE := "res://scenes/world/world.tscn"

const PIXEL_FONT := preload("res://assets/fonts/PixelifySans-Bold.ttf")
const TITLE_BG := preload("res://assets/sprites/intro/title_screen_bg.png")
const ICON_SETTINGS := preload("res://assets/sprites/intro/icon_settings.svg")
const ICON_QUESTION := preload("res://assets/sprites/intro/icon_question_mark.svg")

# Paleta extraída diretamente do protótipo Genially
const COLOR_BTN_NORMAL_BG := Color("#ede8ff")
const COLOR_BTN_NORMAL_BORDER := Color("#b89eff")
const COLOR_BTN_PRIMARY_HOVER_BG := Color("#ffffff")
const COLOR_BTN_PRIMARY_HOVER_BORDER := Color("#e2d6ff")
const COLOR_BTN_SECONDARY_HOVER_BG := Color("#6c6580")
const COLOR_BTN_SECONDARY_HOVER_BORDER := Color("#544d66")
const COLOR_BTN_TEXT := Color("#221344")

const COLOR_ICON_NORMAL_BG := Color("#7b00b0")
const COLOR_ICON_HOVER_BG := Color("#a21ee0")

const HOVER_DURATION := 0.14
const PRESS_DURATION := 0.07

var _ui_layer: Control
var _modal_overlay: ColorRect
var _modal_panel: PanelContainer
var _modal_title: Label
var _modal_body: RichTextLabel
var _active_tweens: Dictionary = {}
var _is_transitioning: bool = false


func _ready() -> void:
	_build_ui()


func _unhandled_input(event: InputEvent) -> void:
	if _modal_overlay and _modal_overlay.visible and event.is_action_pressed("ui_cancel"):
		_hide_modal()
		get_viewport().set_input_as_handled()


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
	var buttons_data := [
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
		var btn := _create_menu_button(
			b_info["name"],
			b_info["text"],
			b_info["rect"],
			b_info["is_primary"]
		)
		btn.pressed.connect(b_info["action"])
		_ui_layer.add_child(btn)

	# Botões circulares roxos com borda branca no canto superior direito
	var settings_btn := _create_circle_icon_button(
		"SettingsButton",
		ICON_SETTINGS,
		Rect2(1042, 54, 52, 52),
		Vector2(28, 28),
		"Configurações e Controles"
	)
	settings_btn.pressed.connect(_on_options_pressed)
	_ui_layer.add_child(settings_btn)

	var help_btn := _create_circle_icon_button(
		"HelpButton",
		ICON_QUESTION,
		Rect2(1132, 54, 52, 52),
		Vector2(28, 28),
		"Como Jogar"
	)
	help_btn.pressed.connect(_on_help_pressed)
	_ui_layer.add_child(help_btn)

	_build_modal()


func _create_menu_button(node_name: String, label_text: String, rect: Rect2, is_primary: bool) -> Button:
	var btn := Button.new()
	btn.name = node_name
	btn.text = label_text
	btn.position = rect.position
	btn.size = rect.size
	btn.pivot_offset = rect.size * 0.5
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE

	btn.add_theme_font_override("font", PIXEL_FONT)
	btn.add_theme_font_size_override("font_size", 32)
	btn.add_theme_color_override("font_color", COLOR_BTN_TEXT)
	btn.add_theme_color_override("font_hover_color", COLOR_BTN_TEXT)
	btn.add_theme_color_override("font_pressed_color", COLOR_BTN_TEXT)
	btn.add_theme_color_override("font_focus_color", COLOR_BTN_TEXT)

	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_BTN_NORMAL_BG
	style.border_color = COLOR_BTN_NORMAL_BORDER
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0.08, 0.02, 0.18, 0.28)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)

	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("focus", style)

	var hover_bg := COLOR_BTN_PRIMARY_HOVER_BG if is_primary else COLOR_BTN_SECONDARY_HOVER_BG
	var hover_border := COLOR_BTN_PRIMARY_HOVER_BORDER if is_primary else COLOR_BTN_SECONDARY_HOVER_BORDER
	var hover_shadow := Color(1.0, 1.0, 1.0, 0.35) if is_primary else Color(0.05, 0.02, 0.12, 0.42)

	btn.mouse_entered.connect(func() -> void:
		_animate_button_state(btn, style, Vector2(1.08, 1.08), hover_bg, hover_border, hover_shadow, HOVER_DURATION)
	)
	btn.mouse_exited.connect(func() -> void:
		_animate_button_state(
			btn,
			style,
			Vector2.ONE,
			COLOR_BTN_NORMAL_BG,
			COLOR_BTN_NORMAL_BORDER,
			Color(0.08, 0.02, 0.18, 0.28),
			HOVER_DURATION
		)
	)
	btn.button_down.connect(func() -> void:
		_animate_scale_only(btn, Vector2(0.96, 0.96), PRESS_DURATION)
	)
	btn.button_up.connect(func() -> void:
		var target_scale := Vector2(1.08, 1.08) if btn.is_hovered() else Vector2.ONE
		_animate_scale_only(btn, target_scale, PRESS_DURATION)
	)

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
	btn.pivot_offset = rect.size * 0.5
	btn.tooltip_text = tooltip
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE

	var radius := int(round(rect.size.x * 0.5))
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_ICON_NORMAL_BG
	style.border_color = Color.WHITE
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.anti_aliasing = true
	style.anti_aliasing_size = 1.0
	style.shadow_color = Color(0.06, 0.0, 0.14, 0.35)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)

	btn.add_theme_stylebox_override("normal", style)
	btn.add_theme_stylebox_override("hover", style)
	btn.add_theme_stylebox_override("pressed", style)
	btn.add_theme_stylebox_override("focus", style)

	var icon_rect := TextureRect.new()
	icon_rect.texture = icon_tex
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size = icon_size
	icon_rect.position = (rect.size - icon_size) * 0.5
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(icon_rect)

	btn.mouse_entered.connect(func() -> void:
		_animate_button_state(
			btn,
			style,
			Vector2(1.12, 1.12),
			COLOR_ICON_HOVER_BG,
			Color.WHITE,
			Color(0.85, 0.45, 1.0, 0.45),
			HOVER_DURATION
		)
	)
	btn.mouse_exited.connect(func() -> void:
		_animate_button_state(
			btn,
			style,
			Vector2.ONE,
			COLOR_ICON_NORMAL_BG,
			Color.WHITE,
			Color(0.06, 0.0, 0.14, 0.35),
			HOVER_DURATION
		)
	)
	btn.button_down.connect(func() -> void:
		_animate_scale_only(btn, Vector2(0.94, 0.94), PRESS_DURATION)
	)
	btn.button_up.connect(func() -> void:
		var target_scale := Vector2(1.12, 1.12) if btn.is_hovered() else Vector2.ONE
		_animate_scale_only(btn, target_scale, PRESS_DURATION)
	)

	return btn


func _animate_button_state(
	btn: Control,
	style: StyleBoxFlat,
	target_scale: Vector2,
	target_bg: Color,
	target_border: Color,
	target_shadow: Color,
	duration: float
) -> void:
	_kill_button_tween(btn)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target_scale, duration)
	tw.tween_property(style, "bg_color", target_bg, duration)
	tw.tween_property(style, "border_color", target_border, duration)
	tw.tween_property(style, "shadow_color", target_shadow, duration)
	_active_tweens[btn.get_instance_id()] = tw


func _animate_scale_only(btn: Control, target_scale: Vector2, duration: float) -> void:
	_kill_button_tween(btn)
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target_scale, duration)
	_active_tweens[btn.get_instance_id()] = tw


func _kill_button_tween(btn: Control) -> void:
	var id := btn.get_instance_id()
	if _active_tweens.has(id):
		var old_tw: Tween = _active_tweens[id]
		if old_tw and old_tw.is_valid():
			old_tw.kill()


func _build_modal() -> void:
	_modal_overlay = ColorRect.new()
	_modal_overlay.name = "ModalOverlay"
	_modal_overlay.color = Color(0.05, 0.02, 0.10, 0.80)
	_modal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_overlay.visible = false
	_modal_overlay.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_hide_modal()
	)
	add_child(_modal_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_overlay.add_child(center)

	_modal_panel = PanelContainer.new()
	_modal_panel.custom_minimum_size = Vector2(580, 350)
	_modal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1e1038")
	style.border_color = COLOR_BTN_NORMAL_BORDER
	style.set_border_width_all(4)
	style.set_corner_radius_all(14)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	style.shadow_size = 14
	_modal_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_modal_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	_modal_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	margin.add_child(vbox)

	_modal_title = Label.new()
	_modal_title.add_theme_font_override("font", PIXEL_FONT)
	_modal_title.add_theme_font_size_override("font_size", 32)
	_modal_title.add_theme_color_override("font_color", Color("#ffd84d"))
	_modal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_modal_title)

	_modal_body = RichTextLabel.new()
	_modal_body.bbcode_enabled = true
	_modal_body.fit_content = true
	_modal_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal_body.add_theme_font_size_override("normal_font_size", 18)
	_modal_body.add_theme_font_size_override("bold_font_size", 18)
	_modal_body.add_theme_font_size_override("italics_font_size", 17)
	_modal_body.add_theme_color_override("default_color", COLOR_BTN_NORMAL_BG)
	vbox.add_child(_modal_body)

	var close_btn := _create_menu_button("ModalCloseButton", "Fechar", Rect2(0, 0, 180, 48), true)
	close_btn.custom_minimum_size = Vector2(180, 48)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.resized.connect(func() -> void: close_btn.pivot_offset = close_btn.size * 0.5)
	close_btn.pressed.connect(_hide_modal)
	vbox.add_child(close_btn)


func _show_modal(title: String, bbcode_text: String) -> void:
	_modal_title.text = title
	_modal_body.text = bbcode_text
	_modal_overlay.visible = true
	_modal_panel.pivot_offset = _modal_panel.size * 0.5
	_modal_panel.scale = Vector2(0.92, 0.92)
	_modal_overlay.modulate.a = 0.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_modal_overlay, "modulate:a", 1.0, 0.14)
	tw.tween_property(_modal_panel, "scale", Vector2.ONE, 0.16)


func _hide_modal() -> void:
	_modal_overlay.visible = false


func _on_play_pressed() -> void:
	_transition_to_scene(CLASSROOM_INTRO_SCENE)


func _on_continue_pressed() -> void:
	_transition_to_scene(WORLD_SCENE)


func _on_options_pressed() -> void:
	_show_modal(
		"Configurações e Controles",
		"[b]Controles do Jogo:[/b]\n" +
		"• [b]W, A, S, D[/b] ou [b]Setas[/b]: Movimentar Hidro pelo mapa\n" +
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
		"[b]Programação:[/b] Danilo e Caio\n" +
		"[b]Ilustração e Arte:[/b] Mayrom\n" +
		"[b]Gestão de Projeto:[/b] Bruna e Ravel[/center]"
	)


func _on_help_pressed() -> void:
	_show_modal(
		"Como Jogar",
		"1. [b]Aula de Química:[/b] Acompanhe a conversa entre a Professora Miriam e a Hidro sobre a molécula da Água ([b]H₂O[/b]) e as regras de segurança no laboratório.\n\n" +
		"2. [b]Diálogos Interativos:[/b] Use o botão [b]Próximo[/b] (ou [b]Espaço/Enter[/b]) para avançar no seu ritmo, ou ative o botão [b]Play (▶)[/b] na lousa para acompanhar automaticamente.\n\n" +
		"3. [b]Exploração e Alquimia:[/b] Colete Hidrogênio ([b]H[/b]) e Oxigênio ([b]O[/b]) pelo mapa e pressione [b][B][/b] para sintetizar Água ([b]H₂O[/b]) no caldeirão!"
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
