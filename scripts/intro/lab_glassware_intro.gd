class_name LabGlasswareIntro
extends Control

## Terceira Tela: Aula Prática sobre Vidrarias de Laboratório (Decisão 004).
## Atividade interativa de Drag & Drop das 5 vidrarias sobre a bancada escolar,
## integrada a uma instância única reutilizável de BaseModal com preset LAB_CLEAN.

const NEXT_SCENE: String = "res://scenes/intro/lab_equipment_intro.tscn"
const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")

const LAB_BG: Texture2D = preload("res://assets/sprites/intro/lab_glassware/lab_glassware_bg.png")

const SPRITE_WASH_BOTTLE: Texture2D = preload("res://assets/sprites/intro/lab_glassware/wash_bottle.png")
const SPRITE_ERLENMEYER: Texture2D = preload("res://assets/sprites/intro/lab_glassware/erlenmeyer.png")
const SPRITE_FLAT_BOTTOM_FLASK: Texture2D = preload("res://assets/sprites/intro/lab_glassware/flat_bottom_flask.png")
const SPRITE_TEST_TUBE: Texture2D = preload("res://assets/sprites/intro/lab_glassware/test_tube.png")
const SPRITE_BEAKER: Texture2D = preload("res://assets/sprites/intro/lab_glassware/beaker.png")

const PHOTO_WASH_BOTTLE: Texture2D = preload("res://assets/sprites/intro/lab_glassware/photo_wash_bottle.png")
const PHOTO_ERLENMEYER: Texture2D = preload("res://assets/sprites/intro/lab_glassware/photo_erlenmeyer.png")
const PHOTO_FLAT_BOTTOM_FLASK: Texture2D = preload("res://assets/sprites/intro/lab_glassware/photo_flat_bottom_flask.png")
const PHOTO_TEST_TUBE: Texture2D = preload("res://assets/sprites/intro/lab_glassware/photo_test_tube.png")
const PHOTO_BEAKER: Texture2D = preload("res://assets/sprites/intro/lab_glassware/photo_beaker.png")

const DEFAULT_INSTRUCTION: String = "Arraste e solte cada vidraria sobre seu nome correspondente e descubra um pouco mais sobre sua função no laboratório!"
const COMPLETED_INSTRUCTION: String = "Parabéns! Você identificou todas as vidrarias. Clique em qualquer item para revisar ou em Próximo para avançar!"

const TOTAL_ITEMS: int = 5
const CLICK_DRAG_THRESHOLD: float = 6.0

# Paleta visual da cena (Decisões 001, 002, 003 e 004)
const COLOR_INK_DARK := Color("#141020")
const COLOR_BANNER_BG := Color("#FFFFFF")
const COLOR_BANNER_WARN_BG := Color("#FFF7ED")
const COLOR_BANNER_WARN_BORDER := Color("#EA580C")

const COLOR_NEXT_LOCKED_BG := Color("#CBD5E1")
const COLOR_NEXT_LOCKED_BORDER := Color("#64748B")
const COLOR_NEXT_LOCKED_TEXT := Color("#475569")

const COLOR_NEXT_NORMAL_BG := Color("#98F5FF")
const COLOR_NEXT_HOVER_BG := Color("#C9FBFF")

