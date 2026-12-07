class_name MendeleevArrivalIntro
extends Control

## Sexta Tela: Chegada de Hidra à Sala do Mago Mendeleev e Início da Jornada (Decisão 007).
## Inicia com coreografia de abertura por portal mágico (~1.8s) materializando Hidra
## na cadeira da oficina e conduz as 20 falas de file.txt antes de ir para miriam_reunion_intro.tscn.

enum Phase {
	PORTAL_INTRO,
	DIALOGUE,
	FINISHED,
}

const NEXT_SCENE: String = "res://scenes/intro/miriam_reunion_intro.tscn"
const DESIGN_SIZE := Vector2(1280.0, 720.0)

const BG_TEX: Texture2D = preload("res://assets/sprites/intro/mendeleev_arrival/mendeleev_room_bg.png")
const HIDRA_TEX: Texture2D = preload("res://assets/sprites/intro/mendeleev_arrival/hidra_mage_layer.png")
const ANOMALY_SHADER: Shader = preload("res://assets/shaders/spatial_anomaly.gdshader")

const ICON_PLAY: Texture2D = preload("res://assets/sprites/intro/icon_play.svg")
const ICON_PAUSE: Texture2D = preload("res://assets/sprites/intro/icon_pause.svg")

# Posição exata (1280x720) do recorte da Hidra aprendiz sobre mendeleev_room_bg.png
const HIDRA_LAYER_POS := Vector2(125.0, 221.0)
const HIDRA_CENTER_DESIGN := Vector2(305.0, 445.0)
const CAULDRON_ORIGIN := Vector2(644.0, 316.0)
const GRIMOIRE_CENTER := Vector2(530.0, 636.0)

const CANDLE_POSITIONS: Array[Vector2] = [
	Vector2(35.0, 444.0),
	Vector2(783.0, 30.0),
	Vector2(1118.0, 12.0),
	Vector2(1235.0, 188.0),
]

const COLOR_STAGE_BACKDROP := Color("#2B163B")
const COLOR_ENTRY_DARK := Color("#1A0B2E")
const COLOR_ENTRY_AMBER := Color("#FFB347")
const COLOR_PORTAL_VIOLET := Color("#A855F7")
const COLOR_PORTAL_CYAN := Color("#73E6FF")
const COLOR_FLASH_WARM := Color("#FFF3E0")
const COLOR_FLASH_VIOLET := Color("#C084FC")

const COLOR_PLAY_NORMAL_BG := Color("#7B00B0")
const COLOR_PLAY_HOVER_BG := Color("#A21EE0")
const COLOR_NEXT_NORMAL_BG := Color("#98F5FF")
const COLOR_NEXT_HOVER_BG := Color("#C9FBFF")
const COLOR_INK_DARK := Color("#141020")

const PLAY_BUTTON_RECT := Rect2(1034.0, 60.0, 54.0, 54.0)
const NEXT_BUTTON_RECT := Rect2(1042.0, 594.0, 206.0, 48.0)

# Geometria padrão dos balões em 1280x720 (sem cobrir os rostos nem o Play/Pause)
const HIDRA_TAIL_TARGET := Vector2(292.0, 236.0)
const HIDRA_RECT_SHORT := Rect2(36.0, 54.0, 520.0, 148.0)
const HIDRA_RECT_MEDIUM := Rect2(32.0, 32.0, 610.0, 180.0)
const HIDRA_RECT_TALL := Rect2(32.0, 22.0, 660.0, 196.0)

const MENDELEEV_TAIL_TARGET := Vector2(884.0, 196.0)
const MENDELEEV_RECT_SHORT := Rect2(290.0, 48.0, 540.0, 150.0)
const MENDELEEV_RECT_MEDIUM := Rect2(246.0, 32.0, 584.0, 188.0)
const MENDELEEV_RECT_TALL := Rect2(236.0, 24.0, 594.0, 212.0)

