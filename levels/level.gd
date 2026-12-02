@tool
class_name Level
extends Node2D
## Racine commune de tous les niveaux, suit les briques et détecte la fin du niveau.
##
## Chaque niveau est une scène héritée de [code]level_base.tscn[/code], dans laquelle les briques sont placées à la main sur une grille de 16 px.[br]
## Au démarrage, compte les briques du groupe [code]bricks[/code] et écoute leur destruction.[br]
## Relaie [signal brick_destroyed] à chaque brique cassée et émet [signal level_cleared] quand il n'en reste plus.[br]
## Dans l'éditeur, affiche la zone interdite sous [constant DEAD_ZONE_TOP], réservée au paddle et à la balle.


#region Signaux
## Émis quand la dernière brique du niveau est détruite.
signal level_cleared

## Relaie la destruction d'une brique, pour faire apparaître un power-up.[br][br]
## [b]Params[/b][br]
## - [param points] : le nombre de point que rapporte la brique.
## - [param at] : position globale de la brique détruite.
signal brick_destroyed(points: int, at: Vector2)
#endregion


#region Constantes
## Taille de la zone morte pour le positionnement des briques (dedans se trouve le paddle et la balle).
const DEAD_ZONE_TOP := 400.0
#endregion


#region Paramètres
@export var display_name := ""
@export var number := 0
#endregion


#region Etats privé
var _total     := 0
var _remaining := 0
#endregion


#region Cycle de vie
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	
	# Ecoute la destruction des briques
	for brick: Brick in get_tree().get_nodes_in_group("bricks"):
		brick.destroyed.connect(_on_brick_destroyed)
		if brick.is_breakable():
			_remaining += 1 # Compte en même temps le nombre de brique totale
	
	_total = _remaining

func _draw() -> void:
	# Ne fait rien si il ne s'agit pas de l'editeur
	if not Engine.is_editor_hint():
		return
	
	var width:  float = ProjectSettings.get_setting("display/window/size/viewport_width")
	var height: float = ProjectSettings.get_setting("display/window/size/viewport_height")
	
	var dead_zone := Rect2(0, DEAD_ZONE_TOP, width, height - DEAD_ZONE_TOP)
	
	# Zone interdite
	draw_rect(dead_zone, Color(1, 0, 0, 0.2))
	draw_rect(dead_zone, Color(1, 0, 0, 0.6), false)
#endregion


#region API publique
## Compte les briques cassables encore présentes dans le niveau.[br]
## Au lancement, c'est le nombre total de briques à casser. Pendant la partie, il diminue à chaque brique détruite.[br][br]
## [b]Return[/b][br]
## Le nombre de briques cassables restantes.
func get_bricks_count() -> int:
	return _get_bricks().filter(func(b: Brick): return b.is_breakable()).size()

## Compte les briques incassables du niveau.[br][br]
## [b]Return[/b][br]
## Le nombre de briques incassables.
func get_unbreakable_count() -> int:
	return _get_bricks().filter(func(b: Brick): return not b.is_breakable()).size()

## Additionne les points de toutes les briques cassables encore présentes.[br]
## Au lancement, c'est le score maximum du niveau. Pendant la partie, il diminue à chaque brique détruite.[br][br]
## [b]Return[/b][br]
## Le total des points des briques restantes.
func get_max_score_count() -> int:
	var total := 0
	for brick: Brick in _get_bricks():
		if brick.is_breakable():
			total += brick.points
	return total

## Meilleur score du joueur sur ce niveau. Pas encore implémenté : renvoie toujours 0.[br][br]
## [b]Return[/b][br]
## Le meilleur score, ou [code]0[/code] s'il n'y en a pas.
func get_best_count() -> int:
	return 0

## Compte les briques qui restent à casser pour finir le niveau.[br]
## Contrairement à [method get_bricks_count], il ne recompte pas les briques : il suit le compteur mis à jour à chaque destruction.[br][br]
## [b]Return[/b][br]
## Le nombre de briques restantes.
func get_remaining_count() -> int:
	return _remaining

## Donne le nombre de briques à casser au début du niveau, qui ne change pas pendant la partie.[br][br]
## [b]Return[/b][br]
## Le nombre total de briques cassables.
func get_total_count() -> int:
	return _total
#endregion


#region Logique interne
func _get_bricks() -> Array:
	return get_tree().get_nodes_in_group("bricks").filter(func(b): return is_ancestor_of(b))
#endregion


#region Réaction aux signaux
func _on_brick_destroyed(points: int, at: Vector2) -> void:
	brick_destroyed.emit(points, at)
	_remaining -= 1
	if _remaining <= 0:
		level_cleared.emit()
#endregion
