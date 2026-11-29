class_name GameOver
extends Control
## Écran de fin de partie, affiché quand le joueur n'a plus de vies.
##
## Ne fait que signaler le choix du joueur : c'est [Game] qui relance le niveau ou retourne au menu.

#region Signaux
## Émis quand le joueur veut recommencer le niveau.
signal retry_requested

## Émis quand le joueur veut retourner au menu principal.
signal main_menu_requested
#endregion


#region Réaction aux signaux
func _on_retry_button_pressed() -> void:
	retry_requested.emit()

func _on_main_menu_button_pressed() -> void:
	main_menu_requested.emit()

func _on_exit_pressed() -> void:
	get_tree().quit()
#endregion