## Catálogo pedagógico padronizado das 5 vidrarias (Decisão 004 — Seção 2.5)
const GLASSWARE_CATALOG: Dictionary = {
	"test_tube": {
		"title": "Tubo de ensaio",
		"sprite": SPRITE_TEST_TUBE,
		"photo": PHOTO_TEST_TUBE,
		"description": "O [b]tubo de ensaio[/b] é um pequeno recipiente cilíndrico (em formato de dedo), geralmente feito de vidro resistente ou plástico, com o fundo arredondado e a parte de cima aberta. Ele funciona como o \"copo de testes\" do cientista.",
		"uses": [
			"Fazer reações em pequena escala.",
			"Aquecer substâncias.",
			"Guardar e comparar amostras.",
		],
	},
	"erlenmeyer": {
		"title": "Erlenmeyer",
		"sprite": SPRITE_ERLENMEYER,
		"photo": PHOTO_ERLENMEYER,
		"description": "O [b]frasco Erlenmeyer[/b] é uma vidraria de laboratório com fundo plano, corpo em formato de cone (largo embaixo e fino em cima) e um gargalo estreito. Ele foi inventado pelo químico alemão Emil Erlenmeyer e é um dos símbolos mais clássicos da química.",
		"uses": [
			"Misturar líquidos sem derramar.",
			"Aquecer soluções com menos evaporação.",
			"Fazer titulações.",
		],
	},
	"beaker": {
		"title": "Béquer",
		"sprite": SPRITE_BEAKER,
		"photo": PHOTO_BEAKER,
		"description": "O [b]béquer[/b] é um recipiente cilíndrico com fundo plano, boca larga e um pequeno bico na borda superior para facilitar o despejo de líquidos. É o \"copo\" mais versátil e utilizado no dia a dia de um laboratório de química.",
		"uses": [
			"Preparar e dissolver misturas com facilidade.",
			"Aquecer líquidos em chapas ou no bico de Bunsen.",
			"Transferir e medir volumes aproximados de substâncias.",
		],
	},
	"flat_bottom_flask": {
		"title": "Balão de fundo chato",
		"sprite": SPRITE_FLAT_BOTTOM_FLASK,
		"photo": PHOTO_FLAT_BOTTOM_FLASK,
		"description": "O [b]balão de fundo chato[/b] é uma vidraria de laboratório com corpo esférico, gargalo longo e base plana, o que permite que ele fique em pé sozinho na bancada. Ele combina a boa distribuição do calor de um balão com a estabilidade de um frasco comum.",
		"uses": [
			"Aquecer e ferver líquidos de forma uniforme.",
			"Armazenar soluções e preparar misturas.",
			"Realizar destilações e reações químicas.",
		],
	},
	"wash_bottle": {
		"title": "Pisseta com água destilada",
		"sprite": SPRITE_WASH_BOTTLE,
		"photo": PHOTO_WASH_BOTTLE,
		"description": "A [b]pisseta[/b] é um frasco de plástico flexível com tampa de rosca e um bico fino e curvo. Ao apertar o corpo do frasco, ela libera um jato preciso de água destilada, sendo um item indispensável na bancada de química.",
		"uses": [
			"Enxaguar e lavar vidrarias após os experimentos.",
			"Completar o volume de soluções com precisão.",
			"Remover resíduos sólidos de recipientes e filtros.",
		],
	},
}

## Ordem das 5 vidrarias na bancada de apoio ao fundo (Esquerda → Direita — Seção 2.2)
const BACK_BENCH_ORIGINS: Array[Dictionary] = [
	{"id": "wash_bottle", "bottom_center": Vector2(108.0, 268.0)},
	{"id": "erlenmeyer", "bottom_center": Vector2(214.0, 261.0)},
	{"id": "flat_bottom_flask", "bottom_center": Vector2(320.0, 254.0)},
	{"id": "test_tube", "bottom_center": Vector2(446.0, 247.0)},
	{"id": "beaker", "bottom_center": Vector2(574.0, 240.0)},
]

## Ordem dos 5 rótulos / zonas de soltura na bancada central da frente (Esquerda → Direita — Seção 2.2)
const FRONT_BENCH_ZONES: Array[Dictionary] = [
	{
		"id": "test_tube",
		"label": "Tubo de ensaio",
		"center": Vector2(372.0, 358.0),
		"size": Vector2(128.0, 34.0),
	},
	{
		"id": "erlenmeyer",
		"label": "Erlenmeyer",
		"center": Vector2(498.0, 346.0),
		"size": Vector2(114.0, 34.0),
	},
	{
		"id": "beaker",
		"label": "Béquer",
		"center": Vector2(608.0, 335.0),
		"size": Vector2(88.0, 34.0),
	},
	{
		"id": "flat_bottom_flask",
		"label": "Balão de\nfundo chato",
		"center": Vector2(728.0, 323.0),
		"size": Vector2(138.0, 42.0),
	},
	{
		"id": "wash_bottle",
		"label": "Pisseta com\nágua destilada",
		"center": Vector2(880.0, 309.0),
		"size": Vector2(156.0, 42.0),
	},
]

var _ui_layer: Control
var _banner_panel: PanelContainer
var _instruction_label: Label
var _progress_badge: PanelContainer
var _progress_label: Label
var _next_btn: Button
var _fade_rect: ColorRect

var _info_modal: BaseModal
var _modal_photo_rect: TextureRect
var _modal_title_label: Label
var _modal_desc_label: RichTextLabel
var _modal_uses_label: RichTextLabel

# Estado das zonas de soltura e das vidrarias: { id: Dictionary }
var _drop_zones: Dictionary = {}
var _glassware_items: Dictionary = {}

# Cache local de StyleBoxFlat para evitar alocações repetidas durante arraste/feedback
var _banner_normal_style: StyleBoxFlat
var _banner_warn_style: StyleBoxFlat
var _badge_normal_style: StyleBoxFlat
var _badge_done_style: StyleBoxFlat
var _zone_normal_style: StyleBoxFlat
var _zone_highlight_style: StyleBoxFlat
var _zone_error_style: StyleBoxFlat
var _zone_done_style: StyleBoxFlat
var _next_locked_style: StyleBoxFlat
var _next_unlocked_normal_style: StyleBoxFlat
var _next_unlocked_hover_style: StyleBoxFlat

var _placed_count: int = 0
var _dragging_id: String = ""
var _drag_grab_offset: Vector2 = Vector2.ZERO
var _press_start_mouse: Vector2 = Vector2.ZERO
var _hovered_zone_id: String = ""
var _is_transitioning: bool = false
var _hint_reset_tween: Tween
var _next_shake_tween: Tween


