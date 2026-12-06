class_name World
extends Node2D

const BenchView = preload("res://scripts/bench/bench_view.gd")
const CaveEntrance = preload("res://scripts/props/cave_entrance.gd")
const DemoEndingOverlay = preload("res://scripts/ui/demo_ending_overlay.gd")
const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")

## Controlador principal do mundo de jogo.
## Conecta a exploração top-down, o modo de síntese alquímica na bancada (tecla B),
## e as instâncias compartilhadas de DialogueController (WORLD_NODE) e BaseModal na HUD.

@onready var map_generator: MapGenerator = $MapGenerator
@onready var player: Player = $MapGenerator/PropsContainer/Player
@onready var debug_camera: DebugCamera = $DebugCamera

var bench_view: BenchView
var dialogue_controller: DialogueController
var info_modal: BaseModal

var _bench_hud_btn: Button
var _inventory_hud_label: Label
var _demo_ended: bool = false


func _ready() -> void:
	_create_hud()
	_create_bench()
	if map_generator:
		map_generator.map_generated.connect(func(_seed: int) -> void: _connect_cave_entrance())
	_connect_cave_entrance()


func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)

	# Painel de atalho no topo superior direito
	var top_right := MarginContainer.new()
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.add_theme_constant_override("margin_top", 14)
	top_right.add_theme_constant_override("margin_right", 18)
	canvas.add_child(top_right)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	top_right.add_child(hbox)

	_bench_hud_btn = Button.new()
	_bench_hud_btn.text = "⚗ Abrir Bancada [B]"
	_bench_hud_btn.custom_minimum_size = Vector2(165, 40)
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color(0.12, 0.1, 0.18, 0.92)
	btn_style.set_corner_radius_all(8)
	btn_style.set_border_width_all(2)
	btn_style.border_color = Color(0.95, 0.82, 0.38)
	_bench_hud_btn.add_theme_stylebox_override("normal", btn_style)
	var btn_hover := btn_style.duplicate() as StyleBoxFlat
	btn_hover.bg_color = Color(0.25, 0.2, 0.32, 0.95)
	_bench_hud_btn.add_theme_stylebox_override("hover", btn_hover)
	_bench_hud_btn.add_theme_font_size_override("font_size", 14)
	_bench_hud_btn.add_theme_color_override("font_color", Color(0.95, 0.82, 0.38))
	_bench_hud_btn.pressed.connect(_toggle_bench)
	hbox.add_child(_bench_hud_btn)

	# Painel de resumo de elementos no canto superior esquerdo (abaixo do info label)
	var top_left := MarginContainer.new()
	top_left.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top_left.position = Vector2(16, 86)
	canvas.add_child(top_left)

	var inv_panel := PanelContainer.new()
	var inv_style := StyleBoxFlat.new()
	inv_style.bg_color = Color(0.08, 0.07, 0.12, 0.8)
	inv_style.set_corner_radius_all(8)
	inv_panel.add_theme_stylebox_override("panel", inv_style)
	top_left.add_child(inv_panel)

	var inv_margin := MarginContainer.new()
	inv_margin.add_theme_constant_override("margin_left", 12)
	inv_margin.add_theme_constant_override("margin_right", 12)
	inv_margin.add_theme_constant_override("margin_top", 8)
	inv_margin.add_theme_constant_override("margin_bottom", 8)
	inv_panel.add_child(inv_margin)

	_inventory_hud_label = Label.new()
	_inventory_hud_label.add_theme_font_size_override("font_size", 13)
	inv_margin.add_child(_inventory_hud_label)

	# Infraestrutura única compartilhada na HUD para diálogos no mapa e janelas informativas (Decisão 003)
	dialogue_controller = DialogueController.new()
	dialogue_controller.name = "WorldDialogueController"
	dialogue_controller.anchor_mode = DialogueController.AnchorMode.WORLD_NODE
	dialogue_controller.hide_bubble_on_finish = true
	dialogue_controller.dialogue_started.connect(_refresh_player_input_lock)
	dialogue_controller.dialogue_finished.connect(_refresh_player_input_lock)
	canvas.add_child(dialogue_controller)

	info_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	info_modal.name = "WorldInfoModal"
	info_modal.preset = UITheme.WindowPreset.PARCHMENT_INFO
	info_modal.opened.connect(_refresh_player_input_lock)
	info_modal.closed.connect(_refresh_player_input_lock)
	canvas.add_child(info_modal)

	GameState.inventory_changed.connect(_update_inventory_hud)
	_update_inventory_hud()


