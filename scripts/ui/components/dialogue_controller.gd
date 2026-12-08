class_name DialogueController
extends Control

## Controlador reutilizável de sequências de diálogo (Decisão 003).
## Gerencia fila de falas em dados puros, entrada unificada (clique, Espaço, Enter, E, Seta),
## modo automático (auto_play) e ancoragem híbrida (SCREEN_RECT ou WORLD_NODE).

signal dialogue_started
signal line_changed(index: int, line_data: Dictionary)
signal dialogue_finished
signal auto_play_changed(enabled: bool)

enum AnchorMode {
	SCREEN_RECT,
	WORLD_NODE,
}

const SPEECH_BUBBLE_SCENE: PackedScene = preload("res://scenes/ui/components/speech_bubble.tscn")

const AUTO_READ_MIN_SECONDS: float = 2.2
const AUTO_READ_MAX_SECONDS: float = 4.8
const AUTO_READ_BASE_SECONDS: float = 1.35
const AUTO_READ_PER_CHAR_SECONDS: float = 0.022

const DEFAULT_WORLD_BUBBLE_SIZE := Vector2(430, 134)
const WORLD_HEAD_OFFSET_PX: float = 54.0
const WORLD_BELOW_OFFSET_PX: float = 20.0
const VIEWPORT_REF_RECT := Rect2(0, 0, 1280, 720)

@export var anchor_mode: AnchorMode = AnchorMode.SCREEN_RECT
@export var hide_bubble_on_finish: bool = true
@export var auto_finish: bool = false

var speech_bubble: SpeechBubble

var _lines: Array[Dictionary] = []
var _current_index: int = 0
var _active: bool = false
var _default_target: Node2D = null
var _start_frame: int = -1

var _auto_play: bool = false
var _auto_wait_timer: float = 0.0
var _auto_wait_target: float = AUTO_READ_MIN_SECONDS


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(false)
	set_process_unhandled_input(false)

	speech_bubble = SPEECH_BUBBLE_SCENE.instantiate() as SpeechBubble
	speech_bubble.clicked.connect(advance)
	speech_bubble.typing_finished.connect(_on_bubble_typing_finished)
	add_child(speech_bubble)


func _process(delta: float) -> void:
	if not _active:
		set_process(false)
		return

	if anchor_mode == AnchorMode.WORLD_NODE:
		_update_world_anchor()

	if _auto_play and not speech_bubble.is_typing():
		_auto_wait_timer += delta
		if _auto_wait_timer >= _auto_wait_target:
			_auto_wait_timer = 0.0
			if _current_index + 1 < _lines.size() or auto_finish:
				advance()
			else:
				set_auto_play(false)


func _unhandled_input(event: InputEvent) -> void:
	if not _active or Engine.get_process_frames() == _start_frame:
		return

	var trigger: bool = false
	if event.is_action_pressed("interact"):
		trigger = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_RIGHT, KEY_E]:
			trigger = true

	if trigger:
		advance()
		get_viewport().set_input_as_handled()


## Retorna true se há um diálogo ativo em execução
func is_active() -> bool:
	return _active


## Retorna true se o modo de avanço automático está ligado
func is_auto_play() -> bool:
	return _auto_play


## Retorna o índice da fala atual
func get_current_index() -> int:
	return _current_index


## Retorna o total de falas da sequência atual
func get_line_count() -> int:
	return _lines.size()


## Inicia uma sequência de falas baseada em dados puros
func start_dialogue(lines: Array[Dictionary], default_world_target: Node2D = null) -> void:
	if lines.is_empty():
		return

	_lines = lines.duplicate()
	_default_target = default_world_target
	_current_index = 0
	_active = true
	_start_frame = Engine.get_process_frames()
	_auto_wait_timer = 0.0

	set_process_unhandled_input(true)
	_refresh_process_state()
	dialogue_started.emit()
	_show_line(0, true)


## Avança a fala atual (1º toque revela o texto; 2º toque vai à próxima fala ou encerra)
func advance() -> void:
	if not _active:
		return

	if speech_bubble.is_typing():
		speech_bubble.reveal_all()
		return

	if _current_index + 1 < _lines.size():
		_current_index += 1
		_show_line(_current_index, true)
	else:
		stop_dialogue(hide_bubble_on_finish)


## Ativa ou desativa a reprodução automática proporcional ao comprimento de cada fala
func set_auto_play(enabled: bool) -> void:
	if _auto_play == enabled:
		return
	_auto_play = enabled
	_auto_wait_timer = 0.0
	if _auto_play and not auto_finish and _active and not speech_bubble.is_typing() and _current_index >= _lines.size() - 1:
		_auto_wait_target = AUTO_READ_MIN_SECONDS
	_refresh_process_state()
	auto_play_changed.emit(_auto_play)