func _ready() -> void:
	_init_styles()
	_build_ui()


func _init_styles() -> void:
	_banner_normal_style = StyleBoxFlat.new()
	_banner_normal_style.bg_color = COLOR_BANNER_BG
	_banner_normal_style.border_color = COLOR_INK_DARK
	_banner_normal_style.set_border_width_all(3)
	_banner_normal_style.set_corner_radius_all(12)
	_banner_normal_style.shadow_color = Color(0.08, 0.04, 0.16, 0.24)
	_banner_normal_style.shadow_size = 6
	_banner_normal_style.shadow_offset = Vector2(0, 3)

	_banner_warn_style = _banner_normal_style.duplicate() as StyleBoxFlat
	_banner_warn_style.bg_color = COLOR_BANNER_WARN_BG
	_banner_warn_style.border_color = COLOR_BANNER_WARN_BORDER

	_badge_normal_style = StyleBoxFlat.new()
	_badge_normal_style.bg_color = Color("#F3E8FF")
	_badge_normal_style.border_color = COLOR_INK_DARK
	_badge_normal_style.set_border_width_all(2)
	_badge_normal_style.set_corner_radius_all(10)
	_badge_normal_style.content_margin_left = 12
	_badge_normal_style.content_margin_right = 12
	_badge_normal_style.content_margin_top = 4
	_badge_normal_style.content_margin_bottom = 4

	_badge_done_style = _badge_normal_style.duplicate() as StyleBoxFlat
	_badge_done_style.bg_color = Color("#DCFCE7")
	_badge_done_style.border_color = Color("#15803D")

	_zone_normal_style = StyleBoxFlat.new()
	_zone_normal_style.bg_color = Color(1.0, 1.0, 1.0, 0.86)
	_zone_normal_style.border_color = Color(0.08, 0.06, 0.13, 0.65)
	_zone_normal_style.set_border_width_all(2)
	_zone_normal_style.set_corner_radius_all(8)
	_zone_normal_style.shadow_color = Color(0.06, 0.03, 0.12, 0.16)
	_zone_normal_style.shadow_size = 3
	_zone_normal_style.shadow_offset = Vector2(0, 2)

	_zone_highlight_style = _zone_normal_style.duplicate() as StyleBoxFlat
	_zone_highlight_style.bg_color = Color("#E0F7FA")
	_zone_highlight_style.border_color = Color("#0284C7")
	_zone_highlight_style.set_border_width_all(3)

	_zone_error_style = _zone_normal_style.duplicate() as StyleBoxFlat
	_zone_error_style.bg_color = Color("#FEE2E2")
	_zone_error_style.border_color = Color("#DC2626")
	_zone_error_style.set_border_width_all(3)

	_zone_done_style = _zone_normal_style.duplicate() as StyleBoxFlat
	_zone_done_style.bg_color = Color("#ECFDF5")
	_zone_done_style.border_color = Color("#16A34A")
	_zone_done_style.set_border_width_all(2)

	_next_locked_style = StyleBoxFlat.new()
	_next_locked_style.bg_color = COLOR_NEXT_LOCKED_BG
	_next_locked_style.border_color = COLOR_NEXT_LOCKED_BORDER
	_next_locked_style.set_border_width_all(3)
	_next_locked_style.set_corner_radius_all(24)
	_next_locked_style.anti_aliasing = true
	_next_locked_style.anti_aliasing_size = 1.0
	_next_locked_style.shadow_color = Color(0.08, 0.04, 0.16, 0.16)
	_next_locked_style.shadow_size = 4
	_next_locked_style.shadow_offset = Vector2(0, 2)

	_next_unlocked_normal_style = StyleBoxFlat.new()
	_next_unlocked_normal_style.bg_color = COLOR_NEXT_NORMAL_BG
	_next_unlocked_normal_style.border_color = COLOR_INK_DARK
	_next_unlocked_normal_style.set_border_width_all(3)
	_next_unlocked_normal_style.set_corner_radius_all(24)
	_next_unlocked_normal_style.anti_aliasing = true
	_next_unlocked_normal_style.anti_aliasing_size = 1.0
	_next_unlocked_normal_style.shadow_color = Color(0.08, 0.04, 0.16, 0.28)
	_next_unlocked_normal_style.shadow_size = 5
	_next_unlocked_normal_style.shadow_offset = Vector2(0, 3)

	_next_unlocked_hover_style = _next_unlocked_normal_style.duplicate() as StyleBoxFlat
	_next_unlocked_hover_style.bg_color = COLOR_NEXT_HOVER_BG
	_next_unlocked_hover_style.shadow_color = Color(0.25, 0.85, 0.95, 0.42)


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# 1. Cenário limpo do laboratório escolar em pixel art (1280x720)
	var bg := TextureRect.new()
	bg.name = "Background"
	bg.texture = LAB_BG
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(bg)

	# 2. Container proporcional centralizado 1280x720 (padrão das Decisões 001 e 002)
	var safe_frame := Control.new()
	safe_frame.name = "SafeFrame"
	safe_frame.custom_minimum_size = Vector2(1280, 720)
	safe_frame.size = Vector2(1280, 720)
	safe_frame.set_anchors_preset(Control.PRESET_CENTER)
	safe_frame.position = Vector2(-640, -360)
	safe_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe_frame)
	_ui_layer = safe_frame

	# 3. Faixa superior de instrução + indicador discreto de progresso (0/5 .. 5/5)
	_build_instruction_banner()

	# 4. Zonas de soltura / rótulos na bancada central da frente
	_build_drop_zones()

	# 5. Sprites interativos das 5 vidrarias na bancada de apoio ao fundo
	_build_glassware_items()

	# 6. Botão pílula "Próximo" (bloqueado até 5/5)
	_build_next_button()

	# 7. Instância única reutilizável do BaseModal (WindowPreset.LAB_CLEAN + botão circular ✕)
	_build_glassware_modal()

	# 8. Camada superior de fade para entrada e saída suaves
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeOverlay"
	_fade_rect.z_index = 100
	_fade_rect.color = Color(0, 0, 0, 1)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)

	var fade_in := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.28)


