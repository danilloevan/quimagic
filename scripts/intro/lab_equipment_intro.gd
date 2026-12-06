class_name LabEquipmentIntro
extends Control

## Quarta Tela: Hidra no Laboratório — Equipamentos, EPIs e Reagentes (Decisão 005).
## Atividade interativa Point & Click dos 8 itens do laboratório (sem drag & drop),
## com monólogo da Hidra em SpeechBubble e ficha explicativa única no BaseModal (LAB_CLEAN).

const NEXT_SCENE: String = "res://scenes/intro/classroom_spill_intro.tscn"
const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")

const LAB_BG: Texture2D = preload("res://assets/sprites/intro/lab_equipment/lab_equipment_bg.png")
const HIDRA_HANDS_FG: Texture2D = preload("res://assets/sprites/intro/lab_equipment/hidra_hands_fg.png")

const SPRITE_LAB_COAT: Texture2D = preload("res://assets/sprites/intro/lab_equipment/lab_coat.png")
const SPRITE_REAGENTS: Texture2D = preload("res://assets/sprites/intro/lab_equipment/reagents.png")
const SPRITE_CRUCIBLE: Texture2D = preload("res://assets/sprites/intro/lab_equipment/crucible.png")
const SPRITE_ANALYTICAL_BALANCE: Texture2D = preload("res://assets/sprites/intro/lab_equipment/analytical_balance.png")
const SPRITE_PROTECTIVE_GLOVES: Texture2D = preload("res://assets/sprites/intro/lab_equipment/protective_gloves.png")
const SPRITE_AMMONIUM_DICHROMATE: Texture2D = preload("res://assets/sprites/intro/lab_equipment/ammonium_dichromate.png")
const SPRITE_BUNSEN_BURNER: Texture2D = preload("res://assets/sprites/intro/lab_equipment/bunsen_burner.png")
const SPRITE_SAFETY_GOGGLES: Texture2D = preload("res://assets/sprites/intro/lab_equipment/safety_goggles.png")

const PHOTO_LAB_COAT: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_lab_coat.png")
const PHOTO_REAGENTS: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_reagents.png")
const PHOTO_CRUCIBLE: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_crucible.png")
const PHOTO_ANALYTICAL_BALANCE: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_analytical_balance.png")
const PHOTO_PROTECTIVE_GLOVES: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_protective_gloves.png")
const PHOTO_AMMONIUM_DICHROMATE: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_ammonium_dichromate.png")
const PHOTO_BUNSEN_BURNER: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_bunsen_burner.png")
const PHOTO_SAFETY_GOGGLES: Texture2D = preload("res://assets/sprites/intro/lab_equipment/photo_safety_goggles.png")

const DEFAULT_INSTRUCTION: String = "Clique nos 8 itens do laboratório para conhecer sua função e os cuidados de segurança!"
const COMPLETED_INSTRUCTION: String = "Excelente! Revise qualquer item, clique na Hidra para reler ou avance em Próximo."

const TOTAL_ITEMS: int = 8
const DESIGN_SIZE := Vector2(1280.0, 720.0)

# Paleta visual da cena (Decisões 001, 002, 003, 004 e 005)
const COLOR_STAGE_BACKDROP := Color("#2B163B")
const COLOR_INK_DARK := Color("#141020")
const COLOR_BANNER_BG := Color("#FFFFFF")
const COLOR_BANNER_WARN_BG := Color("#FFF7ED")
const COLOR_BANNER_WARN_BORDER := Color("#EA580C")

const COLOR_NEXT_LOCKED_BG := Color("#CBD5E1")
const COLOR_NEXT_LOCKED_BORDER := Color("#64748B")
const COLOR_NEXT_LOCKED_TEXT := Color("#475569")

const COLOR_NEXT_NORMAL_BG := Color("#98F5FF")
const COLOR_NEXT_HOVER_BG := Color("#C9FBFF")

# Geometria da HUD posicionada nas áreas livres do enquadramento 1:1 da referência
const BANNER_RECT := Rect2(978, 12, 288, 114)
const NEXT_BUTTON_RECT := Rect2(30, 652, 212, 48)
const HIDRA_HANDS_FG_POS := Vector2(600, 312)
const SPATULA_HELPER_RECT := Rect2(674, 344, 120, 46)

# Geometria de referência (1280x720) para o monólogo da Hidra e clique de releitura
const HIDRA_CLICK_RECT := Rect2(664, 48, 336, 294)
const HIDRA_BUBBLE_RECT := Rect2(38, 126, 596, 232)
const HIDRA_TAIL_TARGET := Vector2(742.0, 272.0)

