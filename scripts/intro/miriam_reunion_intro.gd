class_name MiriamReunionIntro
extends Control

## Sétima Tela: Reencontro com a Fada Miriam e Primeira Missão do Hidrogênio (Decisão 008).
## Cena híbrida contínua em duas fases:
## - Fase 1 (DIALOGUE): 8 falas de conversa-hidra-mirian.txt via DialogueController + SpeechBubble.
## - Fase 2 (EXPERIMENT): arraste de zinco e sódio, reação no caldeirão e fichas de descoberta.


enum Phase {
	DIALOGUE,
	EXPERIMENT,
	REACTION_CUTSCENE,
	FINISHED,
}

enum ResultState {
	REVIEW,
	AWAITING_COLLECTION,
	REVEALING,
	READY_TO_FINALIZE,
}

const NEXT_SCENE: String = "res://scenes/intro/mendeleev_table_discovery_intro.tscn"
const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")
const DISCOVERY_CARD_SCENE: PackedScene = preload("res://scenes/ui/components/discovery_card.tscn")
const HYDROGEN_CARD: DiscoveryCardData = preload("res://assets/data/discovery_cards/hydrogen.tres")
const NAOH_CARD: DiscoveryCardData = preload("res://assets/data/discovery_cards/sodium_hydroxide.tres")
const SPEECH_BUBBLE_SCENE: PackedScene = preload("res://scenes/ui/components/speech_bubble.tscn")

const DESIGN_SIZE := Vector2(1280.0, 720.0)

const BG_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/miriam_reunion_bg.png")
const HIDRA_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/hidra_back_layer.png")
const MIRIAM_BODY_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/miriam_fairy_body.png")
const MIRIAM_WING_LEFT_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/miriam_wing_left.png")
const MIRIAM_WING_RIGHT_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/miriam_wing_right.png")
const ZINC_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/material_zinc.png")
const SODIUM_TEX: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/material_sodium_hydroxide.png")
const PHOTO_ZINC: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/photo_zinc_sphalerite.png")
const PHOTO_HYDROGEN: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/photo_hydrogen_reaction.png")

const PHOTO_SODIUM: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/photo_sodium_halite.png")
const PHOTO_NAOH: Texture2D = preload("res://assets/sprites/intro/miriam_reunion/photo_naoh_reaction.png")

const ICON_PLAY: Texture2D = preload("res://assets/sprites/intro/icon_play.svg")
const ICON_PAUSE: Texture2D = preload("res://assets/sprites/intro/icon_pause.svg")

# Coordenadas exatas (1280x720) dos recortes sobre miriam_reunion_bg.png
const HIDRA_LAYER_POS := Vector2(442.0, 210.0)
const MIRIAM_RIG_POS := Vector2(687.0, 75.0)
const MIRIAM_WING_LEFT_POS := Vector2(711.0, 159.0)
const MIRIAM_WING_RIGHT_POS := Vector2(775.0, 144.0)
const MIRIAM_WINDOW_CENTER := Vector2(762.0, 178.0)

const ZINC_ORIGIN_POS := Vector2(970.0, 304.0)
const SODIUM_ORIGIN_POS := Vector2(1128.0, 327.0)

# Áreas interativas e efeitos do caldeirão (1280x720)
const CAULDRON_WATER_CENTER := Vector2(342.0, 326.0)
const CAULDRON_FIRE_CENTER := Vector2(332.0, 508.0)
const CAULDRON_DROP_RECT := Rect2(205.0, 232.0, 290.0, 190.0)
const CAULDRON_REVIEW_RECT := Rect2(215.0, 265.0, 265.0, 140.0)

# Botões padronizados (1280x720)
const PLAY_BUTTON_RECT := Rect2(1034.0, 12.0, 54.0, 54.0)
const NEXT_BUTTON_RECT := Rect2(1042.0, 594.0, 206.0, 48.0)
const HINT_ICON_RECT := Rect2(1064.5, 432.5, 38.0, 38.0)

# Paleta visual da cena
const COLOR_STAGE_BACKDROP := Color("#2B163B")
const COLOR_INK_DARK := Color("#141020")
const COLOR_PURPLE_NORMAL_BG := Color("#7B00B0")
const COLOR_PURPLE_HOVER_BG := Color("#A21EE0")

const COLOR_NEXT_LOCKED_BG := Color("#CBD5E1")
const COLOR_NEXT_LOCKED_BORDER := Color("#64748B")
const COLOR_NEXT_LOCKED_TEXT := Color("#475569")

const COLOR_NEXT_NORMAL_BG := Color("#98F5FF")
const COLOR_NEXT_HOVER_BG := Color("#C9FBFF")

# Geometria dos balões do diálogo (1280x720)
const HIDRA_TAIL_TARGET := Vector2(534.0, 224.0)
const HIDRA_RECT_SHORT := Rect2(32.0, 48.0, 560.0, 146.0)
const HIDRA_RECT_MEDIUM := Rect2(28.0, 26.0, 616.0, 186.0)
const HIDRA_RECT_TALL := Rect2(24.0, 14.0, 636.0, 212.0)

# Balões da Professora Miriam entre o Play/Pause e os sólidos da bancada
const MIRIAM_TAIL_TARGET := Vector2(816.0, 178.0)
const MIRIAM_RECT_MEDIUM := Rect2(838.0, 86.0, 428.0, 198.0)
const MIRIAM_RECT_TALL := Rect2(838.0, 74.0, 428.0, 224.0)
const MIRIAM_RECT_SHORT := Rect2(838.0, 108.0, 428.0, 154.0)

# Balão de dica do botão roxo da bancada
const HINT_TEXT_NONE: String = "Arraste os dois materiais da bancada até a água no caldeirão e descubra suas reações!"
const HINT_TEXT_NEED_SODIUM: String = "Você já liberou o hidrogênio com o zinco! Agora arraste o sódio até o caldeirão para descobrir a outra reação!"
const HINT_TEXT_NEED_ZINC: String = "Você já formou o hidróxido de sódio! Agora arraste o zinco até o caldeirão para descobrir a outra reação!"
const HINT_TEXT_ALL_DONE: String = "Excelente! Você descobriu as reações do zinco e do sódio na água quente. Clique em Próximo para avançar!"

const HINT_BUBBLE_RECT := Rect2(836.0, 150.0, 430.0, 150.0)
const HINT_TAIL_TARGET := Vector2(1083.5, 434.0)

# Textos didáticos integrais das 2 janelas da reação do Zinco (janela descrevendo o reacao do zinco.png)
const ZINC_MODAL_BODY: String = (
	"Esse sólido na bancada do velho Mendeleev é o [b]zinco[/b], um elemento químico " +
	"encontrado na natureza — principalmente em minerais como a [b]esfalerita[/b] (ou " +
	"blenda de zinco), presente em jazidas subterrâneas pelo mundo, e também em " +
	"alimentos como carnes, sementes e castanhas."
)
const HYDROGEN_MODAL_BODY: String = (
	"Quando ele reage com a água, libera bolhas de gás hidrogênio. Normalmente, " +
	"esse processo demora muito para acontecer, mas com o aumento da temperatura " +
	"fornecido pelo fogo, a reação química ocorre muito mais rapidamente na presença " +
	"de calor."
)
const HYDROGEN_EQUATION: String = "Zn + H₂O (calor) → ZnO + H₂↑"

## Roteiro completo das 8 falas (conversa-hidra-mirian.txt)
const SODIUM_MODAL_BODY: String = (
	"Esse outro sólido na bancada do velho Mendeleev é o [b]sódio[/b], um " +
	"[b]metal alcalino[/b] macio e muito reativo que não ocorre livre na natureza — " +
	"sendo encontrado principalmente na [b]halita[/b] (o sal-gema ou sal marinho) " +
	"e também em diversos alimentos essenciais do cotidiano."
)
const NAOH_EQUATION: String = "2 Na + 2 H₂O (calor) → 2 NaOH + H₂↑"
const NAOH_MODAL_BODY: String = (
	"Ao entrar em contato com a água quente, o sódio reage intensamente liberando " +
	"calor e gás hidrogênio, formando na solução o [b]hidróxido de sódio[/b] " +
	"(a soda cáustica): uma [b]base forte[/b] de caráter alcalino, muito usada na " +
	"fabricação de sabões, papel e no tratamento de água."
)

