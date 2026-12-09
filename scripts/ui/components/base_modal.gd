class_name BaseModal
extends Control

## Componente base reutilizável de modais e janelas informativas (Decisões 003 e 004).
## Suporta os presets visuais de UITheme, botão circular opcional de fechar (✕),
## modo declarativo rápido (show_info) e composição customizada via content_slot,
## com custo zero de CPU quando fechado.

signal opened
signal closed

const OPEN_ALPHA_DURATION: float = 0.15
const OPEN_SCALE_DURATION: float = 0.18
const CLOSE_DURATION: float = 0.11

@export var preset: UITheme.WindowPreset = UITheme.WindowPreset.ALCHEMICAL_PURPLE
@export var close_on_backdrop_click: bool = true
@export var close_on_escape: bool = true
@export var show_close_button: bool = false:
	set(value):
		show_close_button = value
		if is_node_ready() and _close_button:
			_close_button.visible = value

@onready var _backdrop: ColorRect = $Backdrop
@onready var _modal_panel: PanelContainer = $CenterContainer/ModalPanel
@onready var _margin_container: MarginContainer = $CenterContainer/ModalPanel/MarginContainer
@onready var _header_vbox: VBoxContainer = $CenterContainer/ModalPanel/MarginContainer/MainVBox/HeaderVBox
@onready var _subtitle_label: Label = $CenterContainer/ModalPanel/MarginContainer/MainVBox/HeaderVBox/SubtitleLabel
@onready var _title_label: Label = $CenterContainer/ModalPanel/MarginContainer/MainVBox/HeaderVBox/TitleLabel
@onready var _header_separator: HSeparator = $CenterContainer/ModalPanel/MarginContainer/MainVBox/HeaderSeparator
@onready var _content_slot: VBoxContainer = $CenterContainer/ModalPanel/MarginContainer/MainVBox/ContentSlot
@onready var _body_label: RichTextLabel = $CenterContainer/ModalPanel/MarginContainer/MainVBox/ContentSlot/BodyLabel
@onready var _footer_hbox: HBoxContainer = $CenterContainer/ModalPanel/MarginContainer/MainVBox/FooterHBox
@onready var _close_button: Button = $CenterContainer/ModalPanel/CloseButtonLayer/CloseButton

var _modal_tween: Tween
var _is_closing: bool = false
var _max_scroll_height: float = 380.0


func _ready() -> void:
	set_process(false)
	set_process_unhandled_input(visible)
	_backdrop.gui_input.connect(_on_backdrop_gui_input)
	_modal_panel.resized.connect(_on_modal_panel_resized)
	_setup_close_button()
	set_preset(preset)


func _setup_close_button() -> void:
	var close_styles: Dictionary = UITheme.get_close_button_styles()
	var normal_style: StyleBoxFlat = close_styles["normal"] as StyleBoxFlat
	var hover_style: StyleBoxFlat = close_styles["hover"] as StyleBoxFlat

	_close_button.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_close_button.add_theme_font_size_override("font_size", 18)
	_close_button.add_theme_color_override("font_color", Color.WHITE)
	_close_button.add_theme_color_override("font_hover_color", Color.WHITE)
	_close_button.add_theme_color_override("font_pressed_color", Color.WHITE)
	_close_button.add_theme_color_override("font_focus_color", Color.WHITE)
	_close_button.add_theme_stylebox_override("normal", normal_style)
	_close_button.add_theme_stylebox_override("hover", hover_style)
	_close_button.add_theme_stylebox_override("pressed", hover_style)
	_close_button.add_theme_stylebox_override("focus", normal_style)

	UITheme.apply_button_juiciness(_close_button, 1.10, 0.94, Color.WHITE)
	_close_button.pressed.connect(func() -> void: close_modal())
	_close_button.visible = show_close_button


func _unhandled_input(event: InputEvent) -> void:
	if is_open() and close_on_escape and event.is_action_pressed("ui_cancel"):
		close_modal()
		get_viewport().set_input_as_handled()


## Retorna true se o modal está visível e não está em transição de fechamento
func is_open() -> bool:
	return visible and not _is_closing