## Monólogo da Hidra em 3 balões sequenciais no SpeechBubble (Decisão 005 — Seção 2.2)
const HIDRA_MONOLOGUE_LINES: Array[Dictionary] = [
	{
		"speaker": "hidra",
		"rect": HIDRA_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Já faz um bom tempo que quero realizar esse experimento! Sei que a professora Miriam pediu para eu ficar apenas observando, mas minha curiosidade está falando mais alto.",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Preciso descobrir se aquele pó alaranjado consegue produzir uma chama laranja! Enquanto a professora está ocupada mostrando a outra estudante o teste de chama do cobre, que produz uma coloração azul-esverdeada, vou aproveitar para investigar essa substância.",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_BUBBLE_RECT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Só tem um probleminha... Esqueci de vir de calça comprida! Mas vou tomar cuidado para não deixar nada cair em mim. Afinal, sou monitora de Química, sei que preciso ter responsabilidade... Espero que a professora Miriam não perceba!",
	},
]

## Disposição pixel-perfect dos 8 itens clicáveis sobre o cenário 1:1 da referência
## (ordenados de trás para frente para prioridade natural de renderização e clique)
const EQUIPMENT_ITEMS: Array[Dictionary] = [
	{
		"id": "reagents",
		"pos": Vector2(278, 36),
		"z_index": 3,
		"hover_scale": 1.025,
		"badge_offset": Vector2(298, 56),
	},
	{
		"id": "analytical_balance",
		"pos": Vector2(430, 574),
		"z_index": 4,
		"hover_scale": 1.05,
		"badge_offset": Vector2(212, 8),
	},
	{
		"id": "bunsen_burner",
		"pos": Vector2(1062, 264),
		"z_index": 4,
		"hover_scale": 1.06,
		"badge_offset": Vector2(64, 34),
	},
	{
		"id": "lab_coat",
		"pos": Vector2(130, 218),
		"z_index": 5,
		"hover_scale": 1.05,
		"badge_offset": Vector2(142, 58),
	},
	{
		"id": "protective_gloves",
		"pos": Vector2(722, 612),
		"z_index": 5,
		"hover_scale": 1.06,
		"badge_offset": Vector2(108, 2),
	},
	{
		"id": "safety_goggles",
		"pos": Vector2(1120, 608),
		"z_index": 5,
		"hover_scale": 1.06,
		"badge_offset": Vector2(118, 4),
	},
	{
		"id": "ammonium_dichromate",
		"pos": Vector2(706, 392),
		"z_index": 5,
		"hover_scale": 1.05,
		"badge_offset": Vector2(104, 6),
	},
	{
		"id": "crucible",
		"pos": Vector2(508, 516),
		"z_index": 7,
		"hover_scale": 1.06,
		"badge_offset": Vector2(68, 2),
	},
]