## Roteiro completo das 20 falas da chegada à oficina do Mago Mendeleev (file.txt)
const DIALOGUE_LINES: Array[Dictionary] = [
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Nossa! Como eu vim parar aqui? Que roupas são essas? E quem é o senhor?",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Garotinha, você está diante do mago mais poderoso do Reino de Quimagic! Sou Mendeleev, o Mago dos Elementos! Estou criando uma tabela que, um dia, poderá mudar o rumo de toda a ciência!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Pera aí... O senhor está falando da Tabela Periódica?!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Tabela Periódica? Como você sabe o nome que eu pretendia dar à minha grande criação?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Eu sei que alguns elementos químicos apresentam propriedades semelhantes! Por exemplo, o lítio, o sódio e o potássio são metais que reagem com a água. E o flúor e o cloro também possuem características parecidas!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Impressionante! Você só pode ser uma feiticeira com grandes conhecimentos sobre os elementos!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Na verdade, eu era monitora de Química na escola! Ajudava a professora Miriam no laboratório. Até que resolvi fazer um experimento químico... que deu meio errado.",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Você fez um experimento sem a orientação de seu mentor, o alquimista responsável?!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "É que... sabe como é... ela não ia deixar!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Pelos elementos! Você mexeu com as forças do espaço-tempo! Isso pode ter alterado o futuro da ciência! Mas como vamos fazer você voltar para sua época?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Pera! Deve existir algum livro por aqui que possa nos ajudar a entender o que aconteceu!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Vamos consultar o antigo Grimório das Poções! Aqui... na primeira página... Poção da Travessia Temporal! Você mexeu com um líquido alaranjado altamente tóxico, não foi?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Sim... mexi!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Aqui está escrito: \"Aquele que provocar esta reação será transportado para o momento em que sua ajuda será essencial para solucionar um dos grandes desafios da humanidade.\"",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Então... quer dizer que eu vim parar aqui por algum motivo?",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Exatamente! Você foi trazida para me ajudar a completar a Tabela Periódica! Quando conseguirmos restaurar o equilíbrio dos elementos, talvez você consiga retornar à sua realidade!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Espera! E a professora Miriam? Ela também veio parar aqui!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Sim! Pelo que entendi, ela está em outro lugar do reino e será sua companheira nessa jornada. Inclusive, ela já está preparando sua primeira missão: encontrar uma maneira de liberar o hidrogênio!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Então vamos nessa! Precisamos descobrir como voltar para casa!",
	},
	{
		"speaker": "mendeleev",
		"rect": MENDELEEV_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MENDELEEV_TAIL_TARGET,
		"text": "Que comece a jornada, jovem alquimista!",
	},
]

var _safe_frame: Control
var _stage_root: Control
var _hidra_layer: TextureRect
var _portal_back_glow: TextureRect
var _cauldron_sparks: CPUParticles2D
var _portal_swirl_particles: CPUParticles2D
var _grimoire_pulse_glow: TextureRect
var _cauldron_pulse_glow: TextureRect

var _anomaly_rect: ColorRect
var _anomaly_mat: ShaderMaterial
var _chair_flash_rect: TextureRect
var _entry_overlay: Control
var _entry_dark_rect: ColorRect
var _entry_amber_rect: TextureRect

var _dialogue_controller: DialogueController
var _play_btn: Button
var _play_icon_rect: TextureRect
var _next_btn: Button
var _fade_rect: ColorRect

var _phase: Phase = Phase.PORTAL_INTRO
var _user_auto_play: bool = false
var _is_transitioning: bool = false

var _intro_tween: Tween
var _grimoire_tween: Tween
var _candle_tweens: Array[Tween] = []


func _ready() -> void:
	_build_ui()
	resized.connect(_sync_stage_transform)
	_sync_stage_transform()
	_play_portal_arrival_intro()