## Aplica um dos 3 presets semânticos definidos em UITheme
func set_preset(new_preset: UITheme.WindowPreset) -> void:
	preset = new_preset
	if not is_node_ready():
		return

	var palette: Dictionary = UITheme.get_preset_palette(preset)
	_backdrop.color = palette["backdrop"]
	_modal_panel.add_theme_stylebox_override("panel", UITheme.get_panel_style(preset))

	_subtitle_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_subtitle_label.add_theme_font_size_override("font_size", 14)
	_subtitle_label.add_theme_color_override("font_color", palette["subtitle"])

	_title_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_title_label.add_theme_font_size_override("font_size", 28)
	_title_label.add_theme_color_override("font_color", palette["title"])

	_header_separator.modulate = palette["separator"]

	_body_label.add_theme_font_size_override("normal_font_size", 17)
	_body_label.add_theme_font_size_override("bold_font_size", 17)
	_body_label.add_theme_font_size_override("italics_font_size", 16)
	_body_label.add_theme_color_override("default_color", palette["body"])


## Define o tamanho mínimo do painel central do modal
func set_min_panel_size(min_size: Vector2) -> void:
	_modal_panel.custom_minimum_size = min_size


## Ajusta as margens internas do painel central do modal
func set_content_margins(left: int, top: int, right: int, bottom: int) -> void:
	_margin_container.add_theme_constant_override("margin_left", left)
	_margin_container.add_theme_constant_override("margin_top", top)
	_margin_container.add_theme_constant_override("margin_right", right)
	_margin_container.add_theme_constant_override("margin_bottom", bottom)


## Ativa ou oculta o botão circular de fechar (✕) no canto superior direito do ModalPanel
func set_show_close_button(enabled: bool) -> void:
	show_close_button = enabled


## Ajusta o tamanho da fonte do título principal
func set_title_font_size(px_size: int) -> void:
	_title_label.add_theme_font_size_override("font_size", px_size)


## Ajusta o tamanho da fonte do corpo BBCode padrão
func set_body_font_size(px_size: int) -> void:
	_body_label.add_theme_font_size_override("normal_font_size", px_size)
	_body_label.add_theme_font_size_override("bold_font_size", px_size)
	_body_label.add_theme_font_size_override("italics_font_size", maxi(px_size - 1, 10))


## Configura título, subtítulo opcional e visibilidade do separador
func set_header(title_text: String, subtitle_text: String = "", show_separator: bool = false) -> void:
	_title_label.text = title_text
	_title_label.visible = not title_text.is_empty()

	_subtitle_label.text = subtitle_text
	_subtitle_label.visible = not subtitle_text.is_empty()

	_header_vbox.visible = _title_label.visible or _subtitle_label.visible
	_header_separator.visible = show_separator


## Configura o texto em BBCode do corpo padrão com rolagem automática caso ultrapasse max_scroll_height
func set_body_bbcode(bbcode_text: String, max_scroll_height: float = 380.0) -> void:
	_max_scroll_height = max_scroll_height
	if bbcode_text.is_empty():
		_body_label.text = ""
		_body_label.visible = false
		_body_label.fit_content = true
		_body_label.scroll_active = false
		_body_label.custom_minimum_size.y = 0.0
		return

	_body_label.visible = true
	_body_label.fit_content = true
	_body_label.scroll_active = false
	_body_label.custom_minimum_size.y = 0.0
	_body_label.text = bbcode_text
	call_deferred("_update_body_scroll_state")


## Retorna o container de conteúdo para composição customizada
func get_content_slot() -> VBoxContainer:
	return _content_slot


## Remove apenas nós customizados adicionados ao content_slot, preservando o BodyLabel interno
func clear_custom_content() -> void:
	for child: Node in _content_slot.get_children():
		if child != _body_label:
			child.queue_free()


## Remove todos os botões atuais do rodapé
func clear_actions() -> void:
	for child: Node in _footer_hbox.get_children():
		child.queue_free()
	_footer_hbox.visible = false


## Adiciona um botão de ação ao rodapé usando o tema do preset atual
func add_action(
	label_text: String,
	callback: Callable = Callable(),
	primary: bool = true,
	min_size: Vector2 = Vector2(180, 44),
	font_size: int = 18
) -> Button:
	var btn: Button = UITheme.create_action_button(label_text, preset, primary, min_size, font_size)
	if callback.is_valid():
		btn.pressed.connect(callback)
	else:
		btn.pressed.connect(func() -> void: close_modal())
	_footer_hbox.add_child(btn)
	_footer_hbox.visible = true
	return btn


