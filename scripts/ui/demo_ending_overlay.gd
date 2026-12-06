class_name DemoEndingOverlay
extends CanvasLayer

## Tela de encerramento da demonstração exibida ao entrar na caverna com mensagem
## alquímica de despedida e opções para reiniciar ou voltar ao menu principal (BaseModal GOLDEN_DISCOVERY).

const BASE_MODAL_SCENE: PackedScene = preload("res://scenes/ui/components/base_modal.tscn")
const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"

var _modal: BaseModal


func _ready() -> void:
	layer = 20
	_build_ui()


func _build_ui() -> void:
	_modal = BASE_MODAL_SCENE.instantiate() as BaseModal
	_modal.name = "DemoEndingModal"
	_modal.preset = UITheme.WindowPreset.GOLDEN_DISCOVERY
	_modal.close_on_backdrop_click = false
	_modal.close_on_escape = false
	add_child(_modal)

	_modal.set_min_panel_size(Vector2(680, 0))
	_modal.set_title_font_size(30)
	_modal.set_body_font_size(16)
	_modal.set_header("✦ O Limiar da Caverna ✦", "⚗ FIM DA DEMONSTRAÇÃO", true)
	_modal.set_body_bbcode(
		"[center]\"Pelos éteres da transmutação e pela força das ligações covalentes, "
		+ "você sintetizou o [color=#6ee7ff][b]Solvente Universal (H₂O)[/b][/color] "
		+ "e rompeu o primeiro selo de sal!\n\n"
		+ "Nas profundezas desta caverna jazem compostos ainda mais voláteis e os "
		+ "segredos ocultos de [color=#f2d161][b]Ur-Novem Duo[/b][/color]...\n\n"
		+ "Guarde bem suas fórmulas, jovem alquimista: a Tabela Periódica será sempre "
		+ "o seu grimório mais poderoso. Que os gases nobres guiem seus passos até o "
		+ "nosso próximo experimento!\"[/center]"
	)

	var stats := Label.new()
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats.add_theme_font_size_override("font_size", 13)
	stats.add_theme_color_override("font_color", Color(0.72, 0.68, 0.82))
	var discovered_count: int = GameState.discovered.size()
	if discovered_count > 0:
		stats.text = "Compostos descobertos nesta jornada: %s" % ", ".join(GameState.discovered)
	else:
		stats.text = "Sua jornada alquímica está apenas começando."
	_modal.get_content_slot().add_child(stats)

	_modal.add_action("Jogar Novamente", _on_replay_pressed, true, Vector2(205, 46), 16)
	_modal.add_action("Menu Principal", _on_menu_pressed, false, Vector2(205, 46), 16)
	_modal.open_modal(true)


func _on_replay_pressed() -> void:
	GameState.reset_all()
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	GameState.reset_all()
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
