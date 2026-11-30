@tool
class_name Brick
extends StaticBody2D
## Brique destructible touchée par la balle.
##
## Son type définit son apparence et ses points de vie. Le sprite change à chaque coup reçu.[br]
## Émet [signal destroyed] quand elle est détruite, avec sa position, pour faire apparaître un power-up.[br]
## Le type est visible directement dans l'éditeur grâce à [code]@tool[/code].


#region Signaux
## Émis quand la brique est détruite.[br][br]
## [b]Params[/b][br]
## - [param points] : le nombre de point que rapporte la brique.
## - [param at] : position globale de la brique, pour y faire apparaître un power-up.
signal destroyed(points: int, at: Vector2)
#endregion


#region Enums
## Forme des cases de la grille.
enum Shape {
	RECT,  ## Cases rectangulaires
	SQUARE ## Cases carrées
}

## Couleur de la brique : définit sa ligne dans la spritesheet et les points qu'elle rapporte.
enum Kind {
	GREY,   ## Brique grise.
	GREEN,  ## Brique verte.
	YELLOW, ## Brique jaune.
	ORANGE, ## Brique orange.
	RED,    ## Brique rouge.
	PURPLE, ## Brique violette.
	STEEL,  ## Brique indestructible.
}
#endregion


#region Paramètres
## Forme de la brique : définit son apparence et ses points de vie.
@export var shape: Shape:
	set(value):
		shape = value
		if is_node_ready():
			_apply_shape()
			_apply_kind()

## Type de brique : définit sa couleur et les points qu'elle contients.
@export var kind: Kind:
	set(value):
		kind = value
		if is_node_ready():
			_apply_shape()
			_apply_kind()
#endregion


#region Constantes
const _RECT_START := Vector2( 0.0,  0.0)
const _RECT_SIZE  := Vector2(96.0, 16.0)

const _SQUARE_START := Vector2(112.0,  0.0)
const _SQUARE_SIZE  := Vector2( 32.0, 16.0)

const _SHAPE_DATA := {
	Shape.RECT:   { "region": Rect2(_RECT_START, _RECT_SIZE),     "states": 3 },
	Shape.SQUARE: { "region": Rect2(_SQUARE_START, _SQUARE_SIZE), "states": 2 },
}

const _KIND_DATA := {
	Kind.GREY:   { "points": 10,  "row": 0, "breakable": true },
	Kind.GREEN:  { "points": 20,  "row": 1, "breakable": true },
	Kind.YELLOW: { "points": 30,  "row": 2, "breakable": true },
	Kind.ORANGE: { "points": 50,  "row": 3, "breakable": true },
	Kind.RED:    { "points": 75,  "row": 4, "breakable": true },
	Kind.PURPLE: { "points": 100, "row": 5, "breakable": true },
	Kind.STEEL:  { "points":   0, "row": 6, "breakable": false },
}
#endregion


#region Etats public
## La vie relative à la brique
var hp := 0

## Le nombre de point que donne cette brique lorsqu'elle est détruite
var points := 0
#endregion


#region Etats privé
var _max_hp       := 0
var _is_destroyed := false
#endregion


#region Cycle de vie
func _ready() -> void:
	_apply_shape()
	_apply_kind()
#endregion


#region Logique interne
func _apply_shape() -> void:
	var data: Dictionary = _SHAPE_DATA[shape]
	var size := Vector2(data["region"].size.x / data["states"], data["region"].size.y)
	
	_max_hp = data["states"]
	hp      = _max_hp
	
	# Met a jour le visuel en fonction de la forme choisi
	$Sprite2D.region_rect = data["region"]
	$Sprite2D.hframes     = data["states"]
	$Sprite2D.frame       = 0
	
	# Met a jour la hitbox en fonction de la forme choisi
	$Hitbox.shape      = $Hitbox.shape.duplicate()
	$Hitbox.shape.size = size
	$Hitbox.position   = size / 2

func _apply_kind() -> void:
	var kind_data:  Dictionary = _KIND_DATA[kind]
	var shape_data: Dictionary = _SHAPE_DATA[shape]
	
	# Met a jour le visuel en fonction du type choisi
	var region: Rect2 = shape_data["region"]
	region.position.y += region.size.y * kind_data["row"]
	
	# Une brique incassable n'a qu'une image : on ne garde que la première
	if not kind_data["breakable"]:
		region.size.x /= shape_data["states"]
		$Sprite2D.hframes = 1
	
	$Sprite2D.region_rect = region
	points = kind_data["points"] # Met a jour le nombre de point à donner lors de sa destruction
#endregion


#region API public
## Inflige des dégats à la brick.[br][br]
## [b]Params[/b][br]
## - [param damage] : le montant de dégats à infliger
func hit(damage: int) -> void:
	# Les briques incassable sont incassable
	if not _KIND_DATA[kind]["breakable"]:
		return

	# Evite de compter 2 fois une brique comme étant détruite
	if _is_destroyed:
		return
	
	hp -= damage
	
	if hp <= 0:
		# Détruit et indique aux autres process qu'elle est détruite
		_is_destroyed = true
		$Hitbox.set_deferred("disable", true)
		destroyed.emit(_KIND_DATA[kind]["points"], global_position)
		queue_free()
	else:
		# Met a jour l'affichage
		$Sprite2D.frame = _max_hp - hp

## Indique si la brique peut être détruite.[br][br]
## [b]Return[/b][br]
## [code]false[/code] pour une brique incassable, qui ne compte pas pour finir le niveau.
func is_breakable() -> bool:
	return _KIND_DATA[kind]["breakable"]
#endregion