## Catálogo pedagógico padronizado dos 8 itens (Decisão 005 — Seção 2.5)
const EQUIPMENT_CATALOG: Dictionary = {
	"lab_coat": {
		"title": "Jaleco",
		"sprite": SPRITE_LAB_COAT,
		"photo": PHOTO_LAB_COAT,
		"is_hazard": false,
		"description": "O [b]jaleco[/b] (ou avental de laboratório) é um Equipamento de Proteção Individual (EPI) de uso obrigatório, confeccionado em tecido resistente e de mangas longas, usado para [b]proteger o tronco, os braços e as roupas contra respingos químicos, pós e agentes biológicos[/b].",
		"uses": [
			"Proteger a pele e o vestuário contra respingos corrosivos.",
			"Reduzir o risco de queimaduras térmicas e químicas leves.",
			"Evitar levar contaminações do laboratório para outros ambientes.",
			"Permitir remoção rápida em caso de derramamento acidental.",
		],
	},
	"reagents": {
		"title": "Reagentes",
		"sprite": SPRITE_REAGENTS,
		"photo": PHOTO_REAGENTS,
		"is_hazard": false,
		"description": "Um [b]reagente químico[/b] é uma substância utilizada em um experimento para provocar, participar ou identificar uma reação química. Pense nele como um dos ingredientes de uma receita, mas, em vez de preparar uma comida, você está provocando uma transformação química.",
		"uses": [
			"Provocar reações químicas.",
			"Identificar substâncias.",
			"Observar transformações da matéria.",
			"Estudar propriedades químicas.",
		],
	},
	"crucible": {
		"title": "Cadinho",
		"sprite": SPRITE_CRUCIBLE,
		"photo": PHOTO_CRUCIBLE,
		"is_hazard": false,
		"description": "O [b]cadinho[/b] é um pequeno recipiente refratário, geralmente fabricado em porcelana, quartzo ou metal e em formato de copo ou tigela, projetado para suportar temperaturas extremamente altas em laboratórios e indústrias sem trincar.",
		"uses": [
			"Calcinação e aquecimento intenso de sólidos em altas temperaturas.",
			"Secagem e eliminação de umidade de amostras químicas.",
			"Fusão controlada de substâncias minerais ou metálicas.",
			"Determinação de cinzas e análises gravimétricas.",
		],
	},
	"analytical_balance": {
		"title": "Balança analítica",
		"sprite": SPRITE_ANALYTICAL_BALANCE,
		"photo": PHOTO_ANALYTICAL_BALANCE,
		"is_hazard": false,
		"description": "A [b]balança analítica[/b] é um instrumento de laboratório de altíssima precisão utilizado para medir a massa de sólidos e líquidos com exatidão, geralmente na faixa de miligramas ou submiligramas, sendo indispensável no preparo rigoroso de experimentos.",
		"uses": [
			"Medir massas de sólidos e líquidos com altíssima exatidão.",
			"Preparar soluções químicas com concentração precisa.",
			"Quantificar amostras antes e depois de reações químicas.",
			"Evitar erros de proporção e desperdício de reagentes.",
		],
	},
	"protective_gloves": {
		"title": "Luvas de proteção",
		"sprite": SPRITE_PROTECTIVE_GLOVES,
		"photo": PHOTO_PROTECTIVE_GLOVES,
		"is_hazard": false,
		"description": "As [b]luvas de proteção[/b] (ou luvas de procedimento e segurança) são Equipamentos de Proteção Individual (EPIs) usados para [b]proteger as mãos contra agentes químicos, biológicos, térmicos e mecânicos[/b], além de evitar a contaminação de amostras e equipamentos.",
		"uses": [
			"Barreira biológica.",
			"Proteção química.",
			"Proteção térmica e mecânica.",
			"Higiene e controle de pureza.",
		],
	},
	"ammonium_dichromate": {
		"title": "Dicromato de amônio",
		"formula": "(NH₄)₂Cr₂O₇",
		"sprite": SPRITE_AMMONIUM_DICHROMATE,
		"photo": PHOTO_AMMONIUM_DICHROMATE,
		"is_hazard": true,
		"properties": [
			"[b]Aparência:[/b] pó ou cristais de cor laranja intensa.",
			"[b]Comportamento:[/b] quando aquecido, sofre decomposição exotérmica.",
			"[b]Reação:[/b] libera gases e forma óxido de cromo (III), de cor verde.",
			"[b]Instabilidade:[/b] pode se decompor violentamente sob determinadas condições.",
			"[b]Perigo:[/b] é altamente tóxico, carcinogênico e oxidante.",
		],
		"warning": "⚠️ Não aqueça nem manipule sem estrutura laboratorial adequada.",
	},
	"bunsen_burner": {
		"title": "Bico de Bunsen",
		"sprite": SPRITE_BUNSEN_BURNER,
		"photo": PHOTO_BUNSEN_BURNER,
		"is_hazard": false,
		"description": "O [b]bico de Bunsen[/b] é um queimador a gás usado em laboratórios para aquecer soluções, esterilizar instrumentos e realizar combustões controladas. Ele mistura gás combustível (como GLP, propano, butano ou gás natural) com o ar da entrada inferior para gerar uma chama ajustável.",
		"uses": [
			"Aquecer substâncias.",
			"Esterilizar instrumentos.",
			"Realizar testes químicos.",
			"Moldar materiais.",
		],
	},
	"safety_goggles": {
		"title": "Óculos de segurança",
		"sprite": SPRITE_SAFETY_GOGGLES,
		"photo": PHOTO_SAFETY_GOGGLES,
		"is_hazard": false,
		"description": "Os [b]óculos de segurança[/b] são um Equipamento de Proteção Individual (EPI) obrigatório para proteger a região ocular contra respingos químicos, agentes biológicos, poeiras, radiação e impactos de partículas volantes.",
		"uses": [
			"Proteger contra respingos químicos.",
			"Proteger contra impactos e estilhaços.",
			"Barreira contra agentes biológicos.",
			"Proteger contra vapores, fumaça e radiação.",
		],
	},
}

var _ui_layer: Control
var _banner_panel: PanelContainer
var _instruction_label: Label
var _progress_badge: PanelContainer
var _progress_label: Label
var _next_btn: Button
var _dialogue_controller: DialogueController
var _fade_rect: ColorRect

var _info_modal: BaseModal
var _modal_photo_rect: TextureRect
var _modal_title_label: Label
var _modal_formula_badge: PanelContainer
var _modal_formula_label: Label
var _modal_desc_label: RichTextLabel
var _modal_uses_header: Label
var _modal_bullets_label: RichTextLabel
var _modal_warning_panel: PanelContainer
var _modal_warning_label: RichTextLabel

# Estado dos itens clicáveis: { id: Dictionary }
var _equipment_nodes: Dictionary = {}

# Cache local de StyleBoxFlat para manter custo mínimo de redesenho
var _banner_normal_style: StyleBoxFlat
var _banner_warn_style: StyleBoxFlat
var _badge_normal_style: StyleBoxFlat
var _badge_done_style: StyleBoxFlat
var _visited_badge_style: StyleBoxFlat
var _next_locked_style: StyleBoxFlat
var _next_unlocked_normal_style: StyleBoxFlat
var _next_unlocked_hover_style: StyleBoxFlat