func _build_instruction_banner() -> void:
	var rect := Rect2(84, 18, 1112, 76)
	_banner_panel = PanelContainer.new()
	_banner_panel.name = "InstructionBanner"
	_banner_panel.position = rect.position
	_banner_panel.size = rect.size
	_banner_panel.custom_minimum_size = rect.size
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
	_ui_layer.add_child(_banner_panel)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	_banner_panel.add_child(margin)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 16)
	margin.add_child(hbox)

	_instruction_label = Label.new()
	_instruction_label.name = "InstructionLabel"
	_instruction_label.text = DEFAULT_INSTRUCTION
	_instruction_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_instruction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_instruction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_instruction_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_instruction_label.add_theme_font_size_override("font_size", 20)
	_instruction_label.add_theme_color_override("font_color", COLOR_INK_DARK)
	hbox.add_child(_instruction_label)

	_progress_badge = PanelContainer.new()
	_progress_badge.name = "ProgressBadge"
	_progress_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_badge.add_theme_stylebox_override("panel", _badge_normal_style)
	hbox.add_child(_progress_badge)

	_progress_label = Label.new()
	_progress_label.name = "ProgressLabel"
	_progress_label.text = "0/%d" % TOTAL_ITEMS
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_progress_label.add_theme_font_size_override("font_size", 20)
	_progress_label.add_theme_color_override("font_color", COLOR_INK_DARK)
	_progress_badge.add_child(_progress_label)


func _build_drop_zones() -> void:
	var zones_root := Control.new()
	zones_root.name = "DropZonesLayer"
	zones_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	zones_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(zones_root)

	for zone_cfg: Dictionary in FRONT_BENCH_ZONES:
		var zone_id: String = String(zone_cfg["id"])
		var label_text: String = String(zone_cfg["label"])
		var center: Vector2 = zone_cfg["center"] as Vector2
		var zone_size: Vector2 = zone_cfg["size"] as Vector2
		var base_pos: Vector2 = center - zone_size * 0.5

		var panel := PanelContainer.new()
		panel.name = "Zone_%s" % zone_id
		panel.position = base_pos
		panel.size = zone_size
		panel.custom_minimum_size = zone_size
		panel.pivot_offset = zone_size * 0.5
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		panel.add_theme_stylebox_override("panel", _zone_normal_style)
		panel.gui_input.connect(_on_zone_gui_input.bind(zone_id))
		zones_root.add_child(panel)

		var lbl := Label.new()
		lbl.name = "Label"
		lbl.text = label_text
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_override("font", UITheme.PIXEL_FONT)
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", COLOR_INK_DARK)
		lbl.add_theme_constant_override("line_spacing", -2)
		panel.add_child(lbl)

		# Área generosa de captura na bancada (abrange o rótulo e o espaço imediatamente acima dele)
		var hit_rect := Rect2(
			base_pos.x - 10.0,
			base_pos.y - 74.0,
			zone_size.x + 20.0,
			zone_size.y + 84.0
		)
		var snap_bottom_center := Vector2(center.x, base_pos.y - 2.0)

		_drop_zones[zone_id] = {
			"id": zone_id,
			"panel": panel,
			"label": lbl,
			"base_pos": base_pos,
			"center": center,
			"size": zone_size,
			"hit_rect": hit_rect,
			"snap_bottom_center": snap_bottom_center,
			"matched": false,
			"tween": null,
		}


