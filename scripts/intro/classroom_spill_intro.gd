class_name ClassroomSpillIntro
extends Control

## Quinta Tela: Acidente com Dicromato de Amônio e Transporte Mágico na Sala de Aula (Decisão 006).
## Conduz as 18 falas de falas.txt com 5 estágios audiovisuais progressivos (vapor, fumaça,
## luz alaranjada, levitação antigravidade, distorção espacial e clarão de desaparecimento).

enum Phase {
	PRE_FLASH,
	FLASH_CUTSCENE,
	POST_FLASH,
	FINISHED,
}

const NEXT_SCENE: String = "res://scenes/intro/mendeleev_arrival_intro.tscn"
const DESIGN_SIZE := Vector2(1280.0, 720.0)

const BG_TEX: Texture2D = preload("res://assets/sprites/intro/classroom_spill/classroom_spill_bg.png")
const BEAKER_PROPS_TEX: Texture2D = preload("res://assets/sprites/intro/classroom_spill/spilled_beaker_props.png")
const HIDRA_TEX: Texture2D = preload("res://assets/sprites/intro/classroom_spill/hidra_layer.png")
const MIRIAM_TEX: Texture2D = preload("res://assets/sprites/intro/classroom_spill/miriam_layer.png")
const ANOMALY_SHADER: Shader = preload("res://assets/shaders/spatial_anomaly.gdshader")

const ICON_PLAY: Texture2D = preload("res://assets/sprites/intro/icon_play.svg")
const ICON_PAUSE: Texture2D = preload("res://assets/sprites/intro/icon_pause.svg")

# Posições exatas (1280x720) dos recortes sobre classroom_spill_bg.png
const BEAKER_PROPS_POS := Vector2(684.0, 442.0)
const HIDRA_LAYER_POS := Vector2(482.0, 274.0)
const MIRIAM_LAYER_POS := Vector2(1074.0, 78.0)

const HIDRA_CENTER_DESIGN := Vector2(566.0, 439.0)
const MIRIAM_CENTER_DESIGN := Vector2(1170.5, 279.0)
const PUDDLE_ORIGIN := Vector2(760.0, 610.0)

const COLOR_STAGE_BACKDROP := Color("#2B163B")
const COLOR_PLAY_NORMAL_BG := Color("#7B00B0")
const COLOR_PLAY_HOVER_BG := Color("#A21EE0")
const COLOR_NEXT_NORMAL_BG := Color("#98F5FF")
const COLOR_NEXT_HOVER_BG := Color("#C9FBFF")
const COLOR_INK_DARK := Color("#141020")
const COLOR_ORANGE_LIGHT := Color("#FF7A18")
const COLOR_FLASH_BASE := Color("#FFF3E0")
const COLOR_FLASH_CORE := Color("#FF8C1A")

const PLAY_BUTTON_RECT := Rect2(1034.0, 60.0, 54.0, 54.0)
const NEXT_BUTTON_RECT := Rect2(1042.0, 594.0, 206.0, 48.0)

# Geometria padrão dos balões em 1280x720
const MIRIAM_TAIL_TARGET := Vector2(1108.0, 174.0)
const MIRIAM_RECT_SHORT := Rect2(36.0, 32.0, 720.0, 166.0)
const MIRIAM_RECT_MEDIUM := Rect2(36.0, 28.0, 756.0, 202.0)
const MIRIAM_RECT_TALL := Rect2(36.0, 24.0, 796.0, 248.0)

const HIDRA_TAIL_TARGET := Vector2(566.0, 284.0)
const HIDRA_RECT_SHORT := Rect2(292.0, 108.0, 548.0, 148.0)
const HIDRA_RECT_MEDIUM := Rect2(242.0, 62.0, 656.0, 196.0)
const HIDRA_RECT_TALL := Rect2(220.0, 36.0, 700.0, 224.0)

const STUDENT_1_RECT := Rect2(644.0, 178.0, 380.0, 126.0)
const STUDENT_1_TAIL := Vector2(864.0, 326.0)

const STUDENT_2_RECT := Rect2(228.0, 340.0, 396.0, 126.0)
const STUDENT_2_TAIL := Vector2(416.0, 488.0)