var _visited_count: int = 0
var _is_transitioning: bool = false
var _hint_reset_tween: Tween
var _next_shake_tween: Tween


class EquipmentHotspot extends Control:
	var hit_bitmap: BitMap

	func _has_point(point: Vector2) -> bool:
		if point.x < 0.0 or point.y < 0.0 or point.x >= size.x or point.y >= size.y:
			return false
		if hit_bitmap == null:
			return true
		var px: int = clampi(int(point.x), 0, hit_bitmap.get_size().x - 1)
		var py: int = clampi(int(point.y), 0, hit_bitmap.get_size().y - 1)
		return hit_bitmap.get_bitv(Vector2i(px, py))


func _ready() -> void:
	_init_styles()
	_build_ui()
	resized.connect(_sync_stage_transform)
	_sync_stage_transform()
	_start_hidra_monologue()


func _sync_stage_transform() -> void:
	if _ui_layer == null:
		return
	var vp_size: Vector2 = size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = get_viewport_rect().size
	var scale_factor: float = minf(vp_size.x / DESIGN_SIZE.x, vp_size.y / DESIGN_SIZE.y)
	_ui_layer.scale = Vector2(scale_factor, scale_factor)
	_ui_layer.position = (vp_size - DESIGN_SIZE * scale_factor) * 0.5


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
	_badge_normal_style.set_corner_radius_all(9)
	_badge_normal_style.content_margin_left = 10
	_badge_normal_style.content_margin_right = 10
	_badge_normal_style.content_margin_top = 2
	_badge_normal_style.content_margin_bottom = 2

	_badge_done_style = _badge_normal_style.duplicate() as StyleBoxFlat
	_badge_done_style.bg_color = Color("#DCFCE7")
	_badge_done_style.border_color = Color("#15803D")

	_visited_badge_style = StyleBoxFlat.new()
	_visited_badge_style.bg_color = Color("#16A34A")
	_visited_badge_style.border_color = Color.WHITE
	_visited_badge_style.set_border_width_all(2)
	_visited_badge_style.set_corner_radius_all(11)
	_visited_badge_style.anti_aliasing = true
	_visited_badge_style.anti_aliasing_size = 1.0
	_visited_badge_style.shadow_color = Color(0.04, 0.08, 0.05, 0.35)
	_visited_badge_style.shadow_size = 3
	_visited_badge_style.shadow_offset = Vector2(0, 1)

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

	# 1. Backdrop roxo-escuro para barras laterais caso a janela não seja 16:9
	var stage_backdrop := ColorRect.new()
	stage_backdrop.name = "StageBackdrop"
	stage_backdrop.color = COLOR_STAGE_BACKDROP
	stage_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage_backdrop)

	# 2. Palco proporcional 1280x720 que mantém cenário e recortes 100% alinhados em qualquer resolução
	var safe_frame := Control.new()
	safe_frame.name = "SafeFrame"
	safe_frame.custom_minimum_size = DESIGN_SIZE
	safe_frame.size = DESIGN_SIZE
	safe_frame.pivot_offset = Vector2.ZERO
	safe_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe_frame)
	_ui_layer = safe_frame

	# 3. Cenário limpo 1:1 da referência (1280x720) integrado ao palco
	var bg := TextureRect.new()
	bg.name = "Background"
	bg.texture = LAB_BG
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.position = Vector2.ZERO
	bg.size = DESIGN_SIZE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(bg)

	# 4. Área clicável da Hidra para reler o monólogo a qualquer momento
	_build_hidra_click_area()

	# 5. Sprites interativos dos 8 equipamentos, EPIs e reagentes + mãos em primeiro plano
	_build_equipment_items()

	# 6. Card compacto de instrução + selo de progresso (0/8 .. 8/8) na área livre superior direita
	_build_instruction_banner()

	# 7. Botão pílula "Próximo" na área livre inferior esquerda (bloqueado até 8/8)
	_build_next_button()

	# 8. Controlador compartilhado do monólogo da Hidra em modo SCREEN_RECT
	_build_dialogue_controller()

	# 9. Instância única reutilizável do BaseModal (WindowPreset.LAB_CLEAN + botão circular ✕)
	_build_equipment_modal()

	# 10. Camada superior de fade para entrada e saída suaves
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeOverlay"
	_fade_rect.z_index = 100
	_fade_rect.color = Color(0, 0, 0, 1)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)

	var fade_in := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.28)


func _build_hidra_click_area() -> void:
	var hidra_area := Control.new()
	hidra_area.name = "HidraClickArea"
	hidra_area.position = HIDRA_CLICK_RECT.position
	hidra_area.size = HIDRA_CLICK_RECT.size
	hidra_area.z_index = 2
	hidra_area.mouse_filter = Control.MOUSE_FILTER_STOP
	hidra_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	hidra_area.tooltip_text = "Clique para ouvir a Hidra"
	hidra_area.gui_input.connect(_on_hidra_gui_input)
	_ui_layer.add_child(hidra_area)


