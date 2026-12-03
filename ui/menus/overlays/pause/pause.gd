class_name Pause
extends Control
## Menu pause, ouvert avec Échap pendant la partie.
##
## Met le jeu en pause à l'ouverture et le relance à la fermeture.[br]
## Pour quitter ou recommencer, il signale le choix du joueur à [Game], qui s'en charge.


#region Signaux
## Émis quand le joueur veut retourner au menu principal.
signal main_menu_requested

## Émis quand le joueur veut recommencer le niveau depuis le début.
signal retry_requested
#endregion


#region Référence aux nœuds
@onready var _settings := $Settings
@onready var _content := $Content
#endregion


#region Cycle de vie
func _ready() -> void:
	_settings.closed.connect(_on_settings_closed)
#region


#region Entrées
func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	
	if _settings.visible:
		_on_settings_closed()
	else:
		_pause()
	get_viewport().set_input_as_handled() # Marque l'entrée comme traitée
#endregion


#region Logique interne
# Bascule entre pause et jeu. La souris n'est visible qu'en pause, pour cliquer sur le menu.
func _pause() -> void:
	get_tree().paused = not get_tree().paused
	visible = get_tree().paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if get_tree().paused else Input.MOUSE_MODE_HIDDEN
#endregion


#region Réaction aux signaux
func _on_resume_button_pressed() -> void:
	_pause()

func _on_retry_button_pressed() -> void:
	retry_requested.emit()

func _on_settings_button_pressed() -> void:
	_content.hide()
	_settings.show()

func _on_main_menu_button_pressed() -> void:
	main_menu_requested.emit()

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func _on_settings_closed() -> void:
	_content.show()
	_settings.hide()
#endregion
