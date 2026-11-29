@tool
class_name PowerUp
extends Area2D
## Capsule de power-up qui tombe après la destruction d'une brique.
##
## Descend en ligne droite. Si le paddle l'attrape, elle émet [signal collected] avec son effet puis disparaît.[br]
## L'effet appliqué est défini par la ressource [member effect], qui donne aussi l'icône affichée.


#region Signaux
## Émis quand le power-up est récupéré.[br][br]
## [b]Params[/b][br]
## - [param effect] : l'effet lié au power-up.
signal collected(effect: PowerUpEffect)
#endregion


#region Paramètres
## Effet appliqué quand le paddle attrape la capsule. Définit aussi l'icône affichée.
@export var effect: PowerUpEffect:
	set(value):
		effect = value
		if is_node_ready():
			_refresh()
#endregion


#region Constantes
const _SPEED: float = 100.0
#endregion


#region Cycle de vie
func _ready() -> void:
	_refresh()

func _physics_process(delta: float) -> void:
	# Permet de ne pas faire déplacer le powerup dans l'éditeur (à cause du @tool)
	if Engine.is_editor_hint():
		return
	position.y += _SPEED * delta
#endregion


#region Logique interne
func _refresh():
	# Applique la texture demandé
	$Sprite2D.texture = effect.icon if effect else null
#endregion


#region Réaction aux signaux
func _on_body_entered(body: Node2D) -> void:
	if body is Paddle:
		collected.emit(effect)
		queue_free()
#region