## Falas 1 a 16 (anteriores ao clarão de desaparecimento)
const PRE_FLASH_LINES: Array[Dictionary] = [
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Hidra! Que substância alaranjada é essa que você trouxe para a sala?!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Professora Miriam, não fique chateada comigo, mas... eu fiz isso durante sua aula de laboratório.",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Como assim?! O que você estava fazendo?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Enquanto a senhora realizava o teste de chama e mostrava como os compostos de cobre produzem uma chama azul-esverdeada, fiquei pensando... E se conseguíssemos produzir uma chama laranja?",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "E o que você resolveu fazer?",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Encontrei um composto chamado dicromato de amônio! Ele tinha uma cor alaranjada muito bonita. Achei que poderia conseguir o efeito que queria. Depois, misturei com água e aqueci a substância. Mas começou a liberar uma fumaça estranha, nada bonita!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "HIDRA! Você mexeu com dicromato de amônio?! Essa substância contém cromo no estado de oxidação +6, conhecido como cromo VI, que é altamente tóxico!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Mas eu não sabia que era tão perigoso, professora!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_TALL,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "A exposição ao cromo VI pode provocar irritação nos olhos, nariz e garganta, tosse, falta de ar, chiado no peito e até crises de asma. O contato com a pele também pode causar feridas e queimaduras. A exposição prolongada aumenta o risco de câncer, principalmente nos pulmões!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Meu Deus! E agora, professora?",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_MEDIUM,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Precisamos interromper essa atividade imediatamente! Afaste-se da substância! Não tente limpar nem tocar nesse material. Vamos evacuar a sala e acionar a equipe responsável pela segurança do laboratório!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "MEU DEUS! HIDRA, O QUE VOCÊ FEZ?!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Calma, professora! Eu vou limpar!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "NÃO ENCOSTE NISSO! A situação está piorando! Precisamos sair daqui agora!",
	},
	{
		"speaker": "hidra",
		"rect": HIDRA_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": HIDRA_TAIL_TARGET,
		"text": "Professora... o que está acontecendo?!",
	},
	{
		"speaker": "miriam",
		"rect": MIRIAM_RECT_SHORT,
		"tail_side": SpeechBubble.TailSide.RIGHT,
		"tail_target": MIRIAM_TAIL_TARGET,
		"text": "Eu não sei, Hidra! Segure minha mão!",
	},
]

## Falas 17 e 18 (após o desaparecimento diante da turma)
const POST_FLASH_LINES: Array[Dictionary] = [
	{
		"speaker": "student_1",
		"rect": STUDENT_1_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": STUDENT_1_TAIL,
		"text": "Vocês viram isso?!",
	},
	{
		"speaker": "student_2",
		"rect": STUDENT_2_RECT,
		"tail_side": SpeechBubble.TailSide.BOTTOM,
		"tail_target": STUDENT_2_TAIL,
		"text": "Elas... desapareceram?!",
	},
]

var _safe_frame: Control
var _stage_shake_root: Control
var _beaker_props: TextureRect
var _hidra_layer: TextureRect
var _miriam_layer: TextureRect

var _puddle_vapor: CPUParticles2D
var _room_smoke: CPUParticles2D
var _ascending_sparks: CPUParticles2D
var _ambient_light: ColorRect
var _anomaly_rect: ColorRect
var _anomaly_mat: ShaderMaterial
var _flash_overlay: Control
var _flash_base_rect: ColorRect
var _flash_core_rect: TextureRect

var _dialogue_controller: DialogueController
var _play_btn: Button
var _play_icon_rect: TextureRect
var _next_btn: Button
var _fade_rect: ColorRect

var _phase: Phase = Phase.PRE_FLASH
var _user_auto_play: bool = false
var _is_transitioning: bool = false

var _shake_tween: Tween
var _light_tween: Tween
var _light_pulse_tween: Tween
var _anomaly_tween: Tween
var _beaker_float_tween: Tween
var _hidra_float_tween: Tween
var _miriam_float_tween: Tween
var _flash_tween: Tween