const DIALOGUE_LINES: Array[Dictionary] = [
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Meu Deus! Professora Miriam, o que aconteceu com a senhora?!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.LEFT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Bem... pelo visto, virei uma fada professora de Química! E, pelo jeito, estamos bem longe de casa. Mas como foi que viemos parar aqui?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Pelo que entendi do mago Mendeleev, estamos na Idade Média! Ele estava sentado, pensando em como poderia encontrar novos elementos químicos para completar sua Tabela Periódica. Lembra da sua aula? Ainda faltam pelo menos 55 elementos!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.LEFT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Então temos muito trabalho pela frente! E qual será nossa primeira missão?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Encontrar o hidrogênio! O mago disse que existem dois elementos que podem nos ajudar nessa missão: um deles libera gás hidrogênio, enquanto o outro pode provocar uma reação explosiva!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.LEFT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Entendi, Hidra! Vou deixar algumas dicas espalhadas pelo caminho para ajudar você a descobrir as propriedades desses elementos. Mas não pense que vou entregar as respostas de bandeja!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Ah, professora! Por quê?",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.LEFT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Porque foi você quem nos trouxe até aqui! E, acredite, ainda estou muito brava com você!",
	},
]

var _safe_frame: Control
var _stage_root: Control
var _ui_overlay: Control

var _miriam_rig: Control
var _miriam_halo: TextureRect
var _miriam_wing_left: TextureRect
var _miriam_wing_right: TextureRect
var _miriam_click_area: Control

var _fire_glow: TextureRect
var _water_drop_glow: TextureRect
var _reaction_flash_glow: TextureRect
var _idle_steam_particles: CPUParticles2D
var _reaction_bubbles: CPUParticles2D
var _cauldron_review_area: Control

var _hidra_layer: TextureRect
var _materials_layer: Control
var _materials: Dictionary = {}

var _hint_btn: Button
var _hint_bubble: SpeechBubble
var _dialogue_controller: DialogueController
var _play_btn: Button
var _play_icon_rect: TextureRect
var _next_btn: Button
var _fade_rect: ColorRect

var _info_modal: BaseModal
var _modal_photo_rect: TextureRect
var _modal_subtitle_label: Label
var _modal_title_label: Label
var _modal_equation_badge: PanelContainer
var _modal_equation_label: Label
var _modal_body_label: RichTextLabel
var _modal_stage: String = ""
var _experiment_content: HBoxContainer
var _reward_content: CenterContainer
var _discovery_card: DiscoveryCardReveal
var _modal_action: Button
var _result_material: String
var _result_state: ResultState

var _next_locked_style: StyleBoxFlat
var _next_unlocked_normal_style: StyleBoxFlat
var _next_unlocked_hover_style: StyleBoxFlat

var _phase: Phase = Phase.DIALOGUE
var _is_rereading: bool = false
var _user_auto_play: bool = false
var _hydrogen_obtained: bool = false
var _sodium_hydroxide_obtained: bool = false
var _last_reacted_material: String = ""
var _is_transitioning: bool = false

var _dragging_id: String = ""
var _drag_grab_offset: Vector2 = Vector2.ZERO
var _is_over_cauldron: bool = false

var _wing_left_tween: Tween
var _wing_right_tween: Tween
var _miriam_float_tween: Tween
var _fire_tween: Tween
var _hint_pulse_tween: Tween
var _next_shake_tween: Tween
var _reaction_tween: Tween


func _ready() -> void:
	_init_styles()
	_build_ui()
	resized.connect(_sync_stage_transform)
	_sync_stage_transform()
	_start_ambient_animations()
	_play_entry_fade_and_dialogue()


func _init_styles() -> void:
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


func _sync_stage_transform() -> void:
	if _safe_frame == null:
		return
	var vp_size: Vector2 = size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = get_viewport_rect().size
	var scale_factor: float = minf(vp_size.x / DESIGN_SIZE.x, vp_size.y / DESIGN_SIZE.y)
	_safe_frame.scale = Vector2(scale_factor, scale_factor)
	_safe_frame.position = (vp_size - DESIGN_SIZE * scale_factor) * 0.5


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# 1. Backdrop roxo-escuro para barras laterais fora de 16:9
	var backdrop := ColorRect.new()
	backdrop.name = "StageBackdrop"
	backdrop.color = COLOR_STAGE_BACKDROP
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	# 2. Palco proporcional 1280x720
	_safe_frame = Control.new()
	_safe_frame.name = "SafeFrame"
	_safe_frame.custom_minimum_size = DESIGN_SIZE
	_safe_frame.size = DESIGN_SIZE
	_safe_frame.pivot_offset = Vector2.ZERO
	_safe_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_safe_frame)

	_stage_root = Control.new()
	_stage_root.name = "StageRoot"
	_stage_root.position = Vector2.ZERO
	_stage_root.size = DESIGN_SIZE
	_stage_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_stage_root)

	# Camada 1: Cenário base limpo (sala roxa, caldeirão, janela vazia, bancada limpa)
	var bg := TextureRect.new()
	bg.name = "Background"
	bg.texture = BG_TEX
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.position = Vector2.ZERO
	bg.size = DESIGN_SIZE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(bg)

	var puff_tex: ImageTexture = _create_radial_puff_texture(64)
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	# Camada 2: Fada Miriam articulada no arco da janela
	_build_miriam_fairy_rig(puff_tex, add_mat)

	# Camada 3: Efeitos do caldeirão e área de revisão
	_build_cauldron_vfx(puff_tex, add_mat)

	# Camada 4: Hidra aprendiz (visível durante toda a cena sem bloquear arraste)
	_hidra_layer = TextureRect.new()
	_hidra_layer.name = "HidraBackLayer"
	_hidra_layer.texture = HIDRA_TEX
	_hidra_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hidra_layer.position = HIDRA_LAYER_POS
	_hidra_layer.size = HIDRA_TEX.get_size()
	_hidra_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hidra_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hidra_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(_hidra_layer)

	# Camada 5: Sólidos arrastáveis sobre a bancada (Zinco e Hidróxido de Sódio)
	_build_materials_layer()

	# Camada 6: Overlay de UI (HintIconButton, SpeechBubbles, Play/Pause, Próximo)
	_ui_overlay = Control.new()
	_ui_overlay.name = "UiOverlay"
	_ui_overlay.z_index = 10
	_ui_overlay.position = Vector2.ZERO
	_ui_overlay.size = DESIGN_SIZE
	_ui_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_ui_overlay)

	_build_hint_button()
	_build_hint_bubble()

	_dialogue_controller = DialogueController.new()
	_dialogue_controller.name = "DialogueController"
	_dialogue_controller.z_index = 20
	_dialogue_controller.anchor_mode = DialogueController.AnchorMode.SCREEN_RECT
	_dialogue_controller.hide_bubble_on_finish = true
	_dialogue_controller.auto_play_changed.connect(_on_controller_auto_play_changed)
	_dialogue_controller.dialogue_finished.connect(_on_dialogue_finished)
	_ui_overlay.add_child(_dialogue_controller)

	_build_play_pause_button(_ui_overlay)
	_build_next_button(_ui_overlay)

	# Instância única reutilizável de BaseModal (1ª e 2ª janelas)
	_build_experiment_modal()

	# Overlay de fade de entrada e saída
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeOverlay"
	_fade_rect.z_index = 100
	_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)