func _create_bench() -> void:
	var bench_scene := load("res://scenes/bench/bench_view.tscn") as PackedScene
	bench_view = bench_scene.instantiate() as BenchView
	bench_view.visible = false
	bench_view.closed.connect(_on_bench_closed)
	add_child(bench_view)


func _unhandled_input(event: InputEvent) -> void:
	if _demo_ended:
		return
	if (dialogue_controller and dialogue_controller.is_active()) or (info_modal and info_modal.is_open()):
		return
	if event.is_action_pressed("toggle_bench") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B):
		_toggle_bench()
		get_viewport().set_input_as_handled()


## Inicia um diálogo no mapa ancorado a um Node2D (NPC ou objeto interativo)
func start_world_dialogue(lines: Array[Dictionary], target_node: Node2D = null) -> void:
	if not dialogue_controller or _demo_ended:
		return
	dialogue_controller.start_dialogue(lines, target_node)


## Abre uma janela informativa compartilhada na HUD usando BaseModal
func show_world_info(config: Dictionary) -> void:
	if not info_modal or _demo_ended:
		return
	info_modal.show_info(config)


func _connect_cave_entrance() -> void:
	for node: Node in get_tree().get_nodes_in_group("cave_entrance"):
		var cave := node as CaveEntrance
		if cave and not cave.player_entered.is_connected(_on_cave_entered):
			cave.player_entered.connect(_on_cave_entered)


func _on_cave_entered() -> void:
	if _demo_ended:
		return
	_demo_ended = true
	if dialogue_controller and dialogue_controller.is_active():
		dialogue_controller.stop_dialogue(true)
	if info_modal and info_modal.is_open():
		info_modal.close_modal(true)
	if bench_view and bench_view.visible:
		bench_view.close_bench()
	_refresh_player_input_lock()
	if player:
		var step_in := create_tween()
		step_in.set_parallel(true)
		step_in.tween_property(player, "position:y", player.position.y - 16.0, 0.45).set_trans(Tween.TRANS_SINE)
		step_in.tween_property(player, "modulate:a", 0.0, 0.45).set_trans(Tween.TRANS_SINE)
		await step_in.finished
	add_child(DemoEndingOverlay.new())


func _toggle_bench() -> void:
	if bench_view.visible:
		bench_view.close_bench()
	else:
		_open_bench()


func _open_bench() -> void:
	bench_view.open_bench()
	_refresh_player_input_lock()


func _on_bench_closed() -> void:
	_refresh_player_input_lock()


func _refresh_player_input_lock() -> void:
	if not player:
		return
	var blocked: bool = _demo_ended \
		or (debug_camera != null and debug_camera.free_mode) \
		or (bench_view != null and bench_view.visible) \
		or (dialogue_controller != null and dialogue_controller.is_active()) \
		or (info_modal != null and info_modal.is_open())
	player.input_enabled = not blocked
	if blocked:
		player.velocity = Vector2.ZERO


func _update_inventory_hud() -> void:
	if not _inventory_hud_label:
		return
	var text: String = "Elementos: "
	var items: PackedStringArray = []
	for id: String in ["H", "O", "Na", "Cl", "C"]:
		items.append("%s: %d" % [id, GameState.get_count(id)])
	text += " | ".join(items)
	var compounds: PackedStringArray = []
	if GameState.is_discovered("H2O"):
		compounds.append("💧 H₂O: %d" % GameState.get_count("H2O"))
	if GameState.is_discovered("NaCl"):
		compounds.append("🧂 NaCl: %d" % GameState.get_count("NaCl"))
	if GameState.is_discovered("CO2"):
		compounds.append("💨 CO₂: %d" % GameState.get_count("CO2"))
	if not compounds.is_empty():
		text += " | " + " | ".join(compounds)
	_inventory_hud_label.text = text

	if _bench_hud_btn:
		if _has_craftable_recipe():
			_bench_hud_btn.text = "⚗ Bancada Pronta! [B]"
		else:
			_bench_hud_btn.text = "⚗ Abrir Bancada [B]"


func _has_craftable_recipe() -> bool:
	return (GameState.get_count("H") >= 2 and GameState.get_count("O") >= 1) \
		or (GameState.get_count("Na") >= 1 and GameState.get_count("Cl") >= 1) \
		or (GameState.get_count("C") >= 1 and GameState.get_count("O") >= 2)
