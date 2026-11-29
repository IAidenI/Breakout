class_name FireEffect
extends PowerUpEffect
## Effet Feu : les balles traversent les briques et les détruisent d'un coup.
##
## Toutes les balles en jeu prennent feu, ainsi que celles créées pendant l'effet.[br]
## Le feu s'éteint quand la durée réglée dans le [code].tres[/code] est écoulée.


#region Méthodes redéfinies
## Met en feu toutes les balles.[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func apply(game: Game) -> void:
	game.balls.set_fire(true)

## Remet les balles sans effet de feu.[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func remove(game: Game) -> void:
	game.balls.set_fire(false)
#endregion
