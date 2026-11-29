@tool
class_name LevelData
extends Resource
## Données d'un niveau : disposition des briques et taille de la grille.
##
## Chaque niveau est un fichier [code].tres[/code] dont le [member layout] décrit la grille ligne par ligne, avec un caractère par case.[br]
## Le [member type] définit la taille des cases : en NORMAL les briques sont plates, en LARGE elles sont larges et les carrées sont autorisées.[br]
## Lu par le [code]LevelBuilder[/code] pour construire le niveau, et par les aperçus de la sélection de niveaux.


#region Enums
enum Type { NORMAL, LARGE }
#endregion


#region Constantes
const _BRICK_ID  := "X"
const _SQUARE_ID := "S"
const _VOID_ID   := "."
const _VALIDATE_CHAR: Array[String] = [ _BRICK_ID, _SQUARE_ID, _VOID_ID ]
#endregion


#region Paramètres
## Disposition des briques, une chaîne par ligne et un caractère par case.[br]
@export var layout: Array[String]

## Taille des cases de la grille. Définit aussi les briques autorisées dans [member layout].
@export var type:   Type
#endregion


#region Etats public
## Vérifie que le layout ne contient que des caractères valides pour le type de niveau.[br]
## Affiche une erreur sur le premier caractère invalide trouvé.[br][br]
## [b]Return[/b][br]
## [code]true[/code] si le niveau est valide, [code]false[/code] sinon.
func validate_level() -> bool:
	for row in layout:
		for cell in row:
			# Vérifie si il ne s'agit pas d'un caractère invalide
			if cell not in _VALIDATE_CHAR:
				print("Erreur sur : ", cell)
				return false
			
			# Vérifie si le bon type de brique à été utilisé
			if type == Type.NORMAL:
				if cell == _SQUARE_ID:
					print("Erreur sur : ", cell)
					return false
	return true

## Traduit un caractère du layout en type de brique, selon le type du niveau.[br][br]
## [b]Params[/b][br]
## - [param cell] : caractère d'une case du layout.[br][br]
## [b]Return[/b][br]
## Le type de brique correspondant, ou [constant Brick.Type.NONE] pour une case vide.de.
func char_to_brick_type(cell: String) -> Brick.Type:
	if cell == _BRICK_ID:
		return Brick.Type.FLAT if type == Type.NORMAL else Brick.Type.WIDE
	elif cell == _SQUARE_ID:
		return Brick.Type.SQUARE
	else: # c == VOID_ID
		return Brick.Type.NONE

## Donne la taille d'une case de la grille, selon le type du niveau.[br][br]
## [b]Return[/b][br]
## La taille d'une case en pixels, sans le scale du parent.
func get_cell_size() -> Vector2:
	if type == Type.NORMAL:
		return Brick.get_size_for(Brick.Type.FLAT)
	else: # type == Type.LARGE:
		return Brick.get_size_for(Brick.Type.SQUARE)
#endregion
