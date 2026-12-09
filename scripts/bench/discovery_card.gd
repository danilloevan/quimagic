class_name DiscoveryCard
extends Control

## Modal de celebração e revelação de nova carta/composto químico sintetizado.
## Composto sobre BaseModal (preset GOLDEN_DISCOVERY) mantendo a API pública display() e sinal closed.

signal closed

const ChemistryDB = preload("res://scripts/core/chemistry_db.gd")
const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")
const PANEL_WIDTH: float = 460.0
const PANEL_HEIGHT: float = 540.0
const EDGE_MARGIN: float = 16.0

var _modal: BaseModal
var _scroll: ScrollContainer
var _formula_label: Label
var _name_label: Label
var _equation_label: Label
var _lesson_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	resized.connect(_update_panel_size)
	_update_panel_size()
	hide()


func _build_ui() -> void:
	_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	_modal.name = "DiscoveryModal"
	_modal.preset = UITheme.WindowPreset.GOLDEN_DISCOVERY
	_modal.closed.connect(_on_modal_closed)
	add_child(_modal)

	_modal.set_title_font_size(18)
	_modal.set_header("✦ NOVA CARTA QUÍMICA! ✦")
	_modal.set_body_bbcode("")

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_modal.get_content_slot().add_child(_scroll)

	var slot := VBoxContainer.new()
	slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slot.add_theme_constant_override("separation", 12)
	_scroll.add_child(slot)

	# Orbe com fórmula
	var orb_center := CenterContainer.new()
	orb_center.custom_minimum_size = Vector2(0, 140)
	slot.add_child(orb_center)

	var orb := Panel.new()
	orb.custom_minimum_size = Vector2(120, 120)
	var orb_style := StyleBoxFlat.new()
	orb_style.bg_color = Color(0.18, 0.35, 0.65, 0.95)
	orb_style.set_corner_radius_all(60)
	orb_style.set_border_width_all(4)
	orb_style.border_color = Color.WHITE
	orb_style.shadow_color = Color(0.25, 0.65, 1.0, 0.6)
	orb_style.shadow_size = 22
	orb.add_theme_stylebox_override("panel", orb_style)
	orb_center.add_child(orb)

	_formula_label = Label.new()
	_formula_label.text = "H₂O"
	_formula_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_formula_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_formula_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_formula_label.add_theme_font_size_override("font_size", 42)
	_formula_label.add_theme_color_override("font_color", Color.WHITE)
	_formula_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_formula_label.add_theme_constant_override("outline_size", 8)
	orb.add_child(_formula_label)
	_formula_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_name_label = Label.new()
	_name_label.text = "Água (Solvente Universal)"
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_name_label.add_theme_font_size_override("font_size", 22)
	_name_label.add_theme_color_override("font_color", Color.WHITE)
	slot.add_child(_name_label)

	# Equação
	var eq_panel := PanelContainer.new()
	var eq_style := StyleBoxFlat.new()
	eq_style.bg_color = Color(0.12, 0.1, 0.18, 0.85)
	eq_style.set_corner_radius_all(8)
	eq_style.set_border_width_all(1)
	eq_style.border_color = Color(0.4, 0.4, 0.5, 0.5)
	eq_panel.add_theme_stylebox_override("panel", eq_style)
	slot.add_child(eq_panel)

	var eq_margin := MarginContainer.new()
	eq_margin.add_theme_constant_override("margin_left", 12)
	eq_margin.add_theme_constant_override("margin_right", 12)
	eq_margin.add_theme_constant_override("margin_top", 8)
	eq_margin.add_theme_constant_override("margin_bottom", 8)
	eq_panel.add_child(eq_margin)

	_equation_label = Label.new()
	_equation_label.text = "2 H + O → H₂O"
	_equation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_equation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_equation_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_equation_label.add_theme_font_size_override("font_size", 16)
	_equation_label.add_theme_color_override("font_color", Color(0.65, 0.88, 1.0))
	eq_margin.add_child(_equation_label)

	# Lição didática
	_lesson_label = Label.new()
	_lesson_label.text = "Dois hidrogênios para cada oxigênio! A água é o solvente universal."
	_lesson_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lesson_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lesson_label.add_theme_font_size_override("font_size", 14)
	_lesson_label.add_theme_color_override("font_color", Color("#EBE6F5"))
	slot.add_child(_lesson_label)

	_modal.add_action("Guardar no Grimório", Callable(), true, Vector2(220, 44), 16)


func _update_panel_size() -> void:
	var width: float = minf(PANEL_WIDTH, size.x - 2.0 * EDGE_MARGIN)
	var height: float = minf(PANEL_HEIGHT, size.y - 2.0 * EDGE_MARGIN)
	_modal.set_min_panel_size(Vector2(maxf(0.0, width), maxf(0.0, height)))


## Preenche os dados da carta química descoberta e exibe o modal
func display(product_id: String, recipe: Dictionary) -> void:
	var sub: Dictionary = ChemistryDB.get_substance(product_id)
	_formula_label.text = String(sub.get("formula", product_id))
	_name_label.text = String(sub.get("name", product_id))
	_equation_label.text = String(recipe.get("equation", ""))
	_lesson_label.text = String(recipe.get("lesson", sub.get("info", "")))
	show()
	_scroll.scroll_vertical = 0
	_modal.open_modal(true, true)


func _on_modal_closed() -> void:
	hide()
	closed.emit()