func _ready() -> void:
	_build_ui()
	resized.connect(_sync_stage_transform)
	_sync_stage_transform()
	_start_pre_flash_dialogue()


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
		var miriam_screen: Vector2 = _safe_frame.position + MIRIAM_CENTER_DESIGN * scale_factor
		_anomaly_mat.set_shader_parameter("hidra_uv", hidra_screen / safe_vp)
		_anomaly_mat.set_shader_parameter("miriam_uv", miriam_screen / safe_vp)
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

	# 3. Raiz sujeita ao tremor de impacto (Fala 12)
	_stage_shake_root = Control.new()
	_stage_shake_root.name = "StageShakeRoot"
	_stage_shake_root.position = Vector2.ZERO
	_stage_shake_root.size = DESIGN_SIZE
	_stage_shake_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_stage_shake_root)

	# 3a. Fundo limpo com 7 colegas assustados + carteira/lousa vazias + poça base
	var bg := TextureRect.new()
	bg.name = "Background"
	bg.texture = BG_TEX
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg.position = Vector2.ZERO
	bg.size = DESIGN_SIZE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_shake_root.add_child(bg)

	# 3b. Béquer tombando e gotas suspensas
	_beaker_props = _create_layer_sprite("SpilledBeakerProps", BEAKER_PROPS_TEX, BEAKER_PROPS_POS)
	_stage_shake_root.add_child(_beaker_props)

	# 3c. Camadas separadas de Hidra e Miriam
	_hidra_layer = _create_layer_sprite("HidraLayer", HIDRA_TEX, HIDRA_LAYER_POS)
	_stage_shake_root.add_child(_hidra_layer)

	_miriam_layer = _create_layer_sprite("MiriamLayer", MIRIAM_TEX, MIRIAM_LAYER_POS)
	_stage_shake_root.add_child(_miriam_layer)

	# 3d. Camada de partículas e iluminação ambiente (abaixo da UI)
	_build_vfx_layers()

	# 4. Shader de distorção espacial (invisível até o Estágio 3)
	_build_spatial_anomaly_layer()

	# 5. Clarão de desaparecimento (invisível até o Estágio 4)
	_build_flash_overlay()

	# 6. Camada de UI sempre nítida acima dos shaders e efeitos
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
	_dialogue_controller.dialogue_finished.connect(_on_dialogue_finished)
	ui_overlay.add_child(_dialogue_controller)

	_build_play_pause_button(ui_overlay)
	_build_next_button(ui_overlay)

	# 7. Fade de entrada e saída
	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeOverlay"
	_fade_rect.z_index = 100
	_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_rect)

	var fade_in := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(_fade_rect, "color:a", 0.0, 0.28)


func _create_layer_sprite(node_name: String, tex: Texture2D, pos: Vector2) -> TextureRect:
	var sprite := TextureRect.new()
	sprite.name = node_name
	sprite.texture = tex
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.position = pos
	sprite.size = tex.get_size()
	sprite.pivot_offset = sprite.size * 0.5
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sprite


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


