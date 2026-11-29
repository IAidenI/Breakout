class_name LevelSelect
extends Control
## Écran de sélection de niveaux : une carte par niveau, avec un aperçu.
##
## Cliquer sur une carte lance le niveau correspondant.

#region Réactions aux signaux
func _on_back_button_pressed() -> void:
	SceneManager.goto("main_menu")
#endregion