func _sync_stage_transform() -> void:
	if _safe_frame == null:
		return
	var vp_size: Vector2 = size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = get_viewport_rect().size
	var scale_factor: float = minf(vp_size.x / DESIGN_SIZE.x, vp_size.y / DESIGN_SIZE.y)
	_safe_frame.scale = Vector2(scale_factor, scale_factor)
	_safe_frame.position = (vp_size - DESIGN_SIZE * scale_factor) * 0.5

	if _anomaly_mat:
		var safe_vp := Vector2(maxf(vp_size.x, 1.0), maxf(vp_size.y, 1.0))
		var hidra_screen: Vector2 = _safe_frame.position + HIDRA_CENTER_DESIGN * scale_factor
		_anomaly_mat.set_shader_parameter("hidra_uv", hidra_screen / safe_vp)
		_anomaly_mat.set_shader_parameter("viewport_aspect", Vector2(safe_vp.x / safe_vp.y, 1.0))


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	# 1. Backdrop roxo-escuro nas margens fora de 16:9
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

	# 2a. Fundo limpo da oficina do Mago Mendeleev com cadeira vazia à esquerda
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

	# 2b. Halo luminoso atrás da cadeira durante a abertura do portal
	_portal_back_glow = _create_glow_rect(
		"PortalBackGlow",
		puff_tex,
		add_mat,
		HIDRA_CENTER_DESIGN,
		Vector2(420.0, 420.0),
		Color(COLOR_PORTAL_VIOLET.r, COLOR_PORTAL_VIOLET.g, COLOR_PORTAL_VIOLET.b, 0.0)
	)
	_portal_back_glow.visible = false
	_stage_root.add_child(_portal_back_glow)

	# 2c. Camada separada da Hidra aprendiz (oculta até a materialização)
	_hidra_layer = TextureRect.new()
	_hidra_layer.name = "HidraMageLayer"
	_hidra_layer.texture = HIDRA_TEX
	_hidra_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hidra_layer.position = HIDRA_LAYER_POS
	_hidra_layer.size = HIDRA_TEX.get_size()
	_hidra_layer.pivot_offset = _hidra_layer.size * 0.5
	_hidra_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hidra_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_hidra_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hidra_layer.visible = false
	_stage_root.add_child(_hidra_layer)

	# 2d. Camada ambiente (fagulhas do caldeirão, velas e pulso do grimório)
	_build_ambient_layer(puff_tex, add_mat)

	# 3. Camada do portal e entrada mágica
	_build_portal_layer(puff_tex, add_mat)

	# 4. Camada de UI sempre nítida acima de shaders e efeitos
	var ui_overlay := Control.new()
	ui_overlay.name = "UiOverlay"
	ui_overlay.position = Vector2.ZERO
	ui_overlay.size = DESIGN_SIZE
	ui_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(ui_overlay)

	_dialogue_controller = DialogueController.new()
	_dialogue_controller.name = "DialogueController"
	_dialogue_controller.anchor_mode = DialogueController.AnchorMode.SCREEN_RECT
	_dialogue_controller.hide_bubble_on_finish = true
	_dialogue_controller.line_changed.connect(_on_dialogue_line_changed)
	_dialogue_controller.auto_play_changed.connect(_on_controller_auto_play_changed)
	_dialogue_controller.dialogue_finished.connect(_transition_to_world)
	ui_overlay.add_child(_dialogue_controller)

	_build_play_pause_button(ui_overlay)
	_build_next_button(ui_overlay)

	_play_btn.disabled = true
	_next_btn.disabled = true

	# 5. Fade escuro para transição final
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeOverlay"
	_fade_rect.z_index = 100
	_fade_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)