func _build_vfx_layers() -> void:
	var vfx_container := Control.new()
	vfx_container.name = "VfxContainer"
	vfx_container.position = Vector2.ZERO
	vfx_container.size = DESIGN_SIZE
	vfx_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_shake_root.add_child(vfx_container)

	var puff_tex: ImageTexture = _create_radial_puff_texture(32)

	# Vapor discreto inicial saindo da poça alaranjada
	_puddle_vapor = CPUParticles2D.new()
	_puddle_vapor.name = "PuddleVaporParticles"
	_puddle_vapor.position = PUDDLE_ORIGIN
	_puddle_vapor.texture = puff_tex
	_puddle_vapor.amount = 10
	_puddle_vapor.lifetime = 2.1
	_puddle_vapor.preprocess = 0.8
	_puddle_vapor.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_puddle_vapor.emission_rect_extents = Vector2(54.0, 10.0)
	_puddle_vapor.direction = Vector2(0.0, -1.0)
	_puddle_vapor.spread = 28.0
	_puddle_vapor.gravity = Vector2(0.0, -12.0)
	_puddle_vapor.initial_velocity_min = 14.0
	_puddle_vapor.initial_velocity_max = 30.0
	_puddle_vapor.scale_amount_min = 0.65
	_puddle_vapor.scale_amount_max = 1.45
	var vapor_grad := Gradient.new()
	vapor_grad.colors = PackedColorArray([
		Color(1.0, 0.72, 0.34, 0.0),
		Color(1.0, 0.62, 0.22, 0.28),
		Color(1.0, 0.82, 0.56, 0.0),
	])
	vapor_grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	_puddle_vapor.color_ramp = vapor_grad
	vfx_container.add_child(_puddle_vapor)

	# Névoa ampla para o Estágio 3 e dissipação residual no Estágio 5
	_room_smoke = CPUParticles2D.new()
	_room_smoke.name = "RoomSmokeParticles"
	_room_smoke.position = Vector2(760.0, 540.0)
	_room_smoke.texture = puff_tex
	_room_smoke.emitting = false
	_room_smoke.amount = 48
	_room_smoke.lifetime = 2.8
	_room_smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_room_smoke.emission_rect_extents = Vector2(540.0, 145.0)
	_room_smoke.direction = Vector2(0.0, -1.0)
	_room_smoke.spread = 45.0
	_room_smoke.gravity = Vector2(0.0, -8.0)
	_room_smoke.initial_velocity_min = 12.0
	_room_smoke.initial_velocity_max = 34.0
	_room_smoke.scale_amount_min = 2.2
	_room_smoke.scale_amount_max = 4.6
	var smoke_grad := Gradient.new()
	smoke_grad.colors = PackedColorArray([
		Color(1.0, 0.64, 0.20, 0.0),
		Color(1.0, 0.56, 0.16, 0.24),
		Color(1.0, 0.76, 0.42, 0.0),
	])
	smoke_grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	_room_smoke.color_ramp = smoke_grad
	vfx_container.add_child(_room_smoke)

	# Fagulhas e partículas energéticas ascendentes (Estágio 3)
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_ascending_sparks = CPUParticles2D.new()
	_ascending_sparks.name = "AscendingSparksParticles"
	_ascending_sparks.position = Vector2(860.0, 460.0)
	_ascending_sparks.texture = puff_tex
	_ascending_sparks.material = add_mat
	_ascending_sparks.emitting = false
	_ascending_sparks.amount = 36
	_ascending_sparks.lifetime = 1.9
	_ascending_sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ascending_sparks.emission_rect_extents = Vector2(420.0, 180.0)
	_ascending_sparks.direction = Vector2(0.0, -1.0)
	_ascending_sparks.spread = 22.0
	_ascending_sparks.gravity = Vector2(0.0, -24.0)
	_ascending_sparks.initial_velocity_min = 26.0
	_ascending_sparks.initial_velocity_max = 68.0
	_ascending_sparks.scale_amount_min = 0.18
	_ascending_sparks.scale_amount_max = 0.48
	var spark_grad := Gradient.new()
	spark_grad.colors = PackedColorArray([
		Color(1.0, 0.85, 0.45, 0.0),
		Color(1.0, 0.68, 0.20, 0.85),
		Color(1.0, 0.94, 0.75, 0.0),
	])
	spark_grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	_ascending_sparks.color_ramp = spark_grad
	vfx_container.add_child(_ascending_sparks)

	# Banho de luz alaranjada ambiente (mistura aditiva suave)
	_ambient_light = ColorRect.new()
	_ambient_light.name = "AmbientOrangeLight"
	_ambient_light.position = Vector2.ZERO
	_ambient_light.size = DESIGN_SIZE
	_ambient_light.color = Color(COLOR_ORANGE_LIGHT.r, COLOR_ORANGE_LIGHT.g, COLOR_ORANGE_LIGHT.b, 0.0)
	_ambient_light.material = add_mat
	_ambient_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vfx_container.add_child(_ambient_light)


func _build_spatial_anomaly_layer() -> void:
	_anomaly_mat = ShaderMaterial.new()
	_anomaly_mat.shader = ANOMALY_SHADER
	_anomaly_mat.set_shader_parameter("intensity", 0.0)
	_anomaly_mat.set_shader_parameter("convergence", 0.0)
	_anomaly_mat.set_shader_parameter("glow_tint", Color(1.0, 0.48, 0.10, 1.0))

	_anomaly_rect = ColorRect.new()
	_anomaly_rect.name = "SpatialAnomalyRect"
	_anomaly_rect.position = Vector2.ZERO
	_anomaly_rect.size = DESIGN_SIZE
	_anomaly_rect.color = Color.WHITE
	_anomaly_rect.material = _anomaly_mat
	_anomaly_rect.visible = false
	_anomaly_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_anomaly_rect)


