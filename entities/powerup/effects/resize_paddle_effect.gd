class_name ResizePaddleEffect
extends PowerUpEffect
## Effet de taille : change la largeur du paddle pendant une durée limitée.
##
## Sert à la fois pour Large (bonus) et Small (malus), selon le [member shape] réglé dans le [code].tres[/code].[br]
## À la fin de l'effet, le paddle reprend sa taille normale.[br]
## Large et Small partagent le même slot : attraper l'un remplace l'autre.


#region Paramètres
@export var shape: Paddle.Shape = Paddle.Shape.NORMAL
#endregion


#region Méthodes redéfinies
## Redimensionne le paddle selon [member shape].[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func apply(game: Game) -> void:
	game.paddle.resize(shape)

## Remet le paddle à sa taille normale.[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func remove(game: Game) -> void:
	game.paddle.resize(Paddle.Shape.NORMAL)
#endregion
