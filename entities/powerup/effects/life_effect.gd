class_name LifeEffect
extends PowerUpEffect
## Effet Vie : donne une vie supplémentaire au joueur.
##
## Effet instantané, sans durée.[br]
## N'apparaît pas quand le joueur a déjà le maximum de vies.


#region Méthodes redéfinies
## Ajoute une vie au joueur.[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func apply(_game: Game) -> void:
	PlayerState.lives += 1

## Remet le paddle à sa taille normale.[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func is_available() -> bool:
	return PlayerState.lives < PlayerState.MAX_LIVES
#endregion