func _build_flash_overlay() -> void:
	_flash_overlay = Control.new()
	_flash_overlay.name = "FlashOverlay"
	_flash_overlay.position = Vector2.ZERO
	_flash_overlay.size = DESIGN_SIZE
	_flash_overlay.modulate.a = 0.0
	_flash_overlay.visible = false
	_flash_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_safe_frame.add_child(_flash_overlay)

	_flash_base_rect = ColorRect.new()
	_flash_base_rect.name = "FlashBase"
	_flash_base_rect.position = Vector2.ZERO
	_flash_base_rect.size = DESIGN_SIZE
	_flash_base_rect.color = COLOR_FLASH_BASE
	_flash_base_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_overlay.add_child(_flash_base_rect)

	var core_mat := CanvasItemMaterial.new()
	core_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_flash_core_rect = TextureRect.new()
	_flash_core_rect.name = "FlashCore"
	_flash_core_rect.texture = _create_radial_puff_texture(64)
	_flash_core_rect.material = core_mat
	_flash_core_rect.modulate = COLOR_FLASH_CORE
	_flash_core_rect.position = Vector2(268.0, -241.0)
	_flash_core_rect.size = Vector2(1200.0, 1200.0)
	_flash_core_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_flash_core_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_flash_core_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_overlay.add_child(_flash_core_rect)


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


func _start_pre_flash_dialogue() -> void:
	_phase = Phase.PRE_FLASH
	_dialogue_controller.start_dialogue(PRE_FLASH_LINES)


func _on_dialogue_line_changed(index: int, _line_data: Dictionary) -> void:
	if _phase != Phase.PRE_FLASH:
		return

	# Índices 0..15 correspondem às falas 1..16
	match index:
		0:
			# Estágio 1: filete sutil de vapor
			_puddle_vapor.amount = 10
			_puddle_vapor.initial_velocity_max = 30.0
		5:
			# Fala 6: leve reforço no vapor da poça
			_puddle_vapor.amount = 18
			_puddle_vapor.initial_velocity_max = 42.0
		11:
			# Fala 12 (Estágio 2): tremor de impacto + dobra fumaça + início do brilho âmbar
			_play_impact_shake()
			_puddle_vapor.amount = 30
			_puddle_vapor.initial_velocity_max = 56.0
			_puddle_vapor.scale_amount_max = 1.85
			_tween_ambient_light(0.08, 0.45)
		12:
			# Fala 13: fumaça dobra novamente
			_puddle_vapor.amount = 54
			_puddle_vapor.initial_velocity_max = 72.0
			_puddle_vapor.scale_amount_max = 2.2
			_tween_ambient_light(0.13, 0.45)
		13:
			# Fala 14: pulso alaranjado intensifica e vapor ganha volume
			_puddle_vapor.amount = 96
			_puddle_vapor.initial_velocity_max = 88.0
			_puddle_vapor.scale_amount_max = 2.5
			_tween_ambient_light(0.18, 0.45)
		14:
			# Fala 15 (Estágio 3 — Rubrica L57): fumaça ampla, luz dominante, flutuação e distorção
			_enter_stage_3_anomaly()
		15:
			# Fala 16: intensidade máxima antes do clarão
			_intensify_stage_3_max()


func _play_impact_shake() -> void:
	_kill_tween(_shake_tween)
	_stage_shake_root.position = Vector2.ZERO
	_shake_tween = create_tween()
	var offsets: Array[Vector2] = [
		Vector2(-5.0, 2.0),
		Vector2(5.0, -3.0),
		Vector2(-4.0, -2.0),
		Vector2(4.0, 2.0),
		Vector2(-2.0, 1.0),
		Vector2.ZERO,
	]
	var step_dur: float = 0.28 / float(offsets.size())
	for off: Vector2 in offsets:
		_shake_tween.tween_property(_stage_shake_root, "position", off, step_dur)


func _tween_ambient_light(target_alpha: float, duration: float) -> void:
	_kill_tween(_light_tween)
	_light_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_light_tween.tween_property(_ambient_light, "color:a", target_alpha, duration)