func _build_equipment_items() -> void:
	var items_root := Control.new()
	items_root.name = "EquipmentLayer"
	items_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	items_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui_layer.add_child(items_root)

	for item_cfg: Dictionary in EQUIPMENT_ITEMS:
		var item_id: String = String(item_cfg["id"])
		var item_pos: Vector2 = item_cfg["pos"] as Vector2
		var item_z: int = int(item_cfg["z_index"])
		var hover_scale: float = float(item_cfg.get("hover_scale", 1.06))
		var badge_offset: Vector2 = item_cfg["badge_offset"] as Vector2
		var entry: Dictionary = EQUIPMENT_CATALOG[item_id] as Dictionary
		var tex: Texture2D = entry["sprite"] as Texture2D
		var item_size: Vector2 = tex.get_size()

		var bmp := BitMap.new()
		var tex_img: Image = tex.get_image()
		if tex_img != null:
			bmp.create_from_image_alpha(tex_img, 0.15)
			bmp.grow_mask(3, Rect2i(Vector2i.ZERO, bmp.get_size()))

		var holder := EquipmentHotspot.new()
		holder.name = "Equipment_%s" % item_id
		holder.hit_bitmap = bmp if tex_img != null else null
		holder.position = item_pos
		holder.size = item_size
		holder.custom_minimum_size = item_size
		holder.pivot_offset = item_size * 0.5
		holder.z_index = item_z
		holder.mouse_filter = Control.MOUSE_FILTER_STOP
		holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		holder.tooltip_text = "Clique para inspecionar: %s" % String(entry["title"])
		items_root.add_child(holder)

		var sprite_rect := TextureRect.new()
		sprite_rect.name = "Sprite"
		sprite_rect.texture = tex
		sprite_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(sprite_rect)

		var visited_badge := PanelContainer.new()
		visited_badge.name = "VisitedBadge"
		visited_badge.position = badge_offset
		visited_badge.size = Vector2(22, 22)
		visited_badge.custom_minimum_size = Vector2(22, 22)
		visited_badge.pivot_offset = Vector2(11, 11)
		visited_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visited_badge.add_theme_stylebox_override("panel", _visited_badge_style)
		visited_badge.visible = false
		holder.add_child(visited_badge)

		var check_poly := Polygon2D.new()
		check_poly.name = "Checkmark"
		check_poly.color = Color.WHITE
		check_poly.polygon = PackedVector2Array([
			Vector2(5.0, 11.5),
			Vector2(9.2, 15.8),
			Vector2(17.2, 7.5),
			Vector2(15.2, 5.5),
			Vector2(9.2, 11.8),
			Vector2(6.8, 9.4),
		])
		visited_badge.add_child(check_poly)

		holder.mouse_entered.connect(_on_item_mouse_entered.bind(item_id))
		holder.mouse_exited.connect(_on_item_mouse_exited.bind(item_id))
		holder.gui_input.connect(_on_item_gui_input.bind(item_id))

		_equipment_nodes[item_id] = {
			"id": item_id,
			"node": holder,
			"sprite": sprite_rect,
			"badge": visited_badge,
			"hover_scale": hover_scale,
			"visited": false,
			"hover_tween": null,
		}

	# Camada de oclusão das mãos enluvadas da Hidra para manter os dedos envolvendo o béquer no hover
	var hands_fg := TextureRect.new()
	hands_fg.name = "HidraHandsForeground"
	hands_fg.texture = HIDRA_HANDS_FG
	hands_fg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	hands_fg.position = HIDRA_HANDS_FG_POS
	hands_fg.size = HIDRA_HANDS_FG.get_size()
	hands_fg.z_index = 6
	hands_fg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hands_fg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hands_fg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	items_root.add_child(hands_fg)

	# Área auxiliar sobre a espátula com pó laranja, encaminhando hover/clique ao dicromato de amônio
	var spatula_helper := Control.new()
	spatula_helper.name = "SpatulaDichromateArea"
	spatula_helper.position = SPATULA_HELPER_RECT.position
	spatula_helper.size = SPATULA_HELPER_RECT.size
	spatula_helper.z_index = 6
	spatula_helper.mouse_filter = Control.MOUSE_FILTER_STOP
	spatula_helper.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	spatula_helper.tooltip_text = "Clique para inspecionar: Dicromato de amônio"
	spatula_helper.mouse_entered.connect(_on_item_mouse_entered.bind("ammonium_dichromate"))
	spatula_helper.mouse_exited.connect(_on_item_mouse_exited.bind("ammonium_dichromate"))
	spatula_helper.gui_input.connect(_on_item_gui_input.bind("ammonium_dichromate"))
	items_root.add_child(spatula_helper)


