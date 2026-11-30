class_name BallManager
extends Node2D
## Gère toutes les balles en jeu.
##
## Crée les balles, les lance et leur applique les effets des power-ups actifs.[br]
## Les balles créées pendant un effet en héritent automatiquement.

#region Constantes
const _BALL_SCENE  := preload("res://entities/ball/ball.tscn")
const _SPLIT_ANGLE := 20.0
#endregion


#region État privé
var _fire := false
#endregion


#region API publique (appelée par les autres scripts)
## Crée une balle accrochée au nœud donné, prête à être lancée.[br][br]
## [b]Params[/b][br]
## - [param holder] : nœud que la balle va suivre.
func spawn_on(holder: Node2D) -> void:
	var ball := _create_ball()
	ball.attach_to(holder)
	add_child.call_deferred(ball)

## Lance toutes les balles encore accrochées.[br]
## Celles déjà en mouvement ne sont pas affectées.
func launch_all() -> void:
	for ball in get_children():
		ball.launch()


#region Effet des power-ups
## Active ou désactive le feu sur toutes les balles, y compris celles créées ensuite.[br][br]
## [b]Params[/b][br]
## - [param on] : [code]true[/code] pour activer, [code]false[/code] pour désactiver.
func set_fire(on: bool) -> void:
	_fire = on
	for ball in get_children():
		ball.is_on_fire = on

## Ajoute une balle qui part de la position d'une balle en mouvement, avec un angle différent.[br]
## Sans effet si aucune balle n'est en mouvement.
func split() -> void:
	# Récupère une balle en mouvement
	var source: Ball = _get_moving_ball()
	if not source:
		return
	
	# Calcul un angle pour la nouvelle balle
	var angle := randf_range(-_SPLIT_ANGLE, _SPLIT_ANGLE)
	
	# Crée la nouvelle balle
	var ball := _create_ball()
	ball.global_position = source.global_position
	ball.launch_in(source.velocity.rotated(deg_to_rad(angle)))
	add_child.call_deferred(ball)
#endregion


## Compte les balles encore en jeu, sauf celle passée en paramètre.[br]
## Les balles en cours de suppression sont ignorées.[br][br]
## [b]Params[/b][br]
## - [param excluding] : balle à ne pas compter.[br][br]
## [b]Return[/b][br]
## Le nombre de balles restantes.
func count_remaining(excluding: Node) -> int:
	return get_children().filter(
		func(ball: Ball): return ball != excluding and not ball.is_queued_for_deletion()
	).size()

## Indique si l'effet de feu est actif ou non.
## [b]Return[/b][br]
## [code]true[/code] si la balle est en feu, [code]false[/code] si elle ne l'est pas.
func is_fire_active() -> bool:
	return _fire
#endregion
 
 
#region Logique interne
# Parcours toutes les balles attachées et renvoie la première balle en mouvement rencontré.
# Renvoie null si aucune ne l'est.
func _get_moving_ball() -> Ball:
	for ball in get_children():
		if ball.is_moving():
			return ball
	return null

# Crée une nouvelle balle en lui appliquant les effets actifs
func _create_ball() -> Ball:
	var ball: Ball = _BALL_SCENE.instantiate()
	ball.is_on_fire = _fire
	return ball
#endregion