func _build_miriam_fairy_rig(puff_tex: ImageTexture, add_mat: CanvasItemMaterial) -> void:
	_miriam_halo = _create_glow_rect(
		"MiriamWindowHalo",
		puff_tex,
		add_mat,
		MIRIAM_WINDOW_CENTER,
		Vector2(210.0, 230.0),
		Color(0.68, 0.85, 1.0, 0.16)
	)
	_stage_root.add_child(_miriam_halo)

	_miriam_rig = Control.new()
	_miriam_rig.name = "MiriamFairyRig"
	_miriam_rig.position = MIRIAM_RIG_POS
	_miriam_rig.size = MIRIAM_BODY_TEX.get_size()
	_miriam_rig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(_miriam_rig)

	# Asa esquerda atrás das costas da Miriam (pivot na borda interna direita)
	var left_size: Vector2 = MIRIAM_WING_LEFT_TEX.get_size()
	_miriam_wing_left = TextureRect.new()
	_miriam_wing_left.name = "WingLeft"
	_miriam_wing_left.texture = MIRIAM_WING_LEFT_TEX
	_miriam_wing_left.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_miriam_wing_left.position = MIRIAM_WING_LEFT_POS - MIRIAM_RIG_POS
	_miriam_wing_left.size = left_size
	_miriam_wing_left.pivot_offset = Vector2(left_size.x - 2.0, left_size.y * 0.55)
	_miriam_wing_left.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_miriam_wing_left.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_miriam_wing_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miriam_rig.add_child(_miriam_wing_left)

	# Asa direita atrás das costas da Miriam (pivot na borda interna esquerda)
	var right_size: Vector2 = MIRIAM_WING_RIGHT_TEX.get_size()
	_miriam_wing_right = TextureRect.new()
	_miriam_wing_right.name = "WingRight"
	_miriam_wing_right.texture = MIRIAM_WING_RIGHT_TEX
	_miriam_wing_right.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_miriam_wing_right.position = MIRIAM_WING_RIGHT_POS - MIRIAM_RIG_POS
	_miriam_wing_right.size = right_size
	_miriam_wing_right.pivot_offset = Vector2(2.0, right_size.y * 0.48)
	_miriam_wing_right.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_miriam_wing_right.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_miriam_wing_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miriam_rig.add_child(_miriam_wing_right)

	# Corpo da Fada Miriam à frente das asas
	var body := TextureRect.new()
	body.name = "FairyBody"
	body.texture = MIRIAM_BODY_TEX
	body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	body.position = Vector2.ZERO
	body.size = MIRIAM_BODY_TEX.get_size()
	body.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	body.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miriam_rig.add_child(body)

	# Área clicável da Fada Miriam para reler as falas durante a Fase 2
	_miriam_click_area = Control.new()
	_miriam_click_area.name = "MiriamClickArea"
	_miriam_click_area.position = MIRIAM_RIG_POS - Vector2(12.0, 6.0)
	_miriam_click_area.size = MIRIAM_BODY_TEX.get_size() + Vector2(36.0, 12.0)
	_miriam_click_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_miriam_click_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_miriam_click_area.tooltip_text = "Clique para ouvir novamente a conversa com a Professora Miriam"
	_miriam_click_area.gui_input.connect(_on_miriam_gui_input)
	_stage_root.add_child(_miriam_click_area)


