@tool
class_name StatBlock
extends VBoxContainer
## Une statistique affichée en deux lignes : son nom au-dessus, sa valeur en dessous.


#region Paramètres
## Nom de la statistique (SCORE, LEVEL...).
@export var title := "Title":
	set(new_value):
		title = new_value
		if is_node_ready():
			_title.text = title

## Valeur affichée sous le nom.
@export var value := "Value":
	set(new_value):
		value = new_value
		if is_node_ready():
			_value.text = value

## Affiche la valeur en grand, pour la statistique principale d'un écran (le score, par exemple).
@export var large := false:
	set(new_value):
		large = new_value
		if is_node_ready():
			_refresh_style()
#endregion


#region Références aux nœuds
@onready var _title := $Title
@onready var _value := $Value
#endregion


#region Cycle de vie
func _ready() -> void:
	_title.text = title
	_value.text = value
	_refresh_style()
#endregion

#region Logique interne
func _refresh_style() -> void:
	_value.theme_type_variation = &"StatValueLarge" if large else &"StatValue"
#endregion