func _build_glassware_items() -> void:
	var items_root := Control.new()
	items_root.name = "GlasswareLayer"
	items_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	items_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(items_root)

	for item_cfg: Dictionary in BACK_BENCH_ORIGINS:
		var item_id: String = String(item_cfg["id"])
		var bottom_center: Vector2 = item_cfg["bottom_center"] as Vector2
		var entry: Dictionary = GLASSWARE_CATALOG[item_id] as Dictionary
		var tex: Texture2D = entry["sprite"] as Texture2D
		var item_size: Vector2 = tex.get_size()
		var origin_pos := Vector2(
			roundf(bottom_center.x - item_size.x * 0.5),
			roundf(bottom_center.y - item_size.y)
		)

		var holder := Control.new()
		holder.name = "Glassware_%s" % item_id
		holder.position = origin_pos
		holder.size = item_size
		holder.custom_minimum_size = item_size
		holder.pivot_offset = item_size * 0.5
		holder.mouse_filter = Control.MOUSE_FILTER_STOP
		holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		holder.z_index = 1
		holder.tooltip_text = "Arraste até o nome correspondente na bancada"
		items_root.add_child(holder)

		var sprite_rect := TextureRect.new()
		sprite_rect.name = "Sprite"
		sprite_rect.texture = tex
		sprite_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(sprite_rect)

		holder.mouse_entered.connect(_on_item_mouse_entered.bind(item_id))
		holder.mouse_exited.connect(_on_item_mouse_exited.bind(item_id))
		holder.gui_input.connect(_on_item_gui_input.bind(item_id))

		_glassware_items[item_id] = {
			"id": item_id,
			"node": holder,
			"origin_pos": origin_pos,
			"size": item_size,
			"placed": false,
			"move_tween": null,
			"hover_tween": null,
		}


func _build_next_button() -> void:
	var rect := Rect2(1042, 594, 206, 48)
	_next_btn = Button.new()
	_next_btn.name = "NextButton"
	_next_btn.text = "Próximo"
	_next_btn.position = rect.position
	_next_btn.size = rect.size
	_next_btn.pivot_offset = rect.size * 0.5
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_btn.add_theme_font_size_override("font_size", 27)

	UITheme.apply_button_juiciness(_next_btn, 1.08, 0.95, Color.WHITE)
	_next_btn.pressed.connect(_on_next_pressed)
	_ui_layer.add_child(_next_btn)

	_apply_next_button_locked_visual()


func _build_glassware_modal() -> void:
	_info_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	_info_modal.name = "GlasswareInfoModal"
	_info_modal.preset = UITheme.WindowPreset.LAB_CLEAN
	_info_modal.show_close_button = true
	_info_modal.close_on_backdrop_click = true
	_info_modal.close_on_escape = true
	add_child(_info_modal)

	_info_modal.set_min_panel_size(Vector2(860, 450))
	_info_modal.set_content_margins(32, 28, 36, 28)
	_info_modal.set_header("", "", false)
	_info_modal.set_body_bbcode("")
	_info_modal.clear_actions()

	var palette: Dictionary = UITheme.get_preset_palette(UITheme.WindowPreset.LAB_CLEAN)
	var slot: VBoxContainer = _info_modal.get_content_slot()

	var columns := HBoxContainer.new()
	columns.name = "CardColumns"
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 30)
	slot.add_child(columns)

	# Coluna esquerda: moldura limpa em fundo branco com a foto realista da vidraria
	var photo_frame := PanelContainer.new()
	photo_frame.name = "PhotoFrame"
	photo_frame.custom_minimum_size = Vector2(340, 380)
	photo_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var photo_frame_style := StyleBoxFlat.new()
	photo_frame_style.bg_color = Color("#FFFFFF")
	photo_frame_style.border_color = Color("#F3F4F6")
	photo_frame_style.set_border_width_all(2)
	photo_frame_style.set_corner_radius_all(12)
	photo_frame.add_theme_stylebox_override("panel", photo_frame_style)
	columns.add_child(photo_frame)

	var photo_margin := MarginContainer.new()
	photo_margin.add_theme_constant_override("margin_left", 10)
	photo_margin.add_theme_constant_override("margin_right", 10)
	photo_margin.add_theme_constant_override("margin_top", 10)
	photo_margin.add_theme_constant_override("margin_bottom", 10)
	photo_frame.add_child(photo_margin)

	_modal_photo_rect = TextureRect.new()
	_modal_photo_rect.name = "PhotoTexture"
	_modal_photo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_modal_photo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_modal_photo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_modal_photo_rect.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_photo_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	photo_margin.add_child(_modal_photo_rect)

	# Coluna direita: Título + Descrição com negrito + "Para que serve?" + 3 marcadores (•)
	var text_col := VBoxContainer.new()
	text_col.name = "TextColumn"
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_col.add_theme_constant_override("separation", 14)
	columns.add_child(text_col)

	_modal_title_label = Label.new()
	_modal_title_label.name = "GlasswareTitle"
	_modal_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_title_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_modal_title_label.add_theme_font_size_override("font_size", 30)
	_modal_title_label.add_theme_color_override("font_color", palette["title"])
	text_col.add_child(_modal_title_label)

	_modal_desc_label = RichTextLabel.new()
	_modal_desc_label.name = "DescriptionLabel"
	_modal_desc_label.bbcode_enabled = true
	_modal_desc_label.fit_content = true
	_modal_desc_label.scroll_active = false
	_modal_desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_desc_label.add_theme_font_size_override("normal_font_size", 17)
	_modal_desc_label.add_theme_font_size_override("bold_font_size", 17)
	_modal_desc_label.add_theme_color_override("default_color", palette["body"])
	text_col.add_child(_modal_desc_label)

	var uses_header := Label.new()
	uses_header.name = "UsesSubtitle"
	uses_header.text = "Para que serve?"
	uses_header.add_theme_font_override("font", UITheme.PIXEL_FONT)
	uses_header.add_theme_font_size_override("font_size", 20)
	uses_header.add_theme_color_override("font_color", palette["subtitle"])
	text_col.add_child(uses_header)

	_modal_uses_label = RichTextLabel.new()
	_modal_uses_label.name = "UsesListLabel"
	_modal_uses_label.bbcode_enabled = true
	_modal_uses_label.fit_content = true
	_modal_uses_label.scroll_active = false
	_modal_uses_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_uses_label.add_theme_font_size_override("normal_font_size", 17)
	_modal_uses_label.add_theme_font_size_override("bold_font_size", 17)
	_modal_uses_label.add_theme_color_override("default_color", palette["body"])
	_modal_uses_label.add_theme_constant_override("line_separation", 5)
	text_col.add_child(_modal_uses_label)


