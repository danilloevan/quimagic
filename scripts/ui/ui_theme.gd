class_name UITheme
extends RefCounted

## Tema centralizado de UI, presets semânticos de janela, cache imutável de StyleBoxFlat,
## perfis de interlocutores e microanimações padronizadas de botões (Decisões 001, 002 e 003).

const PIXEL_FONT: FontFile = preload("res://assets/fonts/PixelifySans-Bold.ttf")

enum WindowPreset {
	ALCHEMICAL_PURPLE,
	PARCHMENT_INFO,
	GOLDEN_DISCOVERY,
	LAB_CLEAN,
}

# Cores base compartilhadas dos balões de conversa (Decisões 002 e 003)
const COLOR_BUBBLE_BG := Color("#FFFFFF")
const COLOR_BUBBLE_BORDER := Color("#141020")
const COLOR_BUBBLE_TEXT := Color("#141020")
const COLOR_BUBBLE_SHADOW := Color(0.08, 0.04, 0.14, 0.28)

const BUTTON_HOVER_DURATION: float = 0.14
const BUTTON_PRESS_DURATION: float = 0.07

## Paletas semânticas por preset de janela
const PRESET_PALETTES: Dictionary = {
	WindowPreset.ALCHEMICAL_PURPLE: {
		"backdrop": Color(0.05, 0.02, 0.10, 0.80),
		"panel_bg": Color("#1E1038"),
		"panel_border": Color("#EAE8FF"),
		"border_width": 4,
		"corner_radius": 14,
		"shadow_color": Color(0.0, 0.0, 0.0, 0.50),
		"shadow_size": 14,
		"title": Color("#FFD84D"),
		"subtitle": Color("#B89EFF"),
		"body": Color("#EAE8FF"),
		"separator": Color(0.92, 0.91, 1.0, 0.25),
	},
	WindowPreset.PARCHMENT_INFO: {
		"backdrop": Color(0.04, 0.02, 0.08, 0.80),
		"panel_bg": Color("#E3C28F"),
		"panel_border": Color("#522E17"),
		"border_width": 6,
		"corner_radius": 12,
		"shadow_color": Color(0.0, 0.0, 0.0, 0.50),
		"shadow_size": 14,
		"title": Color("#471F7A"),
		"subtitle": Color("#522E17"),
		"body": Color("#29170A"),
		"separator": Color(0.32, 0.18, 0.09, 0.35),
	},
	WindowPreset.GOLDEN_DISCOVERY: {
		"backdrop": Color(0.04, 0.03, 0.08, 0.84),
		"panel_bg": Color("#141221"),
		"panel_border": Color("#F2D161"),
		"border_width": 3,
		"corner_radius": 16,
		"shadow_color": Color(0.95, 0.82, 0.38, 0.32),
		"shadow_size": 24,
		"title": Color("#F2D161"),
		"subtitle": Color("#73E6FF"),
		"body": Color("#EBE6F5"),
		"separator": Color(0.95, 0.82, 0.38, 0.35),
	},
	WindowPreset.LAB_CLEAN: {
		"backdrop": Color(0.06, 0.04, 0.12, 0.58),
		"panel_bg": Color("#FFFFFF"),
		"panel_border": Color("#E5E7EB"),
		"border_width": 2,
		"corner_radius": 16,
		"shadow_color": Color(0.05, 0.03, 0.10, 0.28),
		"shadow_size": 18,
		"title": Color("#141020"),
		"subtitle": Color("#1F2937"),
		"body": Color("#374151"),
		"separator": Color(0.85, 0.87, 0.90, 0.90),
	},
}