func _build_cauldron_vfx(puff_tex: ImageTexture, add_mat: CanvasItemMaterial) -> void:
	var vfx_layer := Control.new()
	vfx_layer.name = "CauldronVFX"
	vfx_layer.position = Vector2.ZERO
	vfx_layer.size = DESIGN_SIZE
	vfx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(vfx_layer)

	# Brilho quente pulsante das chamas na base de pedras
	_fire_glow = _create_glow_rect(
		"FireBaseGlow",
		puff_tex,
		add_mat,
		CAULDRON_FIRE_CENTER,
		Vector2(340.0, 160.0),
		Color(1.0, 0.56, 0.14, 0.20)
	)
	vfx_layer.add_child(_fire_glow)

	# Halo ciano suave indicando zona válida de soltura na água do caldeirão
	_water_drop_glow = _create_glow_rect(
		"CauldronWaterDropGlow",
		puff_tex,
		add_mat,
		CAULDRON_WATER_CENTER,
		Vector2(230.0, 120.0),
		Color(0.32, 0.92, 1.0, 0.0)
	)
	_water_drop_glow.visible = false
	vfx_layer.add_child(_water_drop_glow)

	# Flash mágico da reação do Zinco
	_reaction_flash_glow = _create_glow_rect(
		"ReactionFlashGlow",
		puff_tex,
		add_mat,
		CAULDRON_WATER_CENTER,
		Vector2(320.0, 220.0),
		Color(0.45, 0.95, 1.0, 0.0)
	)
	_reaction_flash_glow.visible = false
	vfx_layer.add_child(_reaction_flash_glow)

	# Vapor azulado suave em repouso
	_idle_steam_particles = CPUParticles2D.new()
	_idle_steam_particles.name = "IdleSteamParticles"
	_idle_steam_particles.position = CAULDRON_WATER_CENTER + Vector2(0.0, -8.0)
	_idle_steam_particles.texture = puff_tex
	_idle_steam_particles.material = add_mat
	_idle_steam_particles.amount = 14
	_idle_steam_particles.lifetime = 2.1
	_idle_steam_particles.preprocess = 0.8
	_idle_steam_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_idle_steam_particles.emission_rect_extents = Vector2(68.0, 10.0)
	_idle_steam_particles.direction = Vector2(0.0, -1.0)
	_idle_steam_particles.spread = 18.0
	_idle_steam_particles.gravity = Vector2(0.0, -14.0)
	_idle_steam_particles.initial_velocity_min = 18.0
	_idle_steam_particles.initial_velocity_max = 38.0
	_idle_steam_particles.scale_amount_min = 0.18
	_idle_steam_particles.scale_amount_max = 0.36
	var steam_grad := Gradient.new()
	steam_grad.colors = PackedColorArray([
		Color(0.35, 0.72, 1.0, 0.0),
		Color(0.45, 0.85, 1.0, 0.42),
		Color(0.65, 0.92, 1.0, 0.0),
	])
	steam_grad.offsets = PackedFloat32Array([0.0, 0.42, 1.0])
	_idle_steam_particles.color_ramp = steam_grad
	vfx_layer.add_child(_idle_steam_particles)

	# Efervescência intensa durante a reação de cada reagente
	_reaction_bubbles = CPUParticles2D.new()
	_reaction_bubbles.name = "ReactionBubblesParticles"
	_reaction_bubbles.position = CAULDRON_WATER_CENTER
	_reaction_bubbles.texture = puff_tex
	_reaction_bubbles.material = add_mat
	_reaction_bubbles.emitting = false
	_reaction_bubbles.amount = 48
	_reaction_bubbles.lifetime = 1.25
	_reaction_bubbles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_reaction_bubbles.emission_rect_extents = Vector2(76.0, 14.0)
	_reaction_bubbles.direction = Vector2(0.0, -1.0)
	_reaction_bubbles.spread = 28.0
	_reaction_bubbles.gravity = Vector2(0.0, -45.0)
	_reaction_bubbles.initial_velocity_min = 52.0
	_reaction_bubbles.initial_velocity_max = 128.0
	_reaction_bubbles.scale_amount_min = 0.16
	_reaction_bubbles.scale_amount_max = 0.42
	var bubble_grad := Gradient.new()
	bubble_grad.colors = PackedColorArray([
		Color(0.42, 0.94, 1.0, 0.0),
		Color(0.62, 0.98, 1.0, 0.95),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	bubble_grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	_reaction_bubbles.color_ramp = bubble_grad
	vfx_layer.add_child(_reaction_bubbles)

	# Área clicável sobre a boca do caldeirão para revisar a reação após concluída
	_cauldron_review_area = Control.new()
	_cauldron_review_area.name = "CauldronReviewHotspot"
	_cauldron_review_area.position = CAULDRON_REVIEW_RECT.position
	_cauldron_review_area.size = CAULDRON_REVIEW_RECT.size
	_cauldron_review_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cauldron_review_area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_cauldron_review_area.tooltip_text = "Clique para revisar o último experimento realizado"
	_cauldron_review_area.gui_input.connect(_on_cauldron_review_gui_input)
	vfx_layer.add_child(_cauldron_review_area)


func _build_materials_layer() -> void:
	_materials_layer = Control.new()
	_materials_layer.name = "MaterialsLayer"
	_materials_layer.position = Vector2.ZERO
	_materials_layer.size = DESIGN_SIZE
	_materials_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(_materials_layer)

	var specs: Array[Dictionary] = [
		{
			"id": "zinc",
			"node_name": "MaterialZinc",
			"texture": ZINC_TEX,
			"origin_pos": ZINC_ORIGIN_POS,
			"tooltip": "Zinco (Zn) — Arraste até a água no caldeirão",
		},
		{
			"id": "sodium",
			"node_name": "MaterialSodium",
			"texture": SODIUM_TEX,
			"origin_pos": SODIUM_ORIGIN_POS,
			"tooltip": "Sódio (Na) — Arraste até a água no caldeirão",
		},
	]

	for spec: Dictionary in specs:
		var mat_id: String = String(spec["id"])
		var tex: Texture2D = spec["texture"] as Texture2D
		var origin_pos: Vector2 = spec["origin_pos"] as Vector2
		var mat_size: Vector2 = tex.get_size()

		var holder := Control.new()
		holder.name = String(spec["node_name"])
		holder.position = origin_pos
		holder.size = mat_size
		holder.custom_minimum_size = mat_size
		holder.pivot_offset = mat_size * 0.5
		holder.z_index = 2
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		holder.tooltip_text = String(spec["tooltip"])
		_materials_layer.add_child(holder)

		var sprite_rect := TextureRect.new()
		sprite_rect.name = "Sprite"
		sprite_rect.texture = tex
		sprite_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(sprite_rect)

		holder.mouse_entered.connect(_on_material_mouse_entered.bind(mat_id))
		holder.mouse_exited.connect(_on_material_mouse_exited.bind(mat_id))
		holder.gui_input.connect(_on_material_gui_input.bind(mat_id))

		_materials[mat_id] = {
			"id": mat_id,
			"node": holder,
			"origin_pos": origin_pos,
			"size": mat_size,
			"reacted": false,
			"move_tween": null,
			"hover_tween": null,
		}


func _build_hint_button() -> void:
	_hint_btn = Button.new()
	_hint_btn.name = "HintIconButton"
	_hint_btn.position = HINT_ICON_RECT.position
	_hint_btn.size = HINT_ICON_RECT.size
	_hint_btn.pivot_offset = HINT_ICON_RECT.size * 0.5
	_hint_btn.tooltip_text = "Ver dica do experimento"
	_hint_btn.visible = false
	_hint_btn.disabled = true

	var radius: int = int(round(HINT_ICON_RECT.size.x * 0.5))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = COLOR_PURPLE_NORMAL_BG
	normal_style.border_color = Color.WHITE
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(radius)
	normal_style.anti_aliasing = true
	normal_style.anti_aliasing_size = 1.0
	normal_style.shadow_color = Color(0.06, 0.0, 0.14, 0.42)
	normal_style.shadow_size = 4
	normal_style.shadow_offset = Vector2(0, 2)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = COLOR_PURPLE_HOVER_BG
	hover_style.shadow_color = Color(0.85, 0.45, 1.0, 0.52)

	_hint_btn.add_theme_stylebox_override("normal", normal_style)
	_hint_btn.add_theme_stylebox_override("hover", hover_style)
	_hint_btn.add_theme_stylebox_override("pressed", hover_style)
	_hint_btn.add_theme_stylebox_override("focus", normal_style)

	# Ponto central branco do hotspot circular da bancada
	var center_dot := Panel.new()
	center_dot.name = "CenterDot"
	center_dot.size = Vector2(8.0, 8.0)
	center_dot.position = (HINT_ICON_RECT.size - center_dot.size) * 0.5
	center_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dot_style := StyleBoxFlat.new()
	dot_style.bg_color = Color.WHITE
	dot_style.set_corner_radius_all(4)
	dot_style.anti_aliasing = true
	center_dot.add_theme_stylebox_override("panel", dot_style)
	_hint_btn.add_child(center_dot)

	UITheme.apply_button_juiciness(_hint_btn, 1.14, 0.94, Color.WHITE)
	_hint_btn.pressed.connect(_on_hint_button_pressed)
	_ui_overlay.add_child(_hint_btn)


func _build_hint_bubble() -> void:
	_hint_bubble = SPEECH_BUBBLE_SCENE.instantiate() as SpeechBubble
	_hint_bubble.name = "ExperimentHintBubble"
	_hint_bubble.z_index = 20
	_hint_bubble.visible = false
	_hint_bubble.clicked.connect(_hide_hint_bubble)
	_ui_overlay.add_child(_hint_bubble)


func _build_play_pause_button(parent_layer: Control) -> void:
	_play_btn = Button.new()
	_play_btn.name = "PlayPauseButton"
	_play_btn.position = PLAY_BUTTON_RECT.position
	_play_btn.size = PLAY_BUTTON_RECT.size
	_play_btn.pivot_offset = PLAY_BUTTON_RECT.size * 0.5
	_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"

	var radius: int = int(round(PLAY_BUTTON_RECT.size.x * 0.5))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = COLOR_PURPLE_NORMAL_BG
	normal_style.border_color = Color.WHITE
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(radius)
	normal_style.anti_aliasing = true
	normal_style.anti_aliasing_size = 1.0
	normal_style.shadow_color = Color(0.06, 0.0, 0.14, 0.38)
	normal_style.shadow_size = 4
	normal_style.shadow_offset = Vector2(0, 2)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = COLOR_PURPLE_HOVER_BG
	hover_style.shadow_color = Color(0.85, 0.45, 1.0, 0.48)

	_play_btn.add_theme_stylebox_override("normal", normal_style)
	_play_btn.add_theme_stylebox_override("hover", hover_style)
	_play_btn.add_theme_stylebox_override("pressed", hover_style)
	_play_btn.add_theme_stylebox_override("focus", normal_style)

	var icon_size := Vector2(28.0, 28.0)
	_play_icon_rect = TextureRect.new()
	_play_icon_rect.name = "Icon"
	_play_icon_rect.texture = ICON_PLAY
	_play_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_play_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_play_icon_rect.size = icon_size
	_play_icon_rect.position = (PLAY_BUTTON_RECT.size - icon_size) * 0.5
	_play_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_btn.add_child(_play_icon_rect)

	UITheme.apply_button_juiciness(_play_btn, 1.12, 0.95, Color.WHITE)
	_play_btn.pressed.connect(_on_play_pause_pressed)
	parent_layer.add_child(_play_btn)


func _build_next_button(parent_layer: Control) -> void:
	_next_btn = Button.new()
	_next_btn.name = "NextButton"
	_next_btn.text = "Próximo"
	_next_btn.position = NEXT_BUTTON_RECT.position
	_next_btn.size = NEXT_BUTTON_RECT.size
	_next_btn.pivot_offset = NEXT_BUTTON_RECT.size * 0.5
	_next_btn.focus_mode = Control.FOCUS_NONE
	_next_btn.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_btn.add_theme_font_size_override("font_size", 27)

	UITheme.apply_button_juiciness(_next_btn, 1.08, 0.95, Color.WHITE)
	_next_btn.pressed.connect(_on_next_pressed)
	parent_layer.add_child(_next_btn)

	_apply_next_button_unlocked_visual()


func _build_experiment_modal() -> void:
	_info_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	_info_modal.name = "InfoModal"
	_info_modal.preset = UITheme.WindowPreset.LAB_CLEAN
	_info_modal.show_close_button = true
	_info_modal.close_on_backdrop_click = true
	_info_modal.close_on_escape = true
	_info_modal.closed.connect(_on_modal_closed)
	add_child(_info_modal)

	_info_modal.set_min_panel_size(Vector2(860.0, 440.0))
	_info_modal.set_content_margins(32, 28, 36, 28)
	_info_modal.set_header("", "", false)
	_info_modal.set_body_bbcode("")
	_info_modal.clear_actions()

	var slot: VBoxContainer = _info_modal.get_content_slot()

	var columns := HBoxContainer.new()
	columns.name = "ExperimentContent"
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 30)
	slot.add_child(columns)
	_experiment_content = columns

	_reward_content = CenterContainer.new()
	_reward_content.name = "RewardContent"
	_reward_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reward_content.hide()
	slot.add_child(_reward_content)
	_discovery_card = DISCOVERY_CARD_SCENE.instantiate() as DiscoveryCardReveal
	_discovery_card.reveal_finished.connect(_on_card_reveal_finished)
	_reward_content.add_child(_discovery_card)

	var photo_frame := PanelContainer.new()
	photo_frame.name = "PhotoFrame"
	photo_frame.custom_minimum_size = Vector2(340.0, 340.0)
	photo_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var photo_frame_style := StyleBoxFlat.new()
	photo_frame_style.bg_color = Color("#FFFFFF")
	photo_frame_style.border_color = Color("#E5E7EB")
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

	var text_col := VBoxContainer.new()
	text_col.name = "TextColumn"
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_col.add_theme_constant_override("separation", 12)
	columns.add_child(text_col)

	_modal_subtitle_label = Label.new()
	_modal_subtitle_label.name = "ModalSubtitle"
	_modal_subtitle_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_modal_subtitle_label.add_theme_font_size_override("font_size", 16)
	text_col.add_child(_modal_subtitle_label)

	_modal_title_label = Label.new()
	_modal_title_label.name = "ModalTitle"
	_modal_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_modal_title_label.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_modal_title_label.add_theme_font_size_override("font_size", 32)
	text_col.add_child(_modal_title_label)

	_modal_equation_badge = PanelContainer.new()
	_modal_equation_badge.name = "EquationBadge"
	_modal_equation_badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var eq_style := StyleBoxFlat.new()
	eq_style.bg_color = Color("#1F1B33")
	eq_style.border_color = Color("#73E6FF")
	eq_style.set_border_width_all(2)
	eq_style.set_corner_radius_all(8)
	eq_style.content_margin_left = 14
	eq_style.content_margin_right = 14
	eq_style.content_margin_top = 6
	eq_style.content_margin_bottom = 6
	_modal_equation_badge.add_theme_stylebox_override("panel", eq_style)
	_modal_equation_badge.visible = false
	text_col.add_child(_modal_equation_badge)

	# Fonte padrão do sistema preserva subscritos químicos e setas (₂, →, ↑)
	_modal_equation_label = Label.new()
	_modal_equation_label.name = "EquationLabel"
	_modal_equation_label.add_theme_font_size_override("font_size", 19)
	_modal_equation_label.add_theme_color_override("font_color", Color("#73E6FF"))
	_modal_equation_badge.add_child(_modal_equation_label)

	_modal_body_label = RichTextLabel.new()
	_modal_body_label.name = "ModalBodyLabel"
	_modal_body_label.bbcode_enabled = true
	_modal_body_label.fit_content = true
	_modal_body_label.scroll_active = false
	_modal_body_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_modal_body_label.add_theme_font_size_override("normal_font_size", 18)
	_modal_body_label.add_theme_font_size_override("bold_font_size", 18)
	_modal_body_label.add_theme_constant_override("line_separation", 4)
	text_col.add_child(_modal_body_label)


func _start_ambient_animations() -> void:
	# Batimento rápido e contínuo das asas da Fada Miriam (~0.10s por meio-ciclo)
	_kill_tween(_wing_left_tween)
	_wing_left_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_wing_left_tween.tween_property(_miriam_wing_left, "scale:x", 0.42, 0.10)
	_wing_left_tween.parallel().tween_property(_miriam_wing_left, "rotation_degrees", -10.0, 0.10)
	_wing_left_tween.parallel().tween_property(_miriam_wing_left, "self_modulate:a", 0.80, 0.10)
	_wing_left_tween.tween_property(_miriam_wing_left, "scale:x", 1.0, 0.10)
	_wing_left_tween.parallel().tween_property(_miriam_wing_left, "rotation_degrees", 8.0, 0.10)
	_wing_left_tween.parallel().tween_property(_miriam_wing_left, "self_modulate:a", 1.0, 0.10)

	_kill_tween(_wing_right_tween)
	_wing_right_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_wing_right_tween.tween_property(_miriam_wing_right, "scale:x", 0.42, 0.10)
	_wing_right_tween.parallel().tween_property(_miriam_wing_right, "rotation_degrees", 10.0, 0.10)
	_wing_right_tween.parallel().tween_property(_miriam_wing_right, "self_modulate:a", 0.80, 0.10)
	_wing_right_tween.tween_property(_miriam_wing_right, "scale:x", 1.0, 0.10)
	_wing_right_tween.parallel().tween_property(_miriam_wing_right, "rotation_degrees", -8.0, 0.10)
	_wing_right_tween.parallel().tween_property(_miriam_wing_right, "self_modulate:a", 1.0, 0.10)

	# Flutuação sutil de apoio no vão da janela
	_kill_tween(_miriam_float_tween)
	_miriam_float_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_miriam_float_tween.tween_property(_miriam_rig, "position:y", MIRIAM_RIG_POS.y - 1.5, 0.70)
	_miriam_float_tween.parallel().tween_property(_miriam_halo, "modulate:a", 0.24, 0.70)
	_miriam_float_tween.tween_property(_miriam_rig, "position:y", MIRIAM_RIG_POS.y + 1.5, 0.70)
	_miriam_float_tween.parallel().tween_property(_miriam_halo, "modulate:a", 0.14, 0.70)

	# Pulsação quente do fogo sob o caldeirão
	_kill_tween(_fire_tween)
	_fire_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_fire_tween.tween_property(_fire_glow, "modulate:a", 0.34, 0.55)
	_fire_tween.tween_property(_fire_glow, "modulate:a", 0.18, 0.55)


func _play_entry_fade_and_dialogue() -> void:
	_phase = Phase.DIALOGUE
	_play_btn.disabled = true
	_next_btn.disabled = true

	var fade_in := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.35)
	fade_in.tween_callback(func() -> void:
		_play_btn.disabled = false
		_next_btn.disabled = false
		_dialogue_controller.start_dialogue(DIALOGUE_LINES)
	)


