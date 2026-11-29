@tool
class_name LevelBuilder
extends Node2D
## Construit un niveau à partir d'un [LevelData] et suit les briques restantes.
##
## Place les briques ligne par ligne selon le layout, puis compte celles qui restent.[br]
## Relaie la destruction de chaque brique et émet [signal level_cleared] quand il n'en reste plus.[br]
## En [code]@tool[/code] pour que les aperçus de niveau s'affichent aussi dans l'éditeur.


#region Signaux
## Émis quand la dernière brique du niveau est détruite.
signal level_cleared

## Relaie la destruction d'une brique, pour faire apparaître un power-up.[br][br]
## [b]Params[/b][br]
## - [param at] : position globale de la brique détruite.
signal brick_destroyed(at: Vector2)
#endregion


#region Paramètres
## Scène instanciée pour chaque brique du niveau.
@export var brick_scene: PackedScene
#endregion


#region Etats privé
var _remaining: int = 0
#endregion


#region API public
## Construit le niveau décrit par [param data], à partir du coin haut-gauche du nœud.[br]
## Les briques sont ajoutées comme enfants et comptées pour détecter la fin du niveau.[br][br]
## [b]Params[/b][br]
## - [param data] : niveau à construire.[br][br]
## [b]Return[/b][br]
## La taille du niveau en pixels, sans le scale du nœud. Utile pour le centrer.
func build(data: LevelData) -> Vector2:
	var cursor     := Vector2.ZERO
	var level_size := Vector2.ZERO
	var cell_size:    Vector2 = data.get_cell_size()
	
	# Parcours le niveau par ligne puis colonne
	for row in data.layout:
		for cell in row:
			var type: int = data.char_to_brick_type(cell)
			
			# Si il s'agit d'une brique
			if type != Brick.Type.NONE:
				_spawn_brick(type, cursor)
				cursor.x += Brick.get_size_for(type).x
			else: # Si il s'agit d'un bloc vide
				cursor.x += cell_size.x
		
		# Retour à la ligne, on garde la ligne la plus large comme largeur du niveau
		level_size.x = maxf(level_size.x, cursor.x)
		cursor.x = 0
		cursor.y += cell_size.y
	level_size.y = cursor.y
	return level_size

## Supprime toutes les briques du niveau et remet le compteur à zéro.
func clear() -> void:
	for child in get_children():
		child.queue_free()
	_remaining = 0
#endregion


#region Logique interne
## Crée une brique d'un type donné, son coin haut-gauche à la position donnée
func _spawn_brick(type: Brick.Type, top_left: Vector2) -> void:
	var brick: Brick = brick_scene.instantiate()
	brick.type = type
	brick.position = top_left + Brick.get_size_for(type) / 2
	add_child(brick)
	
	brick.destroyed.connect(_on_brick_destroyed)
	_remaining += 1
#endregion


#region Réaction aux signaux
func _on_brick_destroyed(at: Vector2) -> void:
	brick_destroyed.emit(at)
	_remaining -= 1
	if _remaining <= 0:
		level_cleared.emit()
#endregion