func _on_item_mouse_entered(item_id: String) -> void:
	if not _dragging_id.is_empty() or (_info_modal and _info_modal.is_open()):
		return
	_animate_item_scale(item_id, Vector2(1.06, 1.06), 0.12)


func _on_item_mouse_exited(item_id: String) -> void:
	if _dragging_id == item_id:
		return
	_animate_item_scale(item_id, Vector2.ONE, 0.12)


func _on_item_gui_input(event: InputEvent, item_id: String) -> void:
	if _is_transitioning or (_info_modal and _info_modal.is_open()):
		return

	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var is_placed: bool = bool(item["placed"])

	if is_placed:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			node.accept_event()
			_open_glassware_modal(item_id)
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if not _dragging_id.is_empty() and _dragging_id != item_id:
				return
			node.accept_event()
			_start_drag(item_id, mb.position)
		elif _dragging_id == item_id:
			node.accept_event()
			_finish_drag(item_id)
	elif event is InputEventMouseMotion and _dragging_id == item_id:
		node.accept_event()
		_update_drag_position(item_id)


func _on_zone_gui_input(event: InputEvent, zone_id: String) -> void:
	if _is_transitioning or not _dragging_id.is_empty() or (_info_modal and _info_modal.is_open()):
		return
	var zone: Dictionary = _drop_zones[zone_id] as Dictionary
	if bool(zone["matched"]) and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var panel: PanelContainer = zone["panel"] as PanelContainer
		panel.accept_event()
		_open_glassware_modal(zone_id)


func _start_drag(item_id: String, local_offset: Vector2) -> void:
	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var node: Control = item["node"] as Control

	_kill_item_move_tween(item)
	_dragging_id = item_id
	_drag_grab_offset = local_offset
	_press_start_mouse = _ui_layer.get_local_mouse_position()

	node.z_index = 15
	node.move_to_front()
	_animate_item_scale(item_id, Vector2(1.08, 1.08), 0.10)
	_update_drag_position(item_id)


func _update_drag_position(item_id: String) -> void:
	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var item_size: Vector2 = item["size"] as Vector2
	var mouse_in_layer: Vector2 = _ui_layer.get_local_mouse_position()

	var target_pos: Vector2 = mouse_in_layer - _drag_grab_offset
	target_pos.x = clampf(target_pos.x, 8.0, 1280.0 - item_size.x - 8.0)
	target_pos.y = clampf(target_pos.y, 16.0, 720.0 - item_size.y - 8.0)
	node.position = target_pos

	var drop_probe := Vector2(target_pos.x + item_size.x * 0.5, target_pos.y + item_size.y * 0.85)
	var candidate_zone: String = _find_drop_zone_at(mouse_in_layer, drop_probe)
	_set_hovered_zone(candidate_zone)


func _finish_drag(item_id: String) -> void:
	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var item_size: Vector2 = item["size"] as Vector2
	var mouse_in_layer: Vector2 = _ui_layer.get_local_mouse_position()
	var drop_probe := Vector2(node.position.x + item_size.x * 0.5, node.position.y + item_size.y * 0.85)

	var target_zone_id: String = _find_drop_zone_at(mouse_in_layer, drop_probe)
	_set_hovered_zone("")
	_dragging_id = ""

	if target_zone_id == item_id:
		_handle_correct_drop(item_id)
	elif not target_zone_id.is_empty():
		_handle_wrong_drop(item_id, target_zone_id)
	else:
		_return_item_to_origin(item_id, 0.25)