func _on_dialogue_finished() -> void:
	if _phase == Phase.FINISHED:
		return
	_enter_experiment_phase()


func _enter_experiment_phase() -> void:
	_phase = Phase.EXPERIMENT
	_is_rereading = false
	_user_auto_play = false
	_update_play_pause_visual(false)

	# Oculta suavemente o botão Play/Pause
	_play_btn.disabled = true
	var hide_play := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hide_play.tween_property(_play_btn, "modulate:a", 0.0, 0.20)
	hide_play.tween_callback(func() -> void: _play_btn.visible = false)

	# Exibe e ativa o ícone circular roxo na bancada com animação pop
	_hint_btn.visible = true
	_hint_btn.disabled = false
	_hint_btn.scale = Vector2(0.75, 0.75)
	_hint_btn.modulate.a = 0.0
	var show_hint := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_hint.tween_property(_hint_btn, "scale", Vector2.ONE, 0.26)
	show_hint.tween_property(_hint_btn, "modulate:a", 1.0, 0.20)
	show_hint.chain().tween_callback(_start_hint_pulse)

	# Libera arraste dos materiais na bancada e releitura ao clicar na Fada Miriam
	_set_materials_interactive(true)
	_miriam_click_area.mouse_filter = Control.MOUSE_FILTER_STOP
	if are_all_experiments_completed():
		_apply_next_button_unlocked_visual()
	else:
		_apply_next_button_locked_visual()


