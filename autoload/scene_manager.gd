extends Node
## Gère les changements de scène et le passage de paramètres entre elles.
##
## Autoload accessible partout via [code]SceneManager[/code].[br]
## Chaque scène est désignée par un nom court plutôt que par son chemin, ce qui permet de déplacer un fichier sans toucher au reste du code.


#region Constantes
const _SCENES := {
	"main_menu":      "res://ui/menus/screens/main_menu/main_menu.tscn",
	"game":           "res://game/game.tscn",
	"level_selector": "res://ui/menus/screens/level_select/level_select.tscn",
	"settings":       "res://ui/menus/screens/settings/settings.tscn"
}
#endregion


#region Etats privé
var _params := {}
#endregion


#region API public
## Change de scène et retire la pause si elle était active.[br][br]
## [b]Params[/b][br]
## - [param scene_name] : nom court de la scène, parmi les clés de [constant SCENES].[br]
## - [param params] : données à transmettre à la nouvelle scène, lisibles avec [method get_param].
func goto(scene_name: String, params := {}) -> void:
	_params = params
	if not _SCENES.has(scene_name):
		print("Scène %s inconnue.", scene_name)
		return
	get_tree().paused = false
	get_tree().change_scene_to_file(_SCENES[scene_name])

## Lit un paramètre transmis par le dernier [method goto].[br][br]
## [b]Params[/b][br]
## - [param key] : nom du paramètre.[br][br]
## [b]Return[/b][br]
## La valeur du paramètre, ou [code]null[/code] s'il n'a pas été transmis.
func get_param(key :String):
	return _params.get(key)
#endregion
