@tool
class_name Background
extends Control
## Fond des menus : une couleur unie avec une grille discrète par-dessus.
##
## Tout est dessiné dans [method _draw] et s'adapte à la taille du nœud : en Full Rect, la grille couvre tout l'écran.


#region Constants
const _BACKGROUND_COLOR := Color("#0c0b12")

const _GRID_SIZE  := Vector2(32.0, 32.0)
const _GRID_THICK := 2.0
const _GRID_COLOR := Color("#14131c")
#endregion


#region Référence aux nœuds
@onready var _bricks := $Bricks
#endregion


#region Cycle de vie
func _draw() -> void:
	# Fond entier uni
	draw_rect(Rect2(Vector2.ZERO, size), _BACKGROUND_COLOR)
	
	_draw_grid(_GRID_SIZE, _GRID_COLOR, _GRID_THICK)
#endregion


#region API publique
## Affiche ou masque les briques du fond.[br][br]
## [b]Params[/b][br]
## - [param on] : [code]true[/code] pour les afficher, [code]false[/code] pour les masquer.
func bricks(on: bool) -> void:
	_bricks.visible = on
#endregion


#region Logique interne
func _draw_grid(cell_size: Vector2, color: Color, thick: float) -> void:
	for x in range(0, int(size.x) + 1, int(cell_size.x)):
		draw_line(Vector2(x, 0), Vector2(x, size.y), color, thick)
	
	for y in range(0, int(size.y) + 1, int(cell_size.y)):
		draw_line(Vector2(0, y), Vector2(size.x, y), color, thick)
#endregion