func _build_ambient_layer(puff_tex: ImageTexture, add_mat: CanvasItemMaterial) -> void:
	var ambient := Control.new()
	ambient.name = "AmbientLayer"
	ambient.position = Vector2.ZERO
	ambient.size = DESIGN_SIZE
	ambient.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(ambient)

	# Fagulhas mágicas leves subindo continuamente do caldeirão central
	_cauldron_sparks = CPUParticles2D.new()
	_cauldron_sparks.name = "CauldronSparks"
	_cauldron_sparks.position = CAULDRON_ORIGIN
	_cauldron_sparks.texture = puff_tex
	_cauldron_sparks.material = add_mat
	_cauldron_sparks.amount = 14
	_cauldron_sparks.lifetime = 2.0
	_cauldron_sparks.preprocess = 0.8
	_cauldron_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_cauldron_sparks.emission_rect_extents = Vector2(56.0, 12.0)
	_cauldron_sparks.direction = Vector2(0.0, -1.0)
	_cauldron_sparks.spread = 22.0
	_cauldron_sparks.gravity = Vector2(0.0, -10.0)
	_cauldron_sparks.initial_velocity_min = 14.0
	_cauldron_sparks.initial_velocity_max = 32.0
	_cauldron_sparks.scale_amount_min = 0.14
	_cauldron_sparks.scale_amount_max = 0.30
	var cauldron_grad := Gradient.new()
	cauldron_grad.colors = PackedColorArray([
		Color(0.75, 0.45, 1.0, 0.0),
		Color(0.88, 0.42, 1.0, 0.55),
		Color(0.55, 0.88, 1.0, 0.0),
	])
	cauldron_grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	_cauldron_sparks.color_ramp = cauldron_grad
	ambient.add_child(_cauldron_sparks)

	# Brilho suave pulsante nas chamas das 4 velas da oficina
	for idx: int in range(CANDLE_POSITIONS.size()):
		var candle_pos: Vector2 = CANDLE_POSITIONS[idx]
		var glow := _create_glow_rect(
			"CandleGlow_%d" % idx,
			puff_tex,
			add_mat,
			candle_pos,
			Vector2(76.0, 76.0),
			Color(1.0, 0.80, 0.34, 0.18)
		)
		ambient.add_child(glow)
		var tw := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(glow, "modulate:a", 0.30, 0.85 + float(idx) * 0.14)
		tw.tween_property(glow, "modulate:a", 0.14, 0.85 + float(idx) * 0.14)
		_candle_tweens.append(tw)

	# Pulso roxo-dourado para o Grimório e o caldeirão durante a consulta (Falas 12 a 14)
	_grimoire_pulse_glow = _create_glow_rect(
		"GrimoirePulseGlow",
		puff_tex,
		add_mat,
		GRIMOIRE_CENTER,
		Vector2(360.0, 190.0),
		Color(0.95, 0.72, 1.0, 0.0)
	)
	_grimoire_pulse_glow.visible = false
	ambient.add_child(_grimoire_pulse_glow)

	_cauldron_pulse_glow = _create_glow_rect(
		"CauldronPulseGlow",
		puff_tex,
		add_mat,
		CAULDRON_ORIGIN,
		Vector2(280.0, 220.0),
		Color(1.0, 0.78, 0.35, 0.0)
	)
	_cauldron_pulse_glow.visible = false
	ambient.add_child(_cauldron_pulse_glow)


