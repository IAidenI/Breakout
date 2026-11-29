class_name SplitEffect
extends PowerUpEffect
## Effet Multi-balles : ajoute une balle à partir d'une balle en mouvement, dans une direction différente.
##
## Effet instantané, sans durée. Les nouvelles balles héritent des effets actifs, comme le feu.[br]
## Sans effet si aucune balle n'est en mouvement.


#region Méthodes redéfinies
## Sépare une balle en deux, dans des directions différentes.[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func apply(game: Game) -> void:
	game.balls.split()
#endregion