func _build_instruction_banner() -> void:
	_banner_panel = PanelContainer.new()
	_banner_panel.name = "InstructionBanner"
	_banner_panel.position = BANNER_RECT.position
	_banner_panel.size = BANNER_RECT.size
	_banner_panel.custom_minimum_size = BANNER_RECT.size
	_banner_panel.z_index = 10
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
	_ui_layer.add_child(_banner_panel)

	var margin := MarginContainer.new()
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	_banner_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 6)
	margin.add_child(vbox)

	var header_row := HBoxContainer.new()
	header_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header_row.add_theme_constant_override("separation", 8)
	vbox.add_child(header_row)

	var header_title := Label.new()
	header_title.name = "HeaderTitle"
	header_title.text = "Laboratório"
	header_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header_title.add_theme_font_override("font", UITheme.PIXEL_FONT)
	header_title.add_theme_font_size_override("font_size", 17)
	header_title.add_theme_color_override("font_color", Color("#6B21A8"))
	header_row.add_child(header_title)

	_progress_badge = PanelContainer.new()
	_progress_badge.name = "ProgressBadge"
	_progress_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_badge.add_theme_stylebox_override("panel", _badge_normal_style)
	header_row.add_child(_progress_badge)

	_progress_label = Label.new()
	_progress_label.name = "ProgressLabel"
	_progress_label.text = "0/%d" % TOTAL_ITEMS
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_progress_label.add_theme_font_size_override("font_size", 17)
	_progress_label.add_theme_color_override("font_color", COLOR_INK_DARK)
	_progress_badge.add_child(_progress_label)

	_instruction_label = Label.new()
	_instruction_label.name = "InstructionLabel"
	_instruction_label.text = DEFAULT_INSTRUCTION
	_instruction_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_instruction_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_instruction_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_instruction_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_instruction_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_instruction_label.add_theme_font_size_override("font_size", 14)
	_instruction_label.add_theme_color_override("font_color", COLOR_INK_DARK)
	vbox.add_child(_instruction_label)


func _build_next_button() -> void:
	var rect := NEXT_BUTTON_RECT
	_next_btn = Button.new()
	_next_btn.name = "NextButton"
	_next_btn.text = "Próximo"
	_next_btn.position = rect.position
	_next_btn.size = rect.size
	_next_btn.pivot_offset = rect.size * 0.5
	_next_btn.z_index = 10
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_btn.add_theme_font_size_override("font_size", 27)

	UITheme.apply_button_juiciness(_next_btn, 1.08, 0.95, Color.WHITE)
	_next_btn.pressed.connect(_on_next_pressed)
	_ui_layer.add_child(_next_btn)

	_apply_next_button_locked_visual()


func _build_dialogue_controller() -> void:
	_dialogue_controller = DialogueController.new()
	_dialogue_controller.name = "DialogueController"
	_dialogue_controller.z_index = 20
	_dialogue_controller.anchor_mode = DialogueController.AnchorMode.SCREEN_RECT
	_dialogue_controller.hide_bubble_on_finish = true
	_ui_layer.add_child(_dialogue_controller)


