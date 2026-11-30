class_name BrickKind
extends Resource
## Type de brique : apparence, résistance et valeur.


## Ligne de la couleur dans la spritesheet des briques.
@export var sprite_row := 0

## Points rapportés quand la brique est détruite.
@export var points := 10

## Caractère qui représente ce type dans le layout des niveaux.
@export var layout_char := "r"