func _start_hint_pulse() -> void:
	_kill_tween(_hint_pulse_tween)
	if not _hint_btn.visible:
		return
	_hint_pulse_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_hint_pulse_tween.tween_property(_hint_btn, "self_modulate", Color(1.12, 1.04, 1.18, 1.0), 0.75)
	_hint_pulse_tween.tween_property(_hint_btn, "self_modulate", Color.WHITE, 0.75)


func _set_materials_interactive(enabled: bool) -> void:
	var filter: Control.MouseFilter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
	for mat_id: String in _materials.keys():
		var item: Dictionary = _materials[mat_id] as Dictionary
		var node: Control = item["node"] as Control
		node.mouse_filter = filter


func _on_miriam_gui_input(event: InputEvent) -> void:
	if _phase != Phase.EXPERIMENT or _is_transitioning or (_info_modal and _info_modal.is_open()):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_miriam_click_area.accept_event()
		_start_dialogue_reread()


func _start_dialogue_reread() -> void:
	if _is_rereading:
		return
	_hide_hint_bubble()
	_phase = Phase.DIALOGUE
	_is_rereading = true
	_set_materials_interactive(false)
	_miriam_click_area.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_play_btn.visible = true
	_play_btn.modulate.a = 1.0
	_play_btn.disabled = false
	_apply_next_button_unlocked_visual()
	_dialogue_controller.start_dialogue(DIALOGUE_LINES)


func _abort_reread_if_active() -> void:
	if not _is_rereading:
		return
	if _dialogue_controller.is_active():
		_dialogue_controller.stop_dialogue(true)


func _on_hint_button_pressed() -> void:
	if _is_transitioning or _phase == Phase.REACTION_CUTSCENE or (_info_modal and _info_modal.is_open()):
		return
	_abort_reread_if_active()
	if _hint_bubble.visible:
		_hide_hint_bubble()
	else:
		_show_hint_bubble()


func _show_hint_bubble() -> void:
	_hint_bubble.apply_speaker("miriam")
	_hint_bubble.configure_geometry(
		HINT_BUBBLE_RECT,
		SpeechBubble.TailSide.BOTTOM,
		HINT_TAIL_TARGET,
		Rect2(Vector2.ZERO, DESIGN_SIZE)
	)
	var hint: String = HINT_TEXT_NONE
	if are_all_experiments_completed():
		hint = HINT_TEXT_ALL_DONE
	elif _hydrogen_obtained:
		hint = HINT_TEXT_NEED_SODIUM
	elif _sodium_hydroxide_obtained:
		hint = HINT_TEXT_NEED_ZINC
	_hint_bubble.show_text(hint, true)


func _hide_hint_bubble() -> void:
	if _hint_bubble and _hint_bubble.visible:
		_hint_bubble.close_bubble()


func _on_material_mouse_entered(mat_id: String) -> void:
	if _phase != Phase.EXPERIMENT or not _dragging_id.is_empty() or (_info_modal and _info_modal.is_open()):
		return
	_animate_material_scale(mat_id, Vector2(1.08, 1.08), 0.12)


func _on_material_mouse_exited(mat_id: String) -> void:
	if _dragging_id == mat_id:
		return
	_animate_material_scale(mat_id, Vector2.ONE, 0.12)


func _on_material_gui_input(event: InputEvent, mat_id: String) -> void:
	if _is_transitioning or _phase != Phase.EXPERIMENT or (_info_modal and _info_modal.is_open()):
		return

	var item: Dictionary = _materials[mat_id] as Dictionary
	var node: Control = item["node"] as Control

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mb := event as InputEventMouseButton
		if mb.pressed:
			if not _dragging_id.is_empty() and _dragging_id != mat_id:
				return
			node.accept_event()
			_abort_reread_if_active()
			_hide_hint_bubble()
			_start_material_drag(mat_id, mb.position)
		elif _dragging_id == mat_id:
			node.accept_event()
			_finish_material_drag(mat_id)
	elif event is InputEventMouseMotion and _dragging_id == mat_id:
		node.accept_event()
		_update_material_drag_position(mat_id)


func _start_material_drag(mat_id: String, local_offset: Vector2) -> void:
	var item: Dictionary = _materials[mat_id] as Dictionary
	var node: Control = item["node"] as Control

	_kill_material_move_tween(item)
	_dragging_id = mat_id
	_drag_grab_offset = local_offset
	node.z_index = 20
	node.move_to_front()
	_animate_material_scale(mat_id, Vector2(1.08, 1.08), 0.10)
	_update_material_drag_position(mat_id)


func _update_material_drag_position(mat_id: String) -> void:
	var item: Dictionary = _materials[mat_id] as Dictionary
	var node: Control = item["node"] as Control
	var item_size: Vector2 = item["size"] as Vector2
	var mouse_in_stage: Vector2 = _stage_root.get_local_mouse_position()

	var target_pos: Vector2 = mouse_in_stage - _drag_grab_offset
	target_pos.x = clampf(target_pos.x, 8.0, DESIGN_SIZE.x - item_size.x - 8.0)
	target_pos.y = clampf(target_pos.y, 16.0, DESIGN_SIZE.y - item_size.y - 8.0)
	node.position = target_pos

	var item_center: Vector2 = target_pos + item_size * 0.5
	var over: bool = CAULDRON_DROP_RECT.has_point(mouse_in_stage) or CAULDRON_DROP_RECT.has_point(item_center)
	_set_cauldron_drop_highlight(over)


func _finish_material_drag(mat_id: String) -> void:
	var item: Dictionary = _materials[mat_id] as Dictionary
	var node: Control = item["node"] as Control
	var item_size: Vector2 = item["size"] as Vector2
	var mouse_in_stage: Vector2 = _stage_root.get_local_mouse_position()
	var item_center: Vector2 = node.position + item_size * 0.5
	var dropped_on_cauldron: bool = CAULDRON_DROP_RECT.has_point(mouse_in_stage) or CAULDRON_DROP_RECT.has_point(item_center)

	_set_cauldron_drop_highlight(false)
	_dragging_id = ""

	if dropped_on_cauldron:
		_trigger_material_drop_sequence(mat_id)
	else:
		_return_material_to_origin(mat_id, 0.26)


func _set_cauldron_drop_highlight(active: bool) -> void:
	if _is_over_cauldron == active:
		return
	_is_over_cauldron = active
	if active:
		_water_drop_glow.visible = true
		var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_water_drop_glow, "modulate:a", 0.58, 0.14)
	else:
		var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(_water_drop_glow, "modulate:a", 0.0, 0.14)
		tw.tween_callback(func() -> void:
			if not _is_over_cauldron:
				_water_drop_glow.visible = false
		)


func _return_material_to_origin(mat_id: String, duration: float) -> void:
	var item: Dictionary = _materials[mat_id] as Dictionary
	var node: Control = item["node"] as Control
	var origin_pos: Vector2 = item["origin_pos"] as Vector2

	_kill_material_move_tween(item)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "position", origin_pos, duration)
	tw.tween_property(node, "scale", Vector2.ONE, 0.16)
	tw.tween_property(node, "modulate", Color.WHITE, 0.16)
	tw.chain().tween_callback(func() -> void: node.z_index = 2)
	item["move_tween"] = tw


func _trigger_material_drop_sequence(mat_id: String) -> void:
	var material_item: Dictionary = _materials[mat_id] as Dictionary
	var material_node: Control = material_item["node"] as Control
	var material_size: Vector2 = material_item["size"] as Vector2
	var hover_target: Vector2 = CAULDRON_WATER_CENTER - Vector2(material_size.x * 0.5, material_size.y + 8.0)

	_kill_material_move_tween(material_item)
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(material_node, "position", hover_target, 0.18)
	tw.tween_property(material_node, "scale", Vector2.ONE, 0.16)
	material_item["move_tween"] = tw

	_open_material_info_modal(mat_id)