## Modo declarativo rápido: configura cabeçalho, corpo BBCode e ações a partir de um Dictionary e abre o modal
func show_info(config: Dictionary) -> void:
	if config.has("preset"):
		var target_preset: int = int(config["preset"])
		set_preset(target_preset as UITheme.WindowPreset)
	if config.has("min_size"):
		var min_sz: Vector2 = config["min_size"]
		set_min_panel_size(min_sz)
	if config.has("close_on_backdrop"):
		close_on_backdrop_click = bool(config["close_on_backdrop"])
	if config.has("close_on_escape"):
		close_on_escape = bool(config["close_on_escape"])
	if config.has("show_close_button"):
		set_show_close_button(bool(config["show_close_button"]))
	if config.has("title_font_size"):
		set_title_font_size(int(config["title_font_size"]))
	if config.has("body_font_size"):
		set_body_font_size(int(config["body_font_size"]))

	clear_custom_content()
	var title_text: String = String(config.get("title", ""))
	var subtitle_text: String = String(config.get("subtitle", ""))
	var show_sep: bool = bool(config.get("show_separator", false))
	set_header(title_text, subtitle_text, show_sep)

	var bbcode: String = String(config.get("bbcode", ""))
	var max_h: float = float(config.get("max_scroll_height", 380.0))
	set_body_bbcode(bbcode, max_h)

	clear_actions()
	var actions: Array = config.get("actions", []) as Array
	if actions.is_empty():
		add_action("Fechar", Callable(), true)
	else:
		for item: Variant in actions:
			if item is Dictionary:
				var act: Dictionary = item as Dictionary
				var label_text: String = String(act.get("text", "Fechar"))
				var cb: Callable = act.get("callback", Callable()) as Callable
				var is_primary: bool = bool(act.get("primary", true))
				var act_size: Vector2 = act.get("min_size", Vector2(180, 44)) as Vector2
				var act_font: int = int(act.get("font_size", 18))
				add_action(label_text, cb, is_primary, act_size, act_font)

	var animate: bool = bool(config.get("animate", true))
	open_modal(animate)


## Abre o modal com animação suave de entrada (scale + alpha) e emite o sinal opened
func open_modal(animate: bool = true, wait_for_layout: bool = false) -> void:
	_kill_tween()
	_is_closing = false
	visible = true
	set_process_unhandled_input(true)
	call_deferred("_update_body_scroll_state")

	if animate and is_inside_tree():
		modulate.a = 0.0
		_modal_tween = create_tween()
		if wait_for_layout:
			# O CenterContainer reposiciona o painel e redefine sua escala ao ordenar os filhos.
			var opening_tween: Tween = _modal_tween
			opening_tween.pause()
			await get_tree().process_frame
			if not opening_tween.is_valid():
				return
			opening_tween.play()
		_modal_panel.pivot_offset = _modal_panel.size * 0.5
		_modal_panel.scale = Vector2(0.93, 0.93)
		_modal_tween.set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_modal_tween.tween_property(self, "modulate:a", 1.0, OPEN_ALPHA_DURATION)
		_modal_tween.tween_property(_modal_panel, "scale", Vector2.ONE, OPEN_SCALE_DURATION)
	else:
		modulate.a = 1.0
		_modal_panel.scale = Vector2.ONE

	opened.emit()


## Fecha o modal e emite o sinal closed ao concluir
func close_modal(immediate: bool = false) -> void:
	if not visible:
		return

	if immediate or not is_inside_tree():
		_kill_tween()
		_finalize_close()
		return

	if _is_closing:
		return

	_is_closing = true
	set_process_unhandled_input(false)
	_kill_tween()
	_modal_panel.pivot_offset = _modal_panel.size * 0.5
	_modal_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_modal_tween.tween_property(self, "modulate:a", 0.0, CLOSE_DURATION)
	_modal_tween.tween_property(_modal_panel, "scale", Vector2(0.95, 0.95), CLOSE_DURATION)
	_modal_tween.chain().tween_callback(_finalize_close)


func _finalize_close() -> void:
	_is_closing = false
	visible = false
	set_process_unhandled_input(false)
	modulate.a = 1.0
	_modal_panel.scale = Vector2.ONE
	closed.emit()


func _kill_tween() -> void:
	if _modal_tween and _modal_tween.is_valid():
		_modal_tween.kill()
	_modal_tween = null


func _update_body_scroll_state() -> void:
	if not visible or not _body_label.visible or _max_scroll_height <= 0.0:
		return
	var content_h: int = _body_label.get_content_height()
	if content_h > int(_max_scroll_height):
		_body_label.fit_content = false
		_body_label.scroll_active = true
		_body_label.custom_minimum_size.y = _max_scroll_height
	else:
		_body_label.fit_content = true
		_body_label.scroll_active = false
		_body_label.custom_minimum_size.y = 0.0


func _on_modal_panel_resized() -> void:
	_modal_panel.pivot_offset = _modal_panel.size * 0.5


func _on_backdrop_gui_input(event: InputEvent) -> void:
	if not close_on_backdrop_click or not is_open():
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		close_modal()
		accept_event()