## Catálogo centralizado de perfis de interlocutores para os balões de conversa
const SPEAKER_PROFILES: Dictionary = {
	"miriam": {
		"name": "Professora Miriam",
		"badge_bg": Color("#FFE6F2"),
		"badge_border": Color("#C82576"),
		"badge_text": Color("#A81860"),
	},
	"hidra": {
		"name": "Hidra",
		"badge_bg": Color("#E4F2FF"),
		"badge_border": Color("#1D63DC"),
		"badge_text": Color("#154BB0"),
	},
	"mendeleev": {
		"name": "Mago Mendeleev",
		"badge_bg": Color("#F3E8FF"),
		"badge_border": Color("#6D28D9"),
		"badge_text": Color("#4C1D95"),
	},
	"uranio": {
		"name": "Ur-Novem Duo",
		"badge_bg": Color("#ECFCCB"),
		"badge_border": Color("#4D7C0F"),
		"badge_text": Color("#365314"),
	},
	"water_mage": {
		"name": "Mago da Água",
		"badge_bg": Color("#E0F7FA"),
		"badge_border": Color("#00838F"),
		"badge_text": Color("#006064"),
	},
	"metal_mage": {
		"name": "Povo dos Metais",
		"badge_bg": Color("#FEF3C7"),
		"badge_border": Color("#B45309"),
		"badge_text": Color("#78350F"),
	},
	"semimetal_mage": {
		"name": "Povo dos Semimetais",
		"badge_bg": Color("#E0E7FF"),
		"badge_border": Color("#4338CA"),
		"badge_text": Color("#312E81"),
	},
	"nonmetal_mage": {
		"name": "Povo dos Ametais",
		"badge_bg": Color("#DCFCE7"),
		"badge_border": Color("#15803D"),
		"badge_text": Color("#14532D"),
	},
	"noble_mage": {
		"name": "Gases Nobres",
		"badge_bg": Color("#FAE8FF"),
		"badge_border": Color("#A21CAF"),
		"badge_text": Color("#701A75"),
	},
	"student_1": {
		"name": "Aluno 1",
		"badge_bg": Color("#FEF3C7"),
		"badge_border": Color("#D97706"),
		"badge_text": Color("#92400E"),
	},
	"student_2": {
		"name": "Aluno 2",
		"badge_bg": Color("#DCFCE7"),
		"badge_border": Color("#0D9488"),
		"badge_text": Color("#115E59"),
	},
	"default": {
		"name": "",
		"badge_bg": Color("#F3F4F6"),
		"badge_border": Color("#374151"),
		"badge_text": Color("#1F2937"),
	},
}

static var _panel_styles: Dictionary = {}
static var _btn_styles: Dictionary = {}
static var _badge_styles: Dictionary = {}
static var _bubble_panel_style: StyleBoxFlat = null
static var _close_btn_styles: Dictionary = {}


## Retorna a paleta de cores e métricas de um WindowPreset
static func get_preset_palette(preset: WindowPreset) -> Dictionary:
	return PRESET_PALETTES.get(preset, PRESET_PALETTES[WindowPreset.ALCHEMICAL_PURPLE])


## Retorna o StyleBoxFlat em cache imutável para o painel do modal correspondente ao preset
static func get_panel_style(preset: WindowPreset) -> StyleBoxFlat:
	if _panel_styles.has(preset):
		return _panel_styles[preset] as StyleBoxFlat

	var p: Dictionary = get_preset_palette(preset)
	var style := StyleBoxFlat.new()
	style.bg_color = p["panel_bg"]
	style.border_color = p["panel_border"]
	style.set_border_width_all(int(p["border_width"]))
	style.set_corner_radius_all(int(p["corner_radius"]))
	style.shadow_color = p["shadow_color"]
	style.shadow_size = int(p["shadow_size"])
	style.shadow_offset = Vector2(0, 4)
	_panel_styles[preset] = style
	return style


