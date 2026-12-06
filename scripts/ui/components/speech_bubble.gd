class_name SpeechBubble
extends Control

## Balão de conversa reutilizável em estilo pixel art (Decisões 002 e 003).
## Suporta pontinha direcional nos 4 lados (LEFT, RIGHT, TOP, BOTTOM),
## proteção contra corte nas bordas da tela, efeito typewriter e chevron animado sem custo ocioso.

signal clicked
signal typing_finished

enum TailSide {
	NONE,
	LEFT,
	RIGHT,
	TOP,
	BOTTOM,
}

const CHAR_REVEAL_INTERVAL: float = 0.024
const POP_DURATION: float = 0.14
const TAIL_PROTRUSION: float = 24.0
const CORNER_SAFE_MARGIN: float = 28.0

@onready var _tail_border_poly: Polygon2D = $TailBorder
@onready var _bubble_panel: Panel = $BubblePanel
@onready var _tail_fill_poly: Polygon2D = $TailFill
@onready var _speaker_badge: PanelContainer = $SpeakerBadge
@onready var _speaker_label: Label = $SpeakerBadge/SpeakerLabel
@onready var _dialogue_label: RichTextLabel = $DialogueText
@onready var _continue_chevron: Polygon2D = $ContinueChevron

var _is_typing: bool = false
var _char_timer: float = 0.0
var _target_char_count: int = 0
var _pop_tween: Tween
var _chevron_tween: Tween


func _ready() -> void:
	set_process(false)
	_bubble_panel.add_theme_stylebox_override("panel", UITheme.get_bubble_panel_style())
	_bubble_panel.gui_input.connect(_on_bubble_panel_gui_input)

	_speaker_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_speaker_label.add_theme_font_size_override("font_size", 18)

	_dialogue_label.add_theme_font_override("normal_font", UITheme.PIXEL_FONT)
	_dialogue_label.add_theme_font_override("bold_font", UITheme.PIXEL_FONT)
	_dialogue_label.add_theme_font_size_override("normal_font_size", 21)
	_dialogue_label.add_theme_font_size_override("bold_font_size", 21)
	_dialogue_label.add_theme_color_override("default_color", UITheme.COLOR_BUBBLE_TEXT)
	_dialogue_label.add_theme_constant_override("line_separation", 2)


func _process(delta: float) -> void:
	if not visible or not _is_typing:
		set_process(false)
		return

	_char_timer += delta
	var chars_to_add: int = int(_char_timer / CHAR_REVEAL_INTERVAL)
	if chars_to_add > 0:
		_char_timer = fmod(_char_timer, CHAR_REVEAL_INTERVAL)
		_dialogue_label.visible_characters += chars_to_add
		if _dialogue_label.visible_characters >= _target_char_count:
			reveal_all()


## Aplica o perfil visual (nome e paleta da etiqueta) de um interlocutor do catálogo UITheme
func apply_speaker(speaker_id: String, override_name: String = "") -> void:
	var profile: Dictionary = UITheme.get_speaker_profile(speaker_id)
	var display_name: String = override_name if not override_name.is_empty() else String(profile.get("name", ""))

	if display_name.is_empty():
		_speaker_badge.visible = false
	else:
		_speaker_badge.visible = true
		_speaker_label.text = display_name
		_speaker_badge.add_theme_stylebox_override("panel", UITheme.get_speaker_badge_style(speaker_id))
		_speaker_label.add_theme_color_override("font_color", profile["badge_text"])

	_continue_chevron.color = profile["badge_border"]


## Configura retângulo, proteção contra corte nas bordas da tela e pontinha direcional nos 4 lados
func configure_geometry(
	desired_rect: Rect2,
	tail_side: TailSide,
	tail_target_screen: Vector2,
	clamp_bounds: Rect2 = Rect2(0, 0, 1280, 720),
	edge_padding: float = 14.0
) -> void:
	var w: float = desired_rect.size.x
	var h: float = desired_rect.size.y

	var pad_left: float = edge_padding + (TAIL_PROTRUSION if tail_side == TailSide.LEFT else 0.0)
	var pad_right: float = edge_padding + (TAIL_PROTRUSION if tail_side == TailSide.RIGHT else 0.0)
	var pad_top: float = edge_padding + (TAIL_PROTRUSION if tail_side == TailSide.TOP else 0.0)
	var pad_bottom: float = edge_padding + (TAIL_PROTRUSION if tail_side == TailSide.BOTTOM else 0.0)

	var min_x: float = clamp_bounds.position.x + pad_left
	var max_x: float = maxf(min_x, clamp_bounds.end.x - pad_right - w)
	var min_y: float = clamp_bounds.position.y + pad_top
	var max_y: float = maxf(min_y, clamp_bounds.end.y - pad_bottom - h)

	var clamped_pos := Vector2(
		clampf(desired_rect.position.x, min_x, max_x),
		clampf(desired_rect.position.y, min_y, max_y)
	)
	position = clamped_pos
	size = Vector2(w, h)

	if _speaker_badge.visible:
		_dialogue_label.position = Vector2(22, 48)
		_dialogue_label.size = Vector2(w - 44.0, h - 60.0)
	else:
		_dialogue_label.position = Vector2(22, 18)
		_dialogue_label.size = Vector2(w - 44.0, h - 30.0)

	_continue_chevron.position = Vector2(w - 28.0, h - 20.0)
	_update_tail_polygons(w, h, tail_side, tail_target_screen - clamped_pos)


