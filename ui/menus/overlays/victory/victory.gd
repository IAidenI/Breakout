class_name Victory
extends Control
## Écran de victoire, affiché quand toutes les briques du niveau sont détruites.
##
## Ne fait que signaler le choix du joueur : c'est [Game] qui lance la suite ou retourne au menu.


#region Signaux
## Émis quand le joueur veut lancer une nouvelle partie.
signal new_game_requested

## Émis quand le joueur veut retourner au menu principal.
signal main_menu_requested
#endregion


#region Références aux nœuds
@onready var _score_label := $VictoryPanel/VBoxContainer/ScoreLabel
#endregion


#region Réaction aux signaux
func _on_visibility_changed() -> void:
	if visible and is_node_ready():
		_score_label.text = "YOUR SCORE : " + str(PlayerState.score)

#region Menus
func _on_new_game_button_pressed() -> void:
	new_game_requested.emit()

func _on_main_menu_button_pressed() -> void:
	main_menu_requested.emit()

func _on_exit_button_pressed() -> void:
	get_tree().quit()
#endregion

#endregion
