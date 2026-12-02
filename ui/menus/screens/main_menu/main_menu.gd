@tool
class_name MainMenu
extends Control
## Menu principal, premier écran affiché au lancement du jeu.
##
## Donne accès à la sélection de niveaux et aux paramètres, ou permet de quitter le jeu.


#region Cycle de vie
func _ready() -> void:
	$Background.bricks(true)
	
	if Engine.is_editor_hint():
		return
	
	$Settings.closed.connect(_on_settings_closed)
#endregion


#region Entrées
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_settings_closed()
#endregion


#region Réaction aux signaux
func _on_new_game_pressed() -> void:
	PlayerState.reset()
	SceneManager.goto("level_selector")

func _on_settings_pressed() -> void:
	$Settings.show()
	$MainMenuPanel.hide()

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_settings_closed() -> void:
	$Settings.hide()
	$MainMenuPanel.show()
#endregion