## Exibe o texto com efeito typewriter e microanimação opcional de pop
func show_text(bbcode_or_text: String, animate_pop: bool = true) -> void:
	visible = true
	_dialogue_label.text = bbcode_or_text
	_target_char_count = _get_target_char_count()
	_dialogue_label.visible_characters = 0
	_char_timer = 0.0
	_stop_chevron_bob()
	_continue_chevron.visible = false

	if _target_char_count <= 0:
		reveal_all()
	else:
		_is_typing = true
		set_process(true)

	if animate_pop and is_inside_tree():
		_kill_pop_tween()
		scale = Vector2(0.95, 0.95)
		modulate.a = 0.0
		_pop_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_pop_tween.tween_property(self, "scale", Vector2.ONE, POP_DURATION)
		_pop_tween.tween_property(self, "modulate:a", 1.0, POP_DURATION)
	else:
		scale = Vector2.ONE
		modulate.a = 1.0


## Revela instantaneamente o texto completo e ativa o indicador de avanço
func reveal_all() -> void:
	_is_typing = false
	_dialogue_label.visible_characters = -1
	set_process(false)
	_continue_chevron.visible = true
	_start_chevron_bob()
	typing_finished.emit()


## Retorna true enquanto o texto ainda está sendo digitado
func is_typing() -> bool:
	return _is_typing


## Fecha o balão e interrompe qualquer processamento ou tween em loop
func close_bubble() -> void:
	_kill_pop_tween()
	_stop_chevron_bob()
	_is_typing = false
	set_process(false)
	_continue_chevron.visible = false
	visible = false
	scale = Vector2.ONE
	modulate.a = 1.0


func _get_target_char_count() -> int:
	var total: int = _dialogue_label.get_total_character_count()
	if total > 0:
		return total
	return _dialogue_label.get_parsed_text().length()


func _update_tail_polygons(w: float, h: float, tail_side: TailSide, local_target: Vector2) -> void:
	var safe_y_max: float = maxf(CORNER_SAFE_MARGIN, h - CORNER_SAFE_MARGIN)
	var safe_x_max: float = maxf(CORNER_SAFE_MARGIN, w - CORNER_SAFE_MARGIN)

	match tail_side:
		TailSide.RIGHT:
			var tail_y: float = clampf(local_target.y, CORNER_SAFE_MARGIN, safe_y_max)
			pivot_offset = Vector2(w * 0.85, tail_y)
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

		TailSide.LEFT:
			var tail_y: float = clampf(local_target.y, CORNER_SAFE_MARGIN, safe_y_max)
			pivot_offset = Vector2(w * 0.15, tail_y)
			_tail_border_poly.polygon = PackedVector2Array([
				Vector2(6.0, tail_y - 16.0),
				Vector2(-24.0, tail_y + 2.0),
				Vector2(6.0, tail_y + 20.0),
			])
			_tail_fill_poly.polygon = PackedVector2Array([
				Vector2(5.0, tail_y - 11.0),
				Vector2(-17.0, tail_y + 2.0),
				Vector2(5.0, tail_y + 15.0),
			])

		TailSide.BOTTOM:
			var tail_x: float = clampf(local_target.x, CORNER_SAFE_MARGIN, safe_x_max)
			pivot_offset = Vector2(tail_x, h)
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

		TailSide.TOP:
			var tail_x: float = clampf(local_target.x, CORNER_SAFE_MARGIN, safe_x_max)
			pivot_offset = Vector2(tail_x, 0.0)
			_tail_border_poly.polygon = PackedVector2Array([
				Vector2(tail_x - 18.0, 6.0),
				Vector2(tail_x + 18.0, 6.0),
				Vector2(tail_x, -22.0),
			])
			_tail_fill_poly.polygon = PackedVector2Array([
				Vector2(tail_x - 13.0, 5.0),
				Vector2(tail_x + 13.0, 5.0),
				Vector2(tail_x, -15.0),
			])

		_:
			pivot_offset = Vector2(w * 0.5, h * 0.5)
			_tail_border_poly.polygon = PackedVector2Array()
			_tail_fill_poly.polygon = PackedVector2Array()


func _start_chevron_bob() -> void:
	_stop_chevron_bob()
	if not is_inside_tree():
		return
	_chevron_tween = create_tween().set_loops()
	_chevron_tween.tween_property(_continue_chevron, "offset:y", 3.0, 0.45).set_trans(Tween.TRANS_SINE)
	_chevron_tween.tween_property(_continue_chevron, "offset:y", 0.0, 0.45).set_trans(Tween.TRANS_SINE)


func _stop_chevron_bob() -> void:
	if _chevron_tween and _chevron_tween.is_valid():
		_chevron_tween.kill()
	_chevron_tween = null
	if _continue_chevron:
		_continue_chevron.offset = Vector2.ZERO


func _kill_pop_tween() -> void:
	if _pop_tween and _pop_tween.is_valid():
		_pop_tween.kill()
	_pop_tween = null


func _on_bubble_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit()
		accept_event()