func _build_portal_layer(puff_tex: ImageTexture, add_mat: CanvasItemMaterial) -> void:
	# Shader de distorção espacial focado exclusivamente na cadeira da esquerda
	_anomaly_mat = ShaderMaterial.new()
	_anomaly_mat.shader = ANOMALY_SHADER
	_anomaly_mat.set_shader_parameter("single_focus", 1.0)
	_anomaly_mat.set_shader_parameter("intensity", 0.0)
	_anomaly_mat.set_shader_parameter("convergence", 0.0)
	_anomaly_mat.set_shader_parameter("glow_tint", COLOR_PORTAL_VIOLET)

	_anomaly_rect = ColorRect.new()
	_anomaly_rect.name = "SpatialAnomalyRect"
	_anomaly_rect.position = Vector2.ZERO
	_anomaly_rect.size = DESIGN_SIZE
	_anomaly_rect.color = Color.WHITE
	_anomaly_rect.material = _anomaly_mat
	_anomaly_rect.visible = false
	_anomaly_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_anomaly_rect)

	# Partículas mágicas violeta-ciano convergindo/subindo em espiral na cadeira
	_portal_swirl_particles = CPUParticles2D.new()
	_portal_swirl_particles.name = "PortalSwirlParticles"
	_portal_swirl_particles.position = HIDRA_CENTER_DESIGN + Vector2(0.0, 24.0)
	_portal_swirl_particles.texture = puff_tex
	_portal_swirl_particles.material = add_mat
	_portal_swirl_particles.emitting = false
	_portal_swirl_particles.amount = 48
	_portal_swirl_particles.lifetime = 0.85
	_portal_swirl_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	_portal_swirl_particles.emission_sphere_radius = 128.0
	_portal_swirl_particles.direction = Vector2(0.0, -1.0)
	_portal_swirl_particles.spread = 180.0
	_portal_swirl_particles.gravity = Vector2(0.0, -140.0)
	_portal_swirl_particles.initial_velocity_min = 24.0
	_portal_swirl_particles.initial_velocity_max = 78.0
	_portal_swirl_particles.orbit_velocity_min = 0.65
	_portal_swirl_particles.orbit_velocity_max = 1.25
	_portal_swirl_particles.radial_accel_min = -180.0
	_portal_swirl_particles.radial_accel_max = -90.0
	_portal_swirl_particles.scale_amount_min = 0.16
	_portal_swirl_particles.scale_amount_max = 0.45
	var swirl_grad := Gradient.new()
	swirl_grad.colors = PackedColorArray([
		Color(COLOR_PORTAL_VIOLET.r, COLOR_PORTAL_VIOLET.g, COLOR_PORTAL_VIOLET.b, 0.0),
		Color(COLOR_PORTAL_CYAN.r, COLOR_PORTAL_CYAN.g, COLOR_PORTAL_CYAN.b, 0.95),
		Color(1.0, 0.96, 1.0, 0.0),
	])
	swirl_grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	_portal_swirl_particles.color_ramp = swirl_grad
	_safe_frame.add_child(_portal_swirl_particles)

	# Microclarão local sobre a cadeira no instante da materialização
	_chair_flash_rect = _create_glow_rect(
		"ChairFlashRect",
		puff_tex,
		add_mat,
		HIDRA_CENTER_DESIGN,
		Vector2(480.0, 480.0),
		Color(COLOR_FLASH_WARM.r, COLOR_FLASH_WARM.g, COLOR_FLASH_WARM.b, 0.0)
	)
	_chair_flash_rect.visible = false
	_safe_frame.add_child(_chair_flash_rect)

	# Overlay inicial conectando o clarão escuro/âmbar da Decisão 006
	_entry_overlay = Control.new()
	_entry_overlay.name = "EntryFlashOverlay"
	_entry_overlay.position = Vector2.ZERO
	_entry_overlay.size = DESIGN_SIZE
	_entry_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_entry_overlay)

	_entry_dark_rect = ColorRect.new()
	_entry_dark_rect.name = "EntryDarkBase"
	_entry_dark_rect.position = Vector2.ZERO
	_entry_dark_rect.size = DESIGN_SIZE
	_entry_dark_rect.color = COLOR_ENTRY_DARK
	_entry_dark_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_entry_overlay.add_child(_entry_dark_rect)

	_entry_amber_rect = _create_glow_rect(
		"EntryAmberGlow",
		puff_tex,
		add_mat,
		DESIGN_SIZE * 0.5,
		Vector2(1480.0, 1080.0),
		Color(COLOR_ENTRY_AMBER.r, COLOR_ENTRY_AMBER.g, COLOR_ENTRY_AMBER.b, 0.65)
	)
	_entry_overlay.add_child(_entry_amber_rect)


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