func _build_equipment_modal() -> void:
	_info_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	_info_modal.name = "EquipmentInfoModal"
	_info_modal.preset = UITheme.WindowPreset.LAB_CLEAN
	_info_modal.show_close_button = true
	_info_modal.close_on_backdrop_click = true
	_info_modal.close_on_escape = true
	add_child(_info_modal)

	_info_modal.set_min_panel_size(Vector2(880, 460))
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

	# Coluna esquerda: moldura limpa em fundo branco com a foto realista do equipamento/EPI/reagente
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

	# Coluna direita: alterna entre ficha padrão (Descrição + Para que serve?) e ficha química de perigo
	var text_col := VBoxContainer.new()
	text_col.name = "TextColumn"
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_col.add_theme_constant_override("separation", 12)
	columns.add_child(text_col)

	var title_row := HBoxContainer.new()
	title_row.name = "TitleRow"
	title_row.add_theme_constant_override("separation", 12)
	text_col.add_child(title_row)

	_modal_title_label = Label.new()
	_modal_title_label.name = "EquipmentTitle"
	_modal_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_title_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_modal_title_label.add_theme_font_size_override("font_size", 30)
	_modal_title_label.add_theme_color_override("font_color", palette["title"])
	title_row.add_child(_modal_title_label)

	_modal_formula_badge = PanelContainer.new()
	_modal_formula_badge.name = "FormulaBadge"
	_modal_formula_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var formula_style := StyleBoxFlat.new()
	formula_style.bg_color = Color("#1F2937")
	formula_style.set_corner_radius_all(8)
	formula_style.content_margin_left = 10
	formula_style.content_margin_right = 10
	formula_style.content_margin_top = 4
	formula_style.content_margin_bottom = 4
	_modal_formula_badge.add_theme_stylebox_override("panel", formula_style)
	_modal_formula_badge.visible = false
	title_row.add_child(_modal_formula_badge)

	# Fonte padrão do sistema preserva os subscritos químicos (₄, ₂, ₇) com nitidez
	_modal_formula_label = Label.new()
	_modal_formula_label.name = "FormulaLabel"
	_modal_formula_label.add_theme_font_size_override("font_size", 18)
	_modal_formula_label.add_theme_color_override("font_color", Color("#FDBA74"))
	_modal_formula_badge.add_child(_modal_formula_label)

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

	_modal_uses_header = Label.new()
	_modal_uses_header.name = "UsesSubtitle"
	_modal_uses_header.text = "Para que serve?"
	_modal_uses_header.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_modal_uses_header.add_theme_font_size_override("font_size", 20)
	_modal_uses_header.add_theme_color_override("font_color", palette["subtitle"])
	text_col.add_child(_modal_uses_header)

	_modal_bullets_label = RichTextLabel.new()
	_modal_bullets_label.name = "BulletsListLabel"
	_modal_bullets_label.bbcode_enabled = true
	_modal_bullets_label.fit_content = true
	_modal_bullets_label.scroll_active = false
	_modal_bullets_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_bullets_label.add_theme_font_size_override("normal_font_size", 17)
	_modal_bullets_label.add_theme_font_size_override("bold_font_size", 17)
	_modal_bullets_label.add_theme_color_override("default_color", palette["body"])
	_modal_bullets_label.add_theme_constant_override("line_separation", 5)
	text_col.add_child(_modal_bullets_label)

	_modal_warning_panel = PanelContainer.new()
	_modal_warning_panel.name = "HazardWarningPanel"
	_modal_warning_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var warning_style := StyleBoxFlat.new()
	warning_style.bg_color = Color("#FEF2F2")
	warning_style.border_color = Color("#DC2626")
	warning_style.set_border_width_all(2)
	warning_style.set_corner_radius_all(8)
	warning_style.content_margin_left = 14
	warning_style.content_margin_right = 14
	warning_style.content_margin_top = 10
	warning_style.content_margin_bottom = 10
	_modal_warning_panel.add_theme_stylebox_override("panel", warning_style)
	_modal_warning_panel.visible = false
	text_col.add_child(_modal_warning_panel)

	_modal_warning_label = RichTextLabel.new()
	_modal_warning_label.name = "HazardWarningLabel"
	_modal_warning_label.bbcode_enabled = true
	_modal_warning_label.fit_content = true
	_modal_warning_label.scroll_active = false
	_modal_warning_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_warning_label.add_theme_font_size_override("normal_font_size", 16)
	_modal_warning_label.add_theme_font_size_override("bold_font_size", 16)
	_modal_warning_label.add_theme_color_override("default_color", Color("#991B1B"))
	_modal_warning_panel.add_child(_modal_warning_label)


func _start_hidra_monologue() -> void:
	if _dialogue_controller:
		_dialogue_controller.start_dialogue(HIDRA_MONOLOGUE_LINES)


func _on_hidra_gui_input(event: InputEvent) -> void:
	if _is_transitioning or (_info_modal and _info_modal.is_open()):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		if _dialogue_controller and _dialogue_controller.is_active():
			_dialogue_controller.advance()
		else:
			_start_hidra_monologue()


func _on_item_mouse_entered(item_id: String) -> void:
	if _is_transitioning or (_info_modal and _info_modal.is_open()):
		return
	var hover_scale: float = 1.06
	if _equipment_nodes.has(item_id):
		var item_data: Dictionary = _equipment_nodes[item_id] as Dictionary
		hover_scale = float(item_data.get("hover_scale", 1.06))
	_animate_item_visual(item_id, Vector2(hover_scale, hover_scale), Color(1.09, 1.08, 1.10), 0.12)


func _on_item_mouse_exited(item_id: String) -> void:
	_animate_item_visual(item_id, Vector2.ONE, Color.WHITE, 0.12)


func _on_item_gui_input(event: InputEvent, item_id: String) -> void:
	if _is_transitioning or (_info_modal and _info_modal.is_open()):
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var item: Dictionary = _equipment_nodes[item_id] as Dictionary
		var holder: Control = item["node"] as Control
		holder.accept_event()
		inspect_item(item_id)


## Inspeciona um item pelo ID, registra progresso no primeiro clique e abre o BaseModal
func inspect_item(item_id: String) -> void:
	if not EQUIPMENT_CATALOG.has(item_id) or not _equipment_nodes.has(item_id):
		return

	if _dialogue_controller and _dialogue_controller.is_active():
		_dialogue_controller.stop_dialogue(true)

	var item: Dictionary = _equipment_nodes[item_id] as Dictionary
	if not bool(item["visited"]):
		item["visited"] = true
		_visited_count += 1
		_reveal_visited_badge(item["badge"] as PanelContainer)
		_update_progress_ui()

	_open_equipment_modal(item_id)


func _reveal_visited_badge(badge: PanelContainer) -> void:
	badge.visible = true
	badge.scale = Vector2(0.4, 0.4)
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(badge, "scale", Vector2.ONE, 0.22)