func _find_drop_zone_at(pointer_pos: Vector2, base_probe_pos: Vector2) -> String:
	var best_id: String = ""
	var best_dist: float = INF

	for zone_id: String in _drop_zones.keys():
		var zone: Dictionary = _drop_zones[zone_id] as Dictionary
		if bool(zone["matched"]):
			continue
		var hit_rect: Rect2 = zone["hit_rect"] as Rect2
		if hit_rect.has_point(pointer_pos) or hit_rect.has_point(base_probe_pos):
			var center: Vector2 = zone["center"] as Vector2
			var dist: float = absf(pointer_pos.x - center.x)
			if dist < best_dist:
				best_dist = dist
				best_id = zone_id

	return best_id


func _set_hovered_zone(zone_id: String) -> void:
	if _hovered_zone_id == zone_id:
		return

	if not _hovered_zone_id.is_empty() and _drop_zones.has(_hovered_zone_id):
		var prev_zone: Dictionary = _drop_zones[_hovered_zone_id] as Dictionary
		if not bool(prev_zone["matched"]):
			var prev_panel: PanelContainer = prev_zone["panel"] as PanelContainer
			prev_panel.add_theme_stylebox_override("panel", _zone_normal_style)

	_hovered_zone_id = zone_id

	if not _hovered_zone_id.is_empty() and _drop_zones.has(_hovered_zone_id):
		var next_zone: Dictionary = _drop_zones[_hovered_zone_id] as Dictionary
		if not bool(next_zone["matched"]):
			var next_panel: PanelContainer = next_zone["panel"] as PanelContainer
			next_panel.add_theme_stylebox_override("panel", _zone_highlight_style)


func _handle_correct_drop(item_id: String) -> void:
	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var zone: Dictionary = _drop_zones[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var item_size: Vector2 = item["size"] as Vector2
	var snap_bottom: Vector2 = zone["snap_bottom_center"] as Vector2
	var snap_pos := Vector2(
		roundf(snap_bottom.x - item_size.x * 0.5),
		roundf(snap_bottom.y - item_size.y)
	)

	item["placed"] = true
	zone["matched"] = true

	var zone_panel: PanelContainer = zone["panel"] as PanelContainer
	zone_panel.add_theme_stylebox_override("panel", _zone_done_style)
	zone_panel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	zone_panel.tooltip_text = "Clique para rever a ficha desta vidraria"
	node.tooltip_text = "Clique para rever a ficha desta vidraria"

	_kill_item_move_tween(item)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "position", snap_pos, 0.22)
	tw.tween_property(node, "scale", Vector2.ONE, 0.20)
	tw.chain().tween_callback(func() -> void: node.z_index = 2)
	item["move_tween"] = tw

	_placed_count += 1
	_update_progress_ui()

	# Abre imediatamente a ficha explicativa com foto realista
	_open_glassware_modal(item_id)


func _handle_wrong_drop(item_id: String, wrong_zone_id: String) -> void:
	_shake_and_flash_zone(wrong_zone_id)
	_return_item_to_origin(item_id, 0.28)


func _return_item_to_origin(item_id: String, duration: float) -> void:
	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var origin_pos: Vector2 = item["origin_pos"] as Vector2

	_kill_item_move_tween(item)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "position", origin_pos, duration)
	tw.tween_property(node, "scale", Vector2.ONE, 0.16)
	tw.chain().tween_callback(func() -> void: node.z_index = 1)
	item["move_tween"] = tw


func _shake_and_flash_zone(zone_id: String) -> void:
	var zone: Dictionary = _drop_zones[zone_id] as Dictionary
	var panel: PanelContainer = zone["panel"] as PanelContainer
	var base_pos: Vector2 = zone["base_pos"] as Vector2

	var old_tw: Tween = zone["tween"] as Tween
	if old_tw and old_tw.is_valid():
		old_tw.kill()

	panel.position = base_pos
	panel.add_theme_stylebox_override("panel", _zone_error_style)

	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(panel, "position:x", base_pos.x - 7.0, 0.05)
	tw.tween_property(panel, "position:x", base_pos.x + 7.0, 0.06)
	tw.tween_property(panel, "position:x", base_pos.x - 4.0, 0.05)
	tw.tween_property(panel, "position:x", base_pos.x + 3.0, 0.04)
	tw.tween_property(panel, "position:x", base_pos.x, 0.05)
	tw.tween_callback(func() -> void:
		if not bool(zone["matched"]):
			panel.add_theme_stylebox_override("panel", _zone_normal_style)
	)
	zone["tween"] = tw


