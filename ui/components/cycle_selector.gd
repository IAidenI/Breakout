class_name CycleSelector
extends HBoxContainer
## Sélecteur avec deux flèches pour parcourir une liste d'options, en boucle.
##
## Ne sait pas ce qu'il affiche : il gère seulement l'index et prévient quand il change.[br]
## L'aperçu se place comme enfant de son nœud [code]Content[/code].


#region Signaux
## Émis quand l'option sélectionnée change.[br][br]
## [b]Params[/b][br]
## - [param index] : nouvel index, de 0 à [member count] - 1.
signal index_changed(index: int)
#endregion


#region Paramètres
## Nombre d'options disponibles.1.
@export var count := 1
#endregion


#region Etat public
## Option actuellement sélectionnée. La modifier ne déclenche pas [signal index_changed].
var index := 0
#endregion


#region Références aux nœuds
@onready var _previous := $PreviousButton
@onready var _next     := $NextButton
#endregion


#region Cycle de vie
func _ready() -> void:
	_previous.pressed.connect(_step.bind(-1))
	_next.pressed.connect(_step.bind(1))
#endregion


#region Logique interne
# Passe à l'option précédente (-1) ou suivante (+1), en revenant au début après la dernière.
func _step(direction: int) -> void:
	index = posmod(index + direction, count)
	index_changed.emit(index)
#endregion