func _open_equipment_modal(item_id: String) -> void:
	if not EQUIPMENT_CATALOG.has(item_id):
		return

	var data: Dictionary = EQUIPMENT_CATALOG[item_id] as Dictionary
	var is_hazard: bool = bool(data.get("is_hazard", false))

	_modal_photo_rect.texture = data["photo"] as Texture2D
	_modal_title_label.text = String(data["title"])

	if is_hazard:
		_modal_formula_badge.visible = true
		_modal_formula_label.text = String(data.get("formula", ""))
		_modal_desc_label.visible = false
		_modal_uses_header.visible = false

		var props: Array = data.get("properties", []) as Array
		var prop_lines := PackedStringArray()
		for prop_line: Variant in props:
			prop_lines.append("• %s" % String(prop_line))
		_modal_bullets_label.text = "\n".join(prop_lines)

		_modal_warning_panel.visible = true
		_modal_warning_label.text = "[b]%s[/b]" % String(data.get("warning", ""))
	else:
		_modal_formula_badge.visible = false
		_modal_desc_label.visible = true
		_modal_desc_label.text = String(data.get("description", ""))
		_modal_uses_header.visible = true

		var uses: Array = data.get("uses", []) as Array
		var bullet_lines := PackedStringArray()
		for use_line: Variant in uses:
			bullet_lines.append("• %s" % String(use_line))
		_modal_bullets_label.text = "\n".join(bullet_lines)

		_modal_warning_panel.visible = false

	_info_modal.open_modal(true)


func _update_progress_ui() -> void:
	_progress_label.text = "%d/%d" % [_visited_count, TOTAL_ITEMS]
	_progress_badge.pivot_offset = _progress_badge.size * 0.5

	var pop := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_property(_progress_badge, "scale", Vector2(1.14, 1.14), 0.11)
	pop.tween_property(_progress_badge, "scale", Vector2.ONE, 0.14)

	if _visited_count >= TOTAL_ITEMS:
		if _hint_reset_tween and _hint_reset_tween.is_valid():
			_hint_reset_tween.kill()
		_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
		_progress_badge.add_theme_stylebox_override("panel", _badge_done_style)
		_instruction_label.text = COMPLETED_INSTRUCTION
		_unlock_next_button()


func _apply_next_button_locked_visual() -> void:
	_next_btn.tooltip_text = "Explore todos os 8 itens do laboratório para liberar o avanço"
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


func _on_next_pressed() -> void:
	if _is_transitioning or (_info_modal and _info_modal.is_open()):
		return

	if _visited_count < TOTAL_ITEMS:
		_feedback_locked_next_button()
		return

	_transition_to_next_scene()


func _feedback_locked_next_button() -> void:
	var base_x: float = NEXT_BUTTON_RECT.position.x
	if _next_shake_tween and _next_shake_tween.is_valid():
		_next_shake_tween.kill()
	_next_btn.position.x = base_x

	_next_shake_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x - 7.0, 0.05)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x + 7.0, 0.06)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x - 4.0, 0.05)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x, 0.05)

	var remaining: int = TOTAL_ITEMS - _visited_count
	if remaining == 1:
		_instruction_label.text = "Falta inspecionar 1 item do laboratório antes de avançar!"
	else:
		_instruction_label.text = "Faltam inspecionar %d itens do laboratório antes de avançar!" % remaining

	_banner_panel.add_theme_stylebox_override("panel", _banner_warn_style)
	if _hint_reset_tween and _hint_reset_tween.is_valid():
		_hint_reset_tween.kill()

	_hint_reset_tween = create_tween()
	_hint_reset_tween.tween_interval(2.6)
	_hint_reset_tween.tween_callback(func() -> void:
		if _visited_count < TOTAL_ITEMS:
			_banner_panel.add_theme_stylebox_override("panel", _banner_normal_style)
			_instruction_label.text = DEFAULT_INSTRUCTION
	)


func _transition_to_next_scene() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	if _dialogue_controller and _dialogue_controller.is_active():
		_dialogue_controller.stop_dialogue(true)
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_fade_rect, "color:a", 1.0, 0.35)
	tween.tween_callback(func() -> void: get_tree().change_scene_to_file(NEXT_SCENE))


func _animate_item_visual(
	item_id: String,
	target_scale: Vector2,
	target_modulate: Color,
	duration: float
) -> void:
	if not _equipment_nodes.has(item_id):
		return
	var item: Dictionary = _equipment_nodes[item_id] as Dictionary
	var node: Control = item["node"] as Control
	var sprite: TextureRect = item["sprite"] as TextureRect
	var old_tw: Tween = item["hover_tween"] as Tween
	if old_tw and old_tw.is_valid():
		old_tw.kill()

	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", target_scale, duration)
	tw.tween_property(sprite, "self_modulate", target_modulate, duration)
	item["hover_tween"] = tw