func _update_progress_ui() -> void:
	_progress_label.text = "%d/%d" % [_placed_count, TOTAL_ITEMS]
	_progress_badge.pivot_offset = _progress_badge.size * 0.5

	var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(_progress_badge, "scale", Vector2(1.14, 1.14), 0.11)
	pop.tween_property(_progress_badge, "scale", Vector2.ONE, 0.14)

	if _placed_count >= TOTAL_ITEMS:
		if _hint_reset_tween and _hint_reset_tween.is_valid():
			_hint_reset_tween.kill()
		_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
		_progress_badge.add_theme_stylebox_override("panel", _badge_done_style)
		_instruction_label.text = COMPLETED_INSTRUCTION
		_unlock_next_button()


func _apply_next_button_locked_visual() -> void:
	_next_btn.tooltip_text = "Posicione todas as 5 vidrarias para liberar o avanço"
	_next_btn.modulate = Color(1.0, 1.0, 1.0, 0.82)
	_next_btn.add_theme_color_override("font_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_stylebox_override("normal", _next_locked_style)
	_next_btn.add_theme_stylebox_override("hover", _next_locked_style)
	_next_btn.add_theme_stylebox_override("pressed", _next_locked_style)
	_next_btn.add_theme_stylebox_override("focus", _next_locked_style)


func _unlock_next_button() -> void:
	_next_btn.tooltip_text = "Avançar para a próxima etapa"
	_next_btn.modulate = Color.WHITE
	_next_btn.add_theme_color_override("font_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_INK_DARK)
	_next_btn.add_theme_stylebox_override("normal", _next_unlocked_normal_style)
	_next_btn.add_theme_stylebox_override("hover", _next_unlocked_hover_style)
	_next_btn.add_theme_stylebox_override("pressed", _next_unlocked_hover_style)
	_next_btn.add_theme_stylebox_override("focus", _next_unlocked_normal_style)

	_next_btn.pivot_offset = _next_btn.size * 0.5
	var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(_next_btn, "scale", Vector2(1.14, 1.14), 0.14)
	pop.tween_property(_next_btn, "scale", Vector2.ONE, 0.16)


func _open_glassware_modal(item_id: String) -> void:
	if not GLASSWARE_CATALOG.has(item_id):
		return

	var data: Dictionary = GLASSWARE_CATALOG[item_id] as Dictionary
	_modal_photo_rect.texture = data["photo"] as Texture2D
	_modal_title_label.text = String(data["title"])
	_modal_desc_label.text = String(data["description"])

	var uses: Array = data["uses"] as Array
	var bullet_lines := PackedStringArray()
	for use_line: Variant in uses:
		bullet_lines.append("• %s" % String(use_line))
	_modal_uses_label.text = "\n".join(bullet_lines)

	_info_modal.open_modal(true)


func _on_next_pressed() -> void:
	if _is_transitioning or (_info_modal and _info_modal.is_open()):
		return

	if _placed_count < TOTAL_ITEMS:
		_feedback_locked_next_button()
		return

	_transition_to_next_scene()


func _feedback_locked_next_button() -> void:
	var base_x: float = 1042.0
	if _next_shake_tween and _next_shake_tween.is_valid():
		_next_shake_tween.kill()
	_next_btn.position.x = base_x

	_next_shake_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x - 7.0, 0.05)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x + 7.0, 0.06)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x - 4.0, 0.05)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x, 0.05)

	var remaining: int = TOTAL_ITEMS - _placed_count
	if remaining == 1:
		_instruction_label.text = "Ainda falta posicionar 1 vidraria sobre o seu nome correspondente antes de avançar!"
	else:
		_instruction_label.text = "Ainda faltam posicionar %d vidrarias sobre seus nomes correspondentes antes de avançar!" % remaining

	_banner_panel.add_theme_stylebox_override("panel", _banner_warn_style)
	if _hint_reset_tween and _hint_reset_tween.is_valid():
		_hint_reset_tween.kill()

	_hint_reset_tween = create_tween()
	_hint_reset_tween.tween_interval(2.6)
	_hint_reset_tween.tween_callback(func() -> void:
		if _placed_count < TOTAL_ITEMS:
			_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
			_instruction_label.text = DEFAULT_INSTRUCTION
	)


func _transition_to_next_scene() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.35)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(NEXT_SCENE))


func _animate_item_scale(item_id: String, target_scale: Vector2, duration: float) -> void:
	var item: Dictionary = _glassware_items[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var old_tw: Tween = item["hover_tween"] as Tween
	if old_tw and old_tw.is_valid():
		old_tw.kill()

	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", target_scale, duration)
	item["hover_tween"] = tw


func _kill_item_move_tween(item: Dictionary) -> void:
	var old_tw: Tween = item["move_tween"] as Tween
	if old_tw and old_tw.is_valid():
		old_tw.kill()
	item["move_tween"] = null