## Retorna o par de StyleBoxFlat (normal/hover) em cache e a cor da fonte para botões de ação
static func get_action_button_styles(preset: WindowPreset, primary: bool) -> Dictionary:
	var key: String = "%d_%s" % [int(preset), "p" if primary else "s"]
	if _btn_styles.has(key):
		return _btn_styles[key]

	var normal := StyleBoxFlat.new()
	var hover := StyleBoxFlat.new()
	var font_color := Color.WHITE

	match preset:
		WindowPreset.ALCHEMICAL_PURPLE:
			if primary:
				normal.bg_color = Color("#EAE8FF")
				normal.border_color = Color("#B89EFF")
				normal.set_border_width_all(3)
				normal.set_corner_radius_all(10)
				normal.shadow_color = Color(0.08, 0.02, 0.18, 0.28)
				normal.shadow_size = 4
				normal.shadow_offset = Vector2(0, 3)

				hover.bg_color = Color("#FFFFFF")
				hover.border_color = Color("#E2D6FF")
				hover.set_border_width_all(3)
				hover.set_corner_radius_all(10)
				hover.shadow_color = Color(1.0, 1.0, 1.0, 0.35)
				hover.shadow_size = 5
				hover.shadow_offset = Vector2(0, 3)
				font_color = Color("#221344")
			else:
				normal.bg_color = Color("#311D59")
				normal.border_color = Color("#B89EFF")
				normal.set_border_width_all(2)
				normal.set_corner_radius_all(10)
				normal.shadow_color = Color(0.05, 0.02, 0.12, 0.35)
				normal.shadow_size = 4
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#462B7D")
				hover.border_color = Color("#EAE8FF")
				hover.set_border_width_all(2)
				hover.set_corner_radius_all(10)
				hover.shadow_color = Color(0.05, 0.02, 0.12, 0.45)
				hover.shadow_size = 5
				hover.shadow_offset = Vector2(0, 3)
				font_color = Color("#EAE8FF")

		WindowPreset.PARCHMENT_INFO:
			if primary:
				normal.bg_color = Color("#FFFFFF")
				normal.border_color = Color("#29170A")
				normal.set_border_width_all(3)
				normal.set_corner_radius_all(8)
				normal.shadow_color = Color(0.16, 0.09, 0.04, 0.25)
				normal.shadow_size = 3
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#FFF6E5")
				hover.border_color = Color("#471F7A")
				hover.set_border_width_all(3)
				hover.set_corner_radius_all(8)
				hover.shadow_color = Color(0.28, 0.12, 0.48, 0.25)
				hover.shadow_size = 4
				hover.shadow_offset = Vector2(0, 2)
				font_color = Color("#471F7A")
			else:
				normal.bg_color = Color("#CCA670")
				normal.border_color = Color("#522E17")
				normal.set_border_width_all(2)
				normal.set_corner_radius_all(8)
				normal.shadow_color = Color(0.16, 0.09, 0.04, 0.22)
				normal.shadow_size = 3
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#D9B886")
				hover.border_color = Color("#29170A")
				hover.set_border_width_all(2)
				hover.set_corner_radius_all(8)
				hover.shadow_color = Color(0.16, 0.09, 0.04, 0.30)
				hover.shadow_size = 4
				hover.shadow_offset = Vector2(0, 2)
				font_color = Color("#29170A")

		WindowPreset.GOLDEN_DISCOVERY:
			if primary:
				normal.bg_color = Color("#B8892D")
				normal.border_color = Color("#F2D161")
				normal.set_border_width_all(2)
				normal.set_corner_radius_all(8)
				normal.shadow_color = Color(0.95, 0.82, 0.38, 0.22)
				normal.shadow_size = 5
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#F2D161")
				hover.border_color = Color("#FFF3B0")
				hover.set_border_width_all(2)
				hover.set_corner_radius_all(8)
				hover.shadow_color = Color(0.95, 0.82, 0.38, 0.40)
				hover.shadow_size = 6
				hover.shadow_offset = Vector2(0, 2)
				font_color = Color("#1A140C")
			else:
				normal.bg_color = Color("#231E38")
				normal.border_color = Color("#8C7AB8")
				normal.set_border_width_all(2)
				normal.set_corner_radius_all(8)
				normal.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
				normal.shadow_size = 4
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#332C52")
				hover.border_color = Color("#B8A8E0")
				hover.set_border_width_all(2)
				hover.set_corner_radius_all(8)
				hover.shadow_color = Color(0.55, 0.48, 0.72, 0.35)
				hover.shadow_size = 5
				hover.shadow_offset = Vector2(0, 2)
				font_color = Color("#EBE6F5")

		WindowPreset.LAB_CLEAN:
			if primary:
				normal.bg_color = Color("#18181B")
				normal.border_color = Color("#141020")
				normal.set_border_width_all(2)
				normal.set_corner_radius_all(10)
				normal.shadow_color = Color(0.06, 0.04, 0.12, 0.22)
				normal.shadow_size = 4
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#3F3F46")
				hover.border_color = Color("#18181B")
				hover.set_border_width_all(2)
				hover.set_corner_radius_all(10)
				hover.shadow_color = Color(0.06, 0.04, 0.12, 0.32)
				hover.shadow_size = 5
				hover.shadow_offset = Vector2(0, 2)
				font_color = Color("#FFFFFF")
			else:
				normal.bg_color = Color("#F3F4F6")
				normal.border_color = Color("#D1D5DB")
				normal.set_border_width_all(2)
				normal.set_corner_radius_all(10)
				normal.shadow_color = Color(0.06, 0.04, 0.12, 0.12)
				normal.shadow_size = 3
				normal.shadow_offset = Vector2(0, 2)

				hover.bg_color = Color("#E5E7EB")
				hover.border_color = Color("#9CA3AF")
				hover.set_border_width_all(2)
				hover.set_corner_radius_all(10)
				hover.shadow_color = Color(0.06, 0.04, 0.12, 0.18)
				hover.shadow_size = 4
				hover.shadow_offset = Vector2(0, 2)
				font_color = Color("#1F2937")

	var entry: Dictionary = {
		"normal": normal,
		"hover": hover,
		"font_color": font_color,
	}
	_btn_styles[key] = entry
	return entry