func _build_play_pause_button(parent_layer: Control) -> void:
	_play_btn = Button.new()
	_play_btn.name = "PlayPauseButton"
	_play_btn.position = PLAY_BUTTON_RECT.position
	_play_btn.size = PLAY_BUTTON_RECT.size
	_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"

	var radius: int = int(round(PLAY_BUTTON_RECT.size.x * 0.5))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = COLOR_PLAY_NORMAL_BG
	normal_style.border_color = Color.WHITE
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(radius)
	normal_style.anti_aliasing = true
	normal_style.anti_aliasing_size = 1.0
	normal_style.shadow_color = Color(0.06, 0.0, 0.14, 0.38)
	normal_style.shadow_size = 4
	normal_style.shadow_offset = Vector2(0, 2)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = COLOR_PLAY_HOVER_BG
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

	_next_btn.add_theme_font_override("font", UITheme.PIXEL_FONT)
	_next_btn.add_theme_font_size_override("font_size", 27)
	_next_btn.add_theme_color_override("font_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_hover_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_pressed_color", COLOR_INK_DARK)
	_next_btn.add_theme_color_override("font_focus_color", COLOR_INK_DARK)

	var pill_radius: int = int(round(NEXT_BUTTON_RECT.size.y * 0.5))
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = COLOR_NEXT_NORMAL_BG
	normal_style.border_color = COLOR_INK_DARK
	normal_style.set_border_width_all(3)
	normal_style.set_corner_radius_all(pill_radius)
	normal_style.anti_aliasing = true
	normal_style.anti_aliasing_size = 1.0
	normal_style.shadow_color = Color(0.08, 0.04, 0.16, 0.28)
	normal_style.shadow_size = 5
	normal_style.shadow_offset = Vector2(0, 3)

	var hover_style := normal_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = COLOR_NEXT_HOVER_BG
	hover_style.shadow_color = Color(0.25, 0.85, 0.95, 0.42)

	_next_btn.add_theme_stylebox_override("normal", normal_style)
	_next_btn.add_theme_stylebox_override("hover", hover_style)
	_next_btn.add_theme_stylebox_override("pressed", hover_style)
	_next_btn.add_theme_stylebox_override("focus", normal_style)

	UITheme.apply_button_juiciness(_next_btn, 1.08, 0.95, Color.WHITE)
	_next_btn.pressed.connect(_on_next_pressed)
	parent_layer.add_child(_next_btn)