func _enter_stage_3_anomaly() -> void:
	_room_smoke.emitting = true
	_room_smoke.amount = 48
	_ascending_sparks.emitting = true
	_ascending_sparks.amount = 32

	_kill_tween(_light_tween)
	_kill_tween(_light_pulse_tween)
	_ambient_light.color.a = 0.30
	_light_pulse_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_light_pulse_tween.tween_property(_ambient_light, "color:a", 0.36, 0.75)
	_light_pulse_tween.tween_property(_ambient_light, "color:a", 0.27, 0.75)

	_start_zero_gravity_float()

	_anomaly_rect.visible = true
	_anomaly_mat.set_shader_parameter("convergence", 0.15)
	_kill_tween(_anomaly_tween)
	_anomaly_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_anomaly_tween.tween_method(_set_anomaly_intensity, 0.0, 0.68, 0.65)


func _intensify_stage_3_max() -> void:
	_room_smoke.amount = 64
	_ascending_sparks.amount = 52

	_kill_tween(_light_pulse_tween)
	_light_pulse_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_light_pulse_tween.tween_property(_ambient_light, "color:a", 0.44, 0.55)
	_light_pulse_tween.tween_property(_ambient_light, "color:a", 0.33, 0.55)

	_kill_tween(_anomaly_tween)
	_anomaly_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_anomaly_tween.tween_method(_set_anomaly_intensity, 0.68, 1.0, 0.45)
	_anomaly_tween.tween_method(_set_anomaly_convergence, 0.15, 0.42, 0.45)


func _start_zero_gravity_float() -> void:
	_stop_zero_gravity_float()

	# Béquer e gotas em gravidade zero: ±8px vertical e ±2.5° de rotação
	_beaker_float_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_beaker_float_tween.tween_property(_beaker_props, "position:y", BEAKER_PROPS_POS.y - 8.0, 0.95)
	_beaker_float_tween.parallel().tween_property(_beaker_props, "rotation_degrees", -2.5, 0.95)
	_beaker_float_tween.tween_property(_beaker_props, "position:y", BEAKER_PROPS_POS.y + 8.0, 0.95)
	_beaker_float_tween.parallel().tween_property(_beaker_props, "rotation_degrees", 2.5, 0.95)

	# Hidra levitando suavemente acima da carteira (-5..0px Y + microvibração X)
	_hidra_float_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_hidra_float_tween.tween_property(_hidra_layer, "position", HIDRA_LAYER_POS + Vector2(-1.2, -5.0), 0.72)
	_hidra_float_tween.tween_property(_hidra_layer, "position", HIDRA_LAYER_POS + Vector2(1.2, -1.0), 0.72)

	# Professora Miriam levitando (±4px Y + microvibração X)
	_miriam_float_tween = create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_miriam_float_tween.tween_property(_miriam_layer, "position", MIRIAM_LAYER_POS + Vector2(1.2, -4.0), 0.80)
	_miriam_float_tween.tween_property(_miriam_layer, "position", MIRIAM_LAYER_POS + Vector2(-1.2, 4.0), 0.80)


func _stop_zero_gravity_float() -> void:
	_kill_tween(_beaker_float_tween)
	_kill_tween(_hidra_float_tween)
	_kill_tween(_miriam_float_tween)
	_beaker_props.position = BEAKER_PROPS_POS
	_beaker_props.rotation_degrees = 0.0
	_hidra_layer.position = HIDRA_LAYER_POS
	_miriam_layer.position = MIRIAM_LAYER_POS


func _on_dialogue_finished() -> void:
	if _is_transitioning:
		return
	if _phase == Phase.PRE_FLASH:
		_play_stage_4_flash_cutscene()
	elif _phase == Phase.POST_FLASH:
		_transition_to_world()


