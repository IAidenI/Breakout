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
## - [param at] : position globale de la brique, pour y faire apparaître un power-up.
signal destroyed(at: Vector2)
#endregion


#region Enums
enum Type { NONE = -1, FLAT, WIDE, SQUARE }
#endregion


#region Paramètres
## Type de brique : définit son apparence et ses points de vie.
@export var type :Type:
	set(value):
		type = value
		if is_node_ready():
			_apply_type()
#endregion


#region Constantes
const _TYPE_DATA := {
	Type.FLAT:   { "region": Rect2(  0, 7, 96,  9), "states": 3 },
	Type.WIDE:   { "region": Rect2(112, 0, 96, 16), "states": 3 },
	Type.SQUARE: { "region": Rect2(224, 0, 32, 16), "states": 2 },
}
#endregion


#region Etats public
## La vie relative à la brique
var hp: int = 0
#endregion


#region Etats privé
var _max_hp: int        = 0
var _is_destroyed: bool = false
#endregion


#region Fonctions statiques
## Renvoie la taille d'une brique selon son type, sans avoir à l'instancier.[br]
## Utile pour calculer une grille avant de créer les briques.[br][br]
## [b]Params[/b][br]
## - [param type] : type de brique dont on veut la taille.[br][br]
## [b]Return[/b][br]
## La taille de la brique en pixels, sans le scale du nœud parent.
static func get_size_for(t: Type) -> Vector2:
	var data: Dictionary = _TYPE_DATA[t]
	return Vector2(data["region"].size.x / data["states"], data["region"].size.y)
#endregion


#region Cycle de vie
func _ready() -> void:
	_apply_type()
#endregion


#region Logique interne
func _apply_type() -> void:
	var data: Dictionary = _TYPE_DATA[type]
	
	_max_hp = data["states"]
	hp      = _max_hp
	
	# Met a jour le visuel en fonction du type choisi
	$Sprite2D.region_rect = data["region"]
	$Sprite2D.hframes     = data["states"]
	$Sprite2D.frame       = 0
	
	# Met a jour la hitbox en fonction du type choisi
	$Hitbox.shape = $Hitbox.shape.duplicate()
	$Hitbox.shape.size.x = data["region"].size.x / data["states"]
	$Hitbox.shape.size.y = data["region"].size.y
#endregion


#region API public
## Inflige des dégats à la brick.[br][br]
## [b]Params[/b][br]
## - [param damage] : le montant de dégats à infliger
func hit(damage: int) -> void:
	# Evite de compter 2 fois une brique comme étant détruite
	if _is_destroyed:
		return
	
	hp -= damage
	
	if hp <= 0:
		# Détruit et indique aux autres process qu'elle est détruite
		_is_destroyed = true
		$Hitbox.set_deferred("disable", true)
		destroyed.emit(global_position)
		queue_free()
	else:
		# Met a jour l'affichage
		$Sprite2D.frame = _max_hp - hp
#endregion