func _play_portal_arrival_intro() -> void:
	_phase = Phase.PORTAL_INTRO
	_kill_tween(_intro_tween)

	_hidra_layer.visible = false
	_hidra_layer.position = HIDRA_LAYER_POS + Vector2(0.0, -10.0)
	_hidra_layer.scale = Vector2(0.82, 0.82)
	_hidra_layer.self_modulate = Color(2.2, 1.85, 2.6, 1.0)

	_portal_back_glow.visible = true
	_portal_back_glow.modulate.a = 0.0
	_anomaly_rect.visible = true
	_anomaly_mat.set_shader_parameter("intensity", 0.0)
	_anomaly_mat.set_shader_parameter("convergence", 0.15)
	_chair_flash_rect.visible = true
	_chair_flash_rect.modulate.a = 0.0

	_intro_tween = create_tween().set_parallel(true)

	# 0.00s - 0.35s: Clarão de transição abre revelando a oficina com a cadeira vazia
	_intro_tween.tween_property(_entry_overlay, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_callback(func() -> void: _entry_overlay.visible = false).set_delay(0.36)

	# 0.25s - 1.05s: Vórtice do portal na cadeira
	_intro_tween.tween_callback(func() -> void: _portal_swirl_particles.emitting = true).set_delay(0.25)
	_intro_tween.tween_property(_portal_back_glow, "modulate:a", 0.82, 0.45).set_delay(0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_method(_set_anomaly_intensity, 0.0, 0.95, 0.55).set_delay(0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_method(_set_anomaly_convergence, 0.15, 0.78, 0.65).set_delay(0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 0.75s - 1.35s: Microclarão local + materialização elástica da Hidra na cadeira
	_intro_tween.tween_property(_chair_flash_rect, "modulate:a", 0.92, 0.14).set_delay(0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_callback(_reveal_hidra_from_portal).set_delay(0.78)
	_intro_tween.tween_property(_chair_flash_rect, "modulate:a", 0.0, 0.46).set_delay(0.89).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# 1.35s - 1.80s: Estabilização da oficina e início da Fala 1
	_intro_tween.tween_callback(func() -> void: _portal_swirl_particles.emitting = false).set_delay(1.28)
	_intro_tween.tween_property(_portal_back_glow, "modulate:a", 0.0, 0.42).set_delay(1.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_method(_set_anomaly_intensity, 0.95, 0.0, 0.42).set_delay(1.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_method(_set_anomaly_convergence, 0.78, 0.0, 0.42).set_delay(1.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_intro_tween.tween_callback(_on_portal_intro_finished).set_delay(1.80)


func _reveal_hidra_from_portal() -> void:
	_hidra_layer.visible = true
	var mat_tween := create_tween().set_parallel(true)
	mat_tween.tween_property(_hidra_layer, "scale", Vector2(1.03, 1.03), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	mat_tween.tween_property(_hidra_layer, "scale", Vector2.ONE, 0.18).set_delay(0.34).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	mat_tween.tween_property(_hidra_layer, "position:y", HIDRA_LAYER_POS.y, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	mat_tween.tween_property(_hidra_layer, "self_modulate", Color.WHITE, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _on_portal_intro_finished() -> void:
	_anomaly_rect.visible = false
	_anomaly_mat.set_shader_parameter("intensity", 0.0)
	_anomaly_mat.set_shader_parameter("convergence", 0.0)
	_portal_back_glow.visible = false
	_chair_flash_rect.visible = false
	_portal_swirl_particles.emitting = false

	_phase = Phase.DIALOGUE
	_play_btn.disabled = false
	_next_btn.disabled = false
	_dialogue_controller.start_dialogue(DIALOGUE_LINES)


func _on_dialogue_line_changed(index: int, _line_data: Dictionary) -> void:
	if _phase != Phase.DIALOGUE:
		return

	# Falas 12 a 14 (índices 11..13): consulta ao Grimório das Poções com pulso roxo-dourado
	if index == 11:
		_start_grimoire_pulse()
	elif index == 14:
		_stop_grimoire_pulse()


func _start_grimoire_pulse() -> void:
	_kill_tween(_grimoire_tween)
	_grimoire_pulse_glow.visible = true
	_cauldron_pulse_glow.visible = true
	_grimoire_pulse_glow.modulate.a = 0.0
	_cauldron_pulse_glow.modulate.a = 0.0

	_grimoire_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_grimoire_tween.tween_property(_grimoire_pulse_glow, "modulate:a", 0.36, 0.65)
	_grimoire_tween.parallel().tween_property(_cauldron_pulse_glow, "modulate:a", 0.28, 0.65)
	_grimoire_tween.tween_property(_grimoire_pulse_glow, "modulate:a", 0.14, 0.65)
	_grimoire_tween.parallel().tween_property(_cauldron_pulse_glow, "modulate:a", 0.10, 0.65)


func _stop_grimoire_pulse() -> void:
	_kill_tween(_grimoire_tween)
	if not _grimoire_pulse_glow.visible:
		return
	var fade_out := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_out.tween_property(_grimoire_pulse_glow, "modulate:a", 0.0, 0.35)
	fade_out.tween_property(_cauldron_pulse_glow, "modulate:a", 0.0, 0.35)
	fade_out.chain().tween_callback(func() -> void:
		_grimoire_pulse_glow.visible = false
		_cauldron_pulse_glow.visible = false
	)


func _on_next_pressed() -> void:
	if _is_transitioning or _phase != Phase.DIALOGUE:
		return
	_dialogue_controller.advance()


func _on_play_pause_pressed() -> void:
	if _is_transitioning or _phase != Phase.DIALOGUE:
		return
	_user_auto_play = not _user_auto_play
	_update_play_pause_visual(_user_auto_play)
	_dialogue_controller.set_auto_play(_user_auto_play)


func _on_controller_auto_play_changed(enabled: bool) -> void:
	# Preserva continuidade ao concluir a última fala em modo automático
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


func _transition_to_world() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_phase = Phase.FINISHED
	_user_auto_play = false
	_update_play_pause_visual(false)
	_next_btn.disabled = true
	_play_btn.disabled = true
	_stop_grimoire_pulse()
	_cauldron_sparks.emitting = false
	for tw: Tween in _candle_tweens:
		_kill_tween(tw)
	_candle_tweens.clear()

	var end_tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	end_tween.tween_property(_fade_rect, "color:a", 1.0, 0.45)
	end_tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(NEXT_SCENE)
	)


func _set_anomaly_intensity(value: float) -> void:
	if _anomaly_mat:
		_anomaly_mat.set_shader_parameter("intensity", value)


func _set_anomaly_convergence(value: float) -> void:
	if _anomaly_mat:
		_anomaly_mat.set_shader_parameter("convergence", value)


func _kill_tween(tw: Tween) -> void:
	if tw and tw.is_valid():
		tw.kill()
