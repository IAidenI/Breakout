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
@onready var _score  := $Content/Layout/Score
@onready var _level  := $Content/Layout/Stats/Level
@onready var _bricks := $Content/Layout/Stats/Bricks
@onready var _best   := $Content/Layout/Stats/Best
#endregion


#region API publique
func show_results(level: Level, score: int) -> void:
	var total := level.get_total_count()
	_score.value  = str(score)
	_level.value  = "%02d · %s" % [level.number, level.display_name]
	_bricks.value = "%d / %d" % [total - level.get_remaining_count(), total]
	_best.value   = str(level.get_best_count())
#endregion


#region Réaction aux signaux
func _on_new_game_button_pressed() -> void:
	new_game_requested.emit()

func _on_main_menu_button_pressed() -> void:
	main_menu_requested.emit()

func _on_exit_button_pressed() -> void:
	get_tree().quit()
#endregion