## Retorna o par de StyleBoxFlat em cache imutável para o botão circular de fechar (✕) do BaseModal
static func get_close_button_styles() -> Dictionary:
	if not _close_btn_styles.is_empty():
		return _close_btn_styles

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#18181B")
	normal.set_corner_radius_all(20)
	normal.anti_aliasing = true
	normal.anti_aliasing_size = 1.0
	normal.shadow_color = Color(0.04, 0.03, 0.08, 0.32)
	normal.shadow_size = 5
	normal.shadow_offset = Vector2(0, 2)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("#3F3F46")
	hover.set_corner_radius_all(20)
	hover.anti_aliasing = true
	hover.anti_aliasing_size = 1.0
	hover.shadow_color = Color(0.04, 0.03, 0.08, 0.42)
	hover.shadow_size = 6
	hover.shadow_offset = Vector2(0, 2)

	_close_btn_styles = {
		"normal": normal,
		"hover": hover,
	}
	return _close_btn_styles


## Retorna o StyleBoxFlat em cache imutável para o painel branco do balão de fala
static func get_bubble_panel_style() -> StyleBoxFlat:
	if _bubble_panel_style != null:
		return _bubble_panel_style

	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_BUBBLE_BG
	style.border_color = COLOR_BUBBLE_BORDER
	style.set_border_width_all(4)
	style.set_corner_radius_all(14)
	style.shadow_color = COLOR_BUBBLE_SHADOW
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 4)
	_bubble_panel_style = style
	return _bubble_panel_style


## Retorna o perfil de exibição (nome e paleta da etiqueta) de um interlocutor
static func get_speaker_profile(speaker_id: String) -> Dictionary:
	return SPEAKER_PROFILES.get(speaker_id, SPEAKER_PROFILES["default"])