func _open_material_info_modal(mat_id: String) -> void:
	var is_sodium: bool = mat_id == "sodium"
	_modal_stage = "sodium_info" if is_sodium else "zinc_info"
	var action_label: String = "Reagir no Caldeirão"
	if is_sodium and _sodium_hydroxide_obtained:
		action_label = "Ver Reação (NaOH)"
	elif not is_sodium and _hydrogen_obtained:
		action_label = "Ver Reação (H₂)"
	_show_experiment_card(
		PHOTO_SODIUM if is_sodium else PHOTO_ZINC,
		"Sódio (Na)" if is_sodium else "Zinco (Zn)",
		SODIUM_MODAL_BODY if is_sodium else ZINC_MODAL_BODY,
		action_label
	)


func _open_reaction_result_modal(mat_id: String) -> void:
	var is_sodium: bool = mat_id == "sodium"
	var obtained: bool = _sodium_hydroxide_obtained if is_sodium else _hydrogen_obtained
	var card_data: DiscoveryCardData = NAOH_CARD if is_sodium else HYDROGEN_CARD
	_modal_stage = "result"
	_result_material = mat_id
	if obtained:
		_result_state = ResultState.REVIEW
	elif GameState.is_discovered(card_data.id):
		_result_state = ResultState.READY_TO_FINALIZE
	else:
		_result_state = ResultState.AWAITING_COLLECTION
	var pending: bool = _result_state == ResultState.AWAITING_COLLECTION
	_show_experiment_card(
		PHOTO_NAOH if is_sodium else PHOTO_HYDROGEN,
		"Hidróxido de Sódio (NaOH)" if is_sodium else "Gás Hidrogênio (H₂)",
		NAOH_MODAL_BODY if is_sodium else HYDROGEN_MODAL_BODY,
		"Pegar carta" if pending else "Fechar",
		NAOH_EQUATION if is_sodium else HYDROGEN_EQUATION,
		_collect_card.bind(card_data) if pending else Callable()
	)


func _show_experiment_card(
	photo: Texture2D, title: String, body: String, action: String,
	equation: String = "", callback: Callable = Callable()
) -> void:
	var is_result: bool = not equation.is_empty()
	_experiment_content.show()
	_reward_content.hide()
	_set_modal_dismissible(not callback.is_valid())
	var preset: UITheme.WindowPreset = UITheme.WindowPreset.GOLDEN_DISCOVERY if is_result else UITheme.WindowPreset.LAB_CLEAN
	_info_modal.set_preset(preset)
	var palette: Dictionary = UITheme.get_preset_palette(preset)

	_modal_photo_rect.texture = photo
	_modal_subtitle_label.text = "Reação Química Aquecida" if is_result else "Elemento Químico Metálico"
	var subtitle_color: Color = palette["subtitle"] if is_result else Color("#6B21A8")
	_modal_subtitle_label.add_theme_color_override("font_color", subtitle_color)
	_modal_title_label.text = title
	_modal_title_label.add_theme_color_override("font_color", palette["title"])
	_modal_equation_label.text = equation
	_modal_equation_badge.visible = is_result
	_modal_body_label.text = body
	_modal_body_label.add_theme_color_override("default_color", palette["body"])

	_info_modal.clear_actions()
	_add_modal_action(action, callback)
	_info_modal.open_modal(true)
	_modal_action.grab_focus()


func _add_modal_action(label: String, callback: Callable = Callable()) -> void:
	_modal_action = _info_modal.add_action(label, callback, true, Vector2(240.0, 46.0), 19)
	_modal_action.focus_mode = Control.FOCUS_ALL


func _set_modal_dismissible(enabled: bool) -> void:
	_info_modal.close_on_escape = enabled
	_info_modal.close_on_backdrop_click = enabled
	_info_modal.set_show_close_button(enabled)


func _collect_card(card_data: DiscoveryCardData) -> void:
	if _modal_stage != "result" or _result_state != ResultState.AWAITING_COLLECTION:
		return
	_result_state = ResultState.REVEALING
	_modal_action.disabled = true
	GameState.discover(card_data.id)
	await get_tree().create_timer(0.10, false).timeout
	_info_modal.clear_actions()
	_experiment_content.hide()
	_reward_content.show()
	_discovery_card.reveal(card_data)


func _on_card_reveal_finished() -> void:
	_result_state = ResultState.READY_TO_FINALIZE
	_set_modal_dismissible(true)
	_add_modal_action("Fechar")
	_modal_action.grab_focus()


func _on_modal_closed() -> void:
	var closed_stage: String = _modal_stage
	_modal_stage = ""
	match closed_stage:
		"zinc_info":
			if _hydrogen_obtained:
				_open_reaction_result_modal("zinc")
			else:
				_play_cauldron_reaction_cutscene("zinc")
		"sodium_info":
			if _sodium_hydroxide_obtained:
				_open_reaction_result_modal("sodium")
			else:
				_play_cauldron_reaction_cutscene("sodium")
		"result":
			if _result_state == ResultState.READY_TO_FINALIZE:
				_finalize_discovery(_result_material)
			elif _result_state == ResultState.REVIEW:
				var item: Dictionary = _materials[_result_material] as Dictionary
				var material: Control = item["node"] as Control
				if not material.position.is_equal_approx(item["origin_pos"]):
					_return_material_to_origin(_result_material, 0.24)


