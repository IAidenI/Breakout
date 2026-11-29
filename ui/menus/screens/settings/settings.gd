class_name SettingsMenu
extends Control
## Menu des paramètres, utilisable depuis le menu principal comme depuis la pause.
##
## Modifie directement les réglages de [code]Settings[/code], appliqués immédiatement.[br]
## Ne sait pas d'où il a été ouvert : il émet [signal closed] et c'est l'écran parent qui décide quoi faire.


#region Signaux
## Émis quand le joueur ferme le menu (bouton retour ou Échap).
signal closed
#endregion


#region Cycle de vie
func _ready() -> void:
	if Settings.move_mode == Settings.MoveMode.MOUSE:
		$SettingsPanel/VBoxContainer/HBoxContainer/CheckButton.button_pressed = false
	elif Settings.move_mode == Settings.MoveMode.KEYBOARD:
		$SettingsPanel/VBoxContainer/HBoxContainer/CheckButton.button_pressed = true
#endregion


#region Réaction aux signaux
func _on_check_button_toggled(toggled_on: bool) -> void:
	Settings.move_mode = Settings.MoveMode.KEYBOARD if toggled_on else Settings.MoveMode.MOUSE

func _on_back_button_pressed() -> void:
	closed.emit()
#endregion