## Retorna o StyleBoxFlat em cache imutável para a etiqueta do interlocutor
static func get_speaker_badge_style(speaker_id: String) -> StyleBoxFlat:
	var key: String = speaker_id if SPEAKER_PROFILES.has(speaker_id) else "default"
	if _badge_styles.has(key):
		return _badge_styles[key] as StyleBoxFlat

	var profile: Dictionary = get_speaker_profile(key)
	var style := StyleBoxFlat.new()
	style.bg_color = profile["badge_bg"]
	style.border_color = profile["badge_border"]
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	_badge_styles[key] = style
	return style


## Aplica o padrão de juiciness (Decisões 001 e 003) via scale e self_modulate sem mutar StyleBoxFlat
static func apply_button_juiciness(
	btn: Button,
	hover_scale: float = 1.06,
	press_scale: float = 0.96,
	hover_modulate: Color = Color(1.04, 1.04, 1.04)
) -> void:
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.focus_mode = Control.FOCUS_NONE
	btn.pivot_offset = btn.size * 0.5
	if not btn.resized.is_connected(_on_button_resized.bind(btn)):
		btn.resized.connect(_on_button_resized.bind(btn))

	btn.mouse_entered.connect(func() -> void:
		_animate_button_visual(btn, Vector2(hover_scale, hover_scale), hover_modulate, BUTTON_HOVER_DURATION)
	)
	btn.mouse_exited.connect(func() -> void:
		_animate_button_visual(btn, Vector2.ONE, Color.WHITE, BUTTON_HOVER_DURATION)
	)
	btn.button_down.connect(func() -> void:
		_animate_button_visual(btn, Vector2(press_scale, press_scale), Color(0.95, 0.95, 0.95), BUTTON_PRESS_DURATION)
	)
	btn.button_up.connect(func() -> void:
		var target_scale := Vector2(hover_scale, hover_scale) if btn.is_hovered() else Vector2.ONE
		var target_mod: Color = hover_modulate if btn.is_hovered() else Color.WHITE
		_animate_button_visual(btn, target_scale, target_mod, BUTTON_PRESS_DURATION)
	)


## Cria um botão de ação padronizado usando StyleBoxFlat em cache do preset informado
static func create_action_button(
	label_text: String,
	preset: WindowPreset,
	primary: bool = true,
	min_size: Vector2 = Vector2(180, 44),
	font_size: int = 18
) -> Button:
	var btn := Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_size
	btn.size = min_size
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var styles: Dictionary = get_action_button_styles(preset, primary)
	var normal_style: StyleBoxFlat = styles["normal"] as StyleBoxFlat
	var hover_style: StyleBoxFlat = styles["hover"] as StyleBoxFlat
	var font_color: Color = styles["font_color"]

	btn.add_theme_font_override("font", PIXEL_FONT)
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", font_color)
	btn.add_theme_color_override("font_hover_color", font_color)
	btn.add_theme_color_override("font_pressed_color", font_color)
	btn.add_theme_color_override("font_focus_color", font_color)

	btn.add_theme_stylebox_override("normal", normal_style)
	btn.add_theme_stylebox_override("hover", hover_style)
	btn.add_theme_stylebox_override("pressed", hover_style)
	btn.add_theme_stylebox_override("focus", normal_style)

	apply_button_juiciness(btn)
	return btn


static func _on_button_resized(btn: Button) -> void:
	btn.pivot_offset = btn.size * 0.5


static func _animate_button_visual(
	btn: Control,
	target_scale: Vector2,
	target_modulate: Color,
	duration: float
) -> void:
	if not is_instance_valid(btn) or not btn.is_inside_tree():
		return
	if btn.has_meta("_ui_tween"):
		var old_tw: Tween = btn.get_meta("_ui_tween") as Tween
		if old_tw and old_tw.is_valid():
			old_tw.kill()

	var tw := btn.create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(btn, "scale", target_scale, duration)
	tw.tween_property(btn, "self_modulate", target_modulate, duration)
	btn.set_meta("_ui_tween", tw)
