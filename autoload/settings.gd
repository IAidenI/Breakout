extends Node
## Paramètres du joueur, accessibles partout via [code]Settings[/code].
##
## Autoload qui garde les réglages pendant la session.[br]
## Chaque réglage émet un signal quand il change, pour que les scripts concernés s'adaptent immédiatement.

#region Signaux
## Émis quand le mode de contrôle du paddle change.[br][br]
## [b]Params[/b][br]
## - [param move_mode] : nouveau mode de contrôle.
signal move_mode_changed(move_mode: MoveMode)
#endregion

#region Enums
## Façon dont le joueur contrôle le paddle.
enum MoveMode {
	MOUSE,    ## Le paddle suit la souris, clic pour lancer la balle.
	KEYBOARD, ## Flèches pour se déplacer, Espace pour lancer la balle.
}
#endregion


#region Etats public
## Mode de contrôle actuel du paddle.[br]
## Émet [signal move_mode_changed] à chaque modification.
var move_mode :MoveMode = MoveMode.MOUSE:
	set(value):
		move_mode = value
		move_mode_changed.emit(move_mode)
#endregion
