@tool
class_name LevelSelect
extends Control
## Écran de sélection de niveaux : une carte par niveau, avec un aperçu.
##
## Cliquer sur une carte lance le niveau correspondant.


#region Constantes
const _LEVEL_SELECT_BUTTON  := preload("res://ui/components/buttons/level_select/level_select_button.tscn")
const _LEVELS_DIR := "res://levels/maps/"
#endregion


#region Etat privé
var _levels: Array[PackedScene]
var _selected_id := 0
var _buttons: Array[LevelSelectButton]
#region


#region Références aux nœuds
@onready var _level_list := $Content/Layout/Body/LevelList
@onready var _level_card := $Content/Layout/Body/LevelCard
#endregion


#region Cycle de vie
func _ready() -> void:
	$Background.bricks(false)
	_build_buttons()
	_select(0)
#endregion


#region Logique interne
func _load_levels() -> Array[PackedScene]:
	var result: Array[PackedScene] = []
	var files := Array(ResourceLoader.list_directory(_LEVELS_DIR))
	files.sort()
	for file in files:
		if file.ends_with(".tscn"):
			result.append(load(_LEVELS_DIR + file))
	return result

func _build_buttons() -> void:
	_levels = _load_levels()
	for i in _levels.size():
		var level: Level = _levels[i].instantiate()
		var button: LevelSelectButton = _LEVEL_SELECT_BUTTON.instantiate()
		button.id = "%02d" % level.number
		button.text = level.display_name
		button.is_selected = _selected_id == i
		button.is_cleared = level.number in PlayerState.completed_levels
		level.free()
		
		button.pressed.connect(_on_level_pressed.bind(i))
		_level_list.add_child(button)
		_buttons.append(button)

func _select(index: int) -> void:
	_selected_id = index
	_level_card.level = _levels[index]
	for i in _buttons.size():
		_buttons[i].is_selected = i == index
#endregion


#region Réactions aux signaux
func _on_back_button_pressed() -> void:
	SceneManager.goto("main_menu")

func _on_level_pressed(index: int) -> void:
	_select(index)

func _on_new_game_button_pressed() -> void:
	PlayerState.reset()
	SceneManager.goto("game", { "level": _levels[_selected_id] })
#endregion