func _play_stage_4_flash_cutscene() -> void:
	_phase = Phase.FLASH_CUTSCENE
	_next_btn.disabled = true

	_flash_overlay.visible = true
	_flash_overlay.modulate.a = 0.0

	_kill_tween(_anomaly_tween)
	_kill_tween(_flash_tween)

	# 0.0s .. 0.65s: convergência espacial + brilho branco-laranja + clarão total
	_flash_tween = create_tween()
	_flash_tween.set_parallel(true)
	_flash_tween.tween_method(_set_anomaly_convergence, 0.42, 1.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_flash_tween.tween_property(_hidra_layer, "self_modulate", Color(2.4, 1.9, 1.4, 1.0), 0.60).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_flash_tween.tween_property(_miriam_layer, "self_modulate", Color(2.4, 1.9, 1.4, 1.0), 0.60).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_flash_tween.tween_property(_flash_overlay, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	# 0.65s (Pico do clarão): desaparecimento real de Hidra, Miriam e béquer instável
	_flash_tween.chain().tween_callback(_on_flash_peak_disappear)

	# 0.65s .. 1.40s: clarão se dissipa revelando a sala vazia e dispara a fala 17
	_flash_tween.tween_property(_flash_overlay, "modulate:a", 0.0, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_flash_tween.tween_callback(_on_flash_cutscene_finished)


func _on_flash_peak_disappear() -> void:
	_hidra_layer.visible = false
	_miriam_layer.visible = false
	_beaker_props.visible = false
	_anomaly_rect.visible = false
	_anomaly_mat.set_shader_parameter("intensity", 0.0)
	_anomaly_mat.set_shader_parameter("convergence", 0.0)
	_stop_zero_gravity_float()

	_kill_tween(_light_pulse_tween)
	_tween_ambient_light(0.05, 0.65)
	_ascending_sparks.emitting = false

	# Névoa residual suave baixando sobre a sala silenciosa
	_puddle_vapor.amount = 8
	_puddle_vapor.initial_velocity_max = 20.0
	_puddle_vapor.scale_amount_max = 1.25
	_room_smoke.amount = 16
	_room_smoke.initial_velocity_max = 18.0


func _on_flash_cutscene_finished() -> void:
	_flash_overlay.visible = false
	_next_btn.disabled = false
	_phase = Phase.POST_FLASH
	_dialogue_controller.start_dialogue(POST_FLASH_LINES)
	if _user_auto_play:
		_dialogue_controller.set_auto_play(true)


func _transition_to_world() -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_phase = Phase.FINISHED
	_user_auto_play = false
	_update_play_pause_visual(false)
	_next_btn.disabled = true
	_play_btn.disabled = true

	# Estágio 5 (Rubrica L77): 0.85s de silêncio contemplativo antes do fade-out de 0.45s
	var end_tween := create_tween()
	end_tween.tween_interval(0.85)
	end_tween.tween_callback(func() -> void:
		_puddle_vapor.emitting = false
		_room_smoke.emitting = false
		_tween_ambient_light(0.0, 0.40)
	)
	end_tween.tween_property(_fade_rect, "color:a", 1.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	end_tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(NEXT_SCENE)
	)


func _on_next_pressed() -> void:
	if _is_transitioning or _phase == Phase.FLASH_CUTSCENE or _phase == Phase.FINISHED:
		return
	_dialogue_controller.advance()


func _on_play_pause_pressed() -> void:
	if _is_transitioning or _phase == Phase.FINISHED:
		return
	_user_auto_play = not _user_auto_play
	_update_play_pause_visual(_user_auto_play)
	if _phase != Phase.FLASH_CUTSCENE:
		_dialogue_controller.set_auto_play(_user_auto_play)


func _on_controller_auto_play_changed(enabled: bool) -> void:
	# DialogueController desliga auto_play na última fala ao fim da espera; preserva continuidade entre fases
	if not enabled and _user_auto_play and not _is_transitioning and _phase != Phase.FLASH_CUTSCENE and _dialogue_controller.is_active():
		call_deferred("_advance_after_auto_last_line")
		return
	_user_auto_play = enabled
	_update_play_pause_visual(enabled)


func _advance_after_auto_last_line() -> void:
	if _is_transitioning or _phase == Phase.FLASH_CUTSCENE or not _dialogue_controller.is_active():
		return
	_dialogue_controller.advance()


func _update_play_pause_visual(enabled: bool) -> void:
	if enabled:
		_play_icon_rect.texture = ICON_PAUSE
		_play_btn.tooltip_text = "Pausar reprodução automática"
	else:
		_play_icon_rect.texture = ICON_PLAY
		_play_btn.tooltip_text = "Reproduzir diálogo automaticamente"


func _set_anomaly_intensity(value: float) -> void:
	if _anomaly_mat:
		_anomaly_mat.set_shader_parameter("intensity", value)


func _set_anomaly_convergence(value: float) -> void:
	if _anomaly_mat:
		_anomaly_mat.set_shader_parameter("convergence", value)


func _kill_tween(tw: Tween) -> void:
	if tw and tw.is_valid():
		tw.kill()
