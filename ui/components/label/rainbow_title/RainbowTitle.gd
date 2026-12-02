@tool
class_name GameName
extends Control
## Titre en relief : le texte est empilé sur des copies décalées aux couleurs des briques.
##
## Les couches sont créées automatiquement à partir de [member text] et de [member label_settings].


#region Constantes
# Couleurs des couches, de la plus éloignée à la plus proche
const _LAYER_COLORS: Array[Color] = [
	Color("#606170"), Color("#507044"), Color("#CAA05A"),
	Color("#AE6A47"), Color("#8B4049"), Color("#6C4559"),
]
const _LAYER_OFFSET := Vector2(4, 4)
const _TEXT_COLOR := Color("#FAF6EE")
#endregion


#region Paramètres
## Texte du titre.
@export var text := "Label":
	set(value):
		text = value
		if is_node_ready():
			_refresh()

## Police et taille du titre, partagées par toutes les couches.
@export var label_settings: LabelSettings:
	set(value):
		label_settings = value
		if is_node_ready():
			_refresh()

@export var solid_color := Color.TRANSPARENT:
	set(value):
		solid_color = value
		if is_node_ready():
			_refresh()
#endregion


#region Cycle de vie
func _ready() -> void:
	_refresh()
#endregion


#region Logique interne
# Recrée toutes les couches. Les premières ajoutées sont dessinées derrière les suivantes.
func _refresh() -> void:
	for child in get_children():
		child.queue_free()
	
	var depth := _LAYER_COLORS.size()
	for i in depth:
		_add_layer(_LAYER_OFFSET * (depth - i), _get_layer_color(i, depth))
	var front := _add_layer(Vector2.ZERO, _TEXT_COLOR)
	
	custom_minimum_size = front.get_minimum_size() + _LAYER_OFFSET * depth

# La couleur passe par self_modulate, toutes les couches partagent le même LabelSettings.
func _add_layer(offset: Vector2, color: Color) -> Label:
	var layer := Label.new()
	layer.text = text
	layer.label_settings = label_settings
	layer.position = offset
	layer.self_modulate = color
	add_child(layer)
	return layer

# Avec une couleur unique, chaque couche est assombrie selon sa profondeur pour garder l'effet de volume.
func _get_layer_color(index: int, depth: int) -> Color:
	if solid_color.a == 0.0:
		return _LAYER_COLORS[index]
	var distance := 1.0 - float(index) / (depth - 1)   # 1 pour la couche du fond, 0 pour la plus proche
	return solid_color.darkened(distance * 0.7)
#endregion