func _play_cauldron_reaction_cutscene(mat_id: String) -> void:
	_phase = Phase.REACTION_CUTSCENE
	_set_materials_interactive(false)
	_miriam_click_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_btn.disabled = true

	var material_item: Dictionary = _materials[mat_id] as Dictionary
	var material_node: Control = material_item["node"] as Control
	var material_size: Vector2 = material_item["size"] as Vector2
	var submerge_pos: Vector2 = CAULDRON_WATER_CENTER - material_size * 0.5 + Vector2(0.0, 8.0)

	_kill_material_move_tween(material_item)
	_kill_tween(_fire_tween)
	_kill_tween(_reaction_tween)

	var is_sodium: bool = mat_id == "sodium"
	var submerged_color: Color = Color(1.0, 0.86, 0.45, 0.0) if is_sodium else Color(0.55, 0.92, 1.0, 0.0)
	var fire_peak_scale: Vector2 = Vector2(1.16, 1.16) if is_sodium else Vector2(1.14, 1.14)
	_reaction_flash_glow.visible = true
	_reaction_flash_glow.modulate = Color(1.0, 0.80, 0.32, 0.0) if is_sodium else Color(0.45, 0.95, 1.0, 0.0)
	_reaction_bubbles.color_ramp.colors = PackedColorArray([
		Color("#ffb70300") if is_sodium else Color("#6bf0ff00"),
		Color("#ffe680f2") if is_sodium else Color("#9ef9fff2"),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	_reaction_bubbles.amount = 60 if is_sodium else 54
	_reaction_bubbles.initial_velocity_min = 64.0 if is_sodium else 60.0
	_reaction_bubbles.initial_velocity_max = 144.0 if is_sodium else 138.0
	_reaction_bubbles.emitting = true

	_reaction_tween = create_tween().set_parallel(true)
	_reaction_tween.tween_property(material_node, "position", submerge_pos, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_reaction_tween.tween_property(material_node, "scale", Vector2(0.70, 0.70), 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_reaction_tween.tween_property(material_node, "modulate", submerged_color, 0.42).set_delay(0.18)
	_reaction_tween.tween_property(_fire_glow, "modulate:a", 0.84 if is_sodium else 0.78, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_reaction_tween.tween_property(_fire_glow, "scale", fire_peak_scale, 0.40).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_reaction_tween.tween_property(_reaction_flash_glow, "modulate:a", 0.78 if is_sodium else 0.72, 0.38).set_delay(0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_reaction_tween.tween_property(_reaction_flash_glow, "modulate:a", 0.22 if is_sodium else 0.18, 0.55).set_delay(0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_reaction_tween.tween_callback(_on_reaction_cutscene_finished.bind(mat_id)).set_delay(1.50)


func _on_reaction_cutscene_finished(mat_id: String) -> void:
	_reaction_flash_glow.visible = false
	_phase = Phase.EXPERIMENT
	_hint_btn.disabled = false
	_miriam_click_area.mouse_filter = Control.MOUSE_FILTER_STOP
	_set_materials_interactive(true)

	# Restaura pulso suave do fogo e reduz bolhas para borbulhar residual
	_fire_glow.scale = Vector2.ONE
	_kill_tween(_fire_tween)
	_fire_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_fire_tween.tween_property(_fire_glow, "modulate:a", 0.36, 0.55)
	_fire_tween.tween_property(_fire_glow, "modulate:a", 0.18, 0.55)

	_reaction_bubbles.amount = 18
	_reaction_bubbles.initial_velocity_min = 34.0
	_reaction_bubbles.initial_velocity_max = 72.0
	_reaction_bubbles.emitting = true

	_open_reaction_result_modal(mat_id)


func _finalize_discovery(mat_id: String) -> void:
	var item: Dictionary = _materials[mat_id] as Dictionary
	var first_completion: bool = not item["reacted"]
	item["reacted"] = true
	_last_reacted_material = mat_id
	_return_material_to_origin(mat_id, 0.24)

	if not first_completion:
		return

	var is_sodium: bool = mat_id == "sodium"
	if is_sodium:
		_sodium_hydroxide_obtained = true
	else:
		_hydrogen_obtained = true
	var gs: Node = get_node_or_null("/root/GameState")
	if gs:
		gs.call("add", "Na" if is_sodium else "H", 1 if is_sodium else 2)

	_cauldron_review_area.mouse_filter = Control.MOUSE_FILTER_STOP
	if are_all_experiments_completed():
		_unlock_next_button()


func _on_cauldron_review_gui_input(event: InputEvent) -> void:
	if _last_reacted_material.is_empty() or _phase != Phase.EXPERIMENT or _is_transitioning or (_info_modal and _info_modal.is_open()):
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_cauldron_review_area.accept_event()
		_hide_hint_bubble()
		_abort_reread_if_active()
		_open_material_info_modal(_last_reacted_material)


func _on_play_pause_pressed() -> void:
	if _is_transitioning or _phase != Phase.DIALOGUE:
		return
	_user_auto_play = not _user_auto_play
	_update_play_pause_visual(_user_auto_play)
	_dialogue_controller.set_auto_play(_user_auto_play)


func _on_controller_auto_play_changed(enabled: bool) -> void:
	if not enabled and _user_auto_play and not _is_transitioning and _phase == Phase.DIALOGUE and _dialogue_controller.is_active():
		call_deferred("_advance_after_auto_last_line")
		return
	_user_auto_play = enabled
	_update_play_pause_visual(enabled)


func _advance_after_auto_last_line() -> void:
	if _is_transitioning or _phase != Phase.DIALOGUE or not _dialogue_controller.is_active():
		return
	_dialogue_controller.advance()


func _update_play_pause_visual(enabled: bool) -> void:
	if enabled:
		_play_icon_rect.texture = ICON_PAUSE
		_play_btn.tooltip_text = "Pausar reprodução automática"
	else:
		_play_icon_rect.texture = ICON_PLAY
		_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"


func _on_next_pressed() -> void:
	if _is_transitioning:
		return
	if _phase == Phase.DIALOGUE:
		_dialogue_controller.advance()
		return
	if _phase != Phase.EXPERIMENT or _info_modal.is_open():
		return

	if not are_all_experiments_completed():
		_shake_next_button()
		_show_hint_bubble()
		return

	_transition_to_next_scene()


func _apply_next_button_locked_visual() -> void:
	_next_btn.tooltip_text = "Conclua os dois experimentos no caldeirão para avançar"
	_next_btn.add_theme_color_override("font_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_NEXT_LOCKED_TEXT)
	_next_btn.add_theme_stylebox_override("normal", _next_locked_style)
	_next_btn.add_theme_stylebox_override("hover", _next_locked_style)
	_next_btn.add_theme_stylebox_override("pressed", _next_locked_style)
	_next_btn.add_theme_stylebox_override("focus", _next_locked_style)


func _apply_next_button_unlocked_visual() -> void:
	_next_btn.tooltip_text = "Avançar"
	_next_btn.add_theme_color_override("font_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_INK_DARK)
	_next_btn.add_theme_stylebox_override("normal", _next_unlocked_normal_style)
	_next_btn.add_theme_stylebox_override("hover", _next_unlocked_hover_style)
	_next_btn.add_theme_stylebox_override("pressed", _next_unlocked_hover_style)
	_next_btn.add_theme_stylebox_override("focus", _next_unlocked_normal_style)


func _unlock_next_button() -> void:
	_apply_next_button_unlocked_visual()
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_next_btn, "scale", Vector2(1.12, 1.12), 0.16)
	tw.tween_property(_next_btn, "scale", Vector2.ONE, 0.14)


func _shake_next_button() -> void:
	_kill_tween(_next_shake_tween)
	var base_x: float = NEXT_BUTTON_RECT.position.x
	_next_btn.position.x = base_x
	_next_shake_tween = create_tween().set_trans(Tween.TRANS_SINE)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x - 7.0, 0.05)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x + 7.0, 0.06)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x - 4.0, 0.05)
	_next_shake_tween.tween_property(_next_btn, "position:x", base_x, 0.05)


func _transition_to_next_scene() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_phase = Phase.FINISHED
	_play_btn.disabled = true
	_next_btn.disabled = true
	_hint_btn.disabled = true
	_set_materials_interactive(false)
	_hide_hint_bubble()

	var fade_out := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fade_out.tween_property(_fade_rect, "color:a", 1.0, 0.40)
	fade_out.tween_callback(func() -> void:
		get_tree().change_scene_to_file(NEXT_SCENE)
	)


func _animate_material_scale(mat_id: String, target_scale: Vector2, duration: float) -> void:
	var item: Dictionary = _materials[mat_id] as Dictionary
	var node: Control = item["node"] as Control
	var old_tw: Tween = item["hover_tween"] as Tween
	if old_tw and old_tw.is_valid():
		old_tw.kill()
	var tw := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", target_scale, duration)
	item["hover_tween"] = tw


func _kill_material_move_tween(item: Dictionary) -> void:
	var old_tw: Tween = item["move_tween"] as Tween
	if old_tw and old_tw.is_valid():
		old_tw.kill()
	item["move_tween"] = null


func _create_glow_rect(
	node_name: String,
	tex: Texture2D,
	mat: Material,
	center_pos: Vector2,
	rect_size: Vector2,
	tint: Color
) -> TextureRect:
	var rect := TextureRect.new()
	rect.name = node_name
	rect.texture = tex
	rect.material = mat
	rect.modulate = tint
	rect.position = center_pos - rect_size * 0.5
	rect.size = rect_size
	rect.pivot_offset = rect_size * 0.5
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _create_radial_puff_texture(tex_size: int = 32) -> ImageTexture:
	var img := Image.create(tex_size, tex_size, false, Image.FORMAT_RGBA8)
	var half: float = float(tex_size) * 0.5
	for y: int in range(tex_size):
		for x: int in range(tex_size):
			var dx: float = (float(x) + 0.5 - half) / half
			var dy: float = (float(y) + 0.5 - half) / half
			var d: float = clampf(sqrt(dx * dx + dy * dy), 0.0, 1.0)
			var alpha: float = pow(1.0 - d, 1.8)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(img)


func _kill_tween(tw: Tween) -> void:
	if tw and tw.is_valid():
		tw.kill()


## Helpers públicos para inspeção e testes automatizados
func get_phase() -> Phase:
	return _phase


func is_hydrogen_obtained() -> bool:
	return _hydrogen_obtained


func is_sodium_hydroxide_obtained() -> bool:
	return _sodium_hydroxide_obtained


func are_all_experiments_completed() -> bool:
	return _hydrogen_obtained and _sodium_hydroxide_obtained