## Alterna entre modo manual e reprodução automática
func toggle_auto_play() -> void:
	set_auto_play(not _auto_play)


## Encerra o diálogo atual e libera processamento ocioso
func stop_dialogue(hide_bubble: bool = true) -> void:
	if not _active:
		return
	_active = false
	set_auto_play(false)
	set_process(false)
	set_process_unhandled_input(false)
	if hide_bubble and speech_bubble:
		speech_bubble.close_bubble()
	dialogue_finished.emit()


func _show_line(index: int, animate_pop: bool) -> void:
	var line_data: Dictionary = _lines[index]
	var speaker_id: String = String(line_data.get("speaker", "default"))
	var override_name: String = String(line_data.get("name", ""))
	var text_content: String = String(line_data.get("text", ""))

	speech_bubble.apply_speaker(speaker_id, override_name)

	if anchor_mode == AnchorMode.SCREEN_RECT:
		var rect: Rect2 = line_data.get("rect", Rect2(64, 48, 560, 150)) as Rect2
		var tail_side: SpeechBubble.TailSide = int(line_data.get("tail_side", SpeechBubble.TailSide.NONE)) as SpeechBubble.TailSide
		var tail_target: Vector2 = line_data.get("tail_target", rect.get_center()) as Vector2
		speech_bubble.configure_geometry(rect, tail_side, tail_target, _get_clamp_bounds())
	else:
		_update_world_anchor()

	_auto_wait_timer = 0.0
	_auto_wait_target = clampf(
		AUTO_READ_BASE_SECONDS + float(text_content.length()) * AUTO_READ_PER_CHAR_SECONDS,
		AUTO_READ_MIN_SECONDS,
		AUTO_READ_MAX_SECONDS
	)
	speech_bubble.show_text(text_content, animate_pop)
	line_changed.emit(index, line_data)


func _update_world_anchor() -> void:
	if _current_index < 0 or _current_index >= _lines.size():
		return
	var line_data: Dictionary = _lines[_current_index]
	var target_node: Node2D = line_data.get("target", _default_target) as Node2D
	var bubble_size: Vector2 = line_data.get("size", DEFAULT_WORLD_BUBBLE_SIZE) as Vector2
	var clamp_bounds: Rect2 = _get_clamp_bounds()

	if target_node == null or not is_instance_valid(target_node):
		var fallback_pos := Vector2((clamp_bounds.size.x - bubble_size.x) * 0.5, 48.0)
		speech_bubble.configure_geometry(
			Rect2(fallback_pos, bubble_size),
			SpeechBubble.TailSide.NONE,
			fallback_pos,
			clamp_bounds
		)
		return

	var screen_origin: Vector2 = target_node.get_global_transform_with_canvas().origin
	var tail_side: SpeechBubble.TailSide = SpeechBubble.TailSide.BOTTOM
	var tail_target: Vector2 = screen_origin - Vector2(0.0, WORLD_HEAD_OFFSET_PX)
	var desired_pos := Vector2(screen_origin.x - bubble_size.x * 0.5, tail_target.y - bubble_size.y - 22.0)

	# Se o interlocutor estiver próximo ao topo da tela, inverte a pontinha para cima (abaixo do alvo)
	if desired_pos.y < clamp_bounds.position.y + 16.0:
		tail_side = SpeechBubble.TailSide.TOP
		tail_target = screen_origin + Vector2(0.0, WORLD_BELOW_OFFSET_PX)
		desired_pos.y = tail_target.y + 22.0

	speech_bubble.configure_geometry(
		Rect2(desired_pos, bubble_size),
		tail_side,
		tail_target,
		clamp_bounds
	)


func _get_clamp_bounds() -> Rect2:
	if anchor_mode == AnchorMode.SCREEN_RECT:
		return VIEWPORT_REF_RECT
	var vp: Viewport = get_viewport()
	if vp:
		var vis_rect: Rect2 = vp.get_visible_rect()
		if vis_rect.size.x > 0.0 and vis_rect.size.y > 0.0:
			return vis_rect
	return VIEWPORT_REF_RECT


func _refresh_process_state() -> void:
	set_process(_active and (anchor_mode == AnchorMode.WORLD_NODE or _auto_play))


func _on_bubble_typing_finished() -> void:
	_auto_wait_timer = 0.0
