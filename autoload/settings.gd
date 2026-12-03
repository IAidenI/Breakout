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

## Émis quand la balle change de couleur.[br][br]
## [b]Params[/b][br]
## - [param ball_selected] : la nouvelle balle selectionné.
signal ball_selected_changed(ball_selected: int)

## Émis quand le paddle change de couleur.[br][br]
## [b]Params[/b][br]
## - [param paddle_selected] : le nouveeau paddle selectionné.
signal paddle_selected_changed(paddle_selected: int)

## Émis quand le fond change de couleur.[br][br]
## [b]Params[/b][br]
## - [param paddle_selected] : le nouveeau fond selectionné.
signal background_selected_changed(background_selected: int)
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

## Couleur choisi par l'utilisateur pour la balle.
var ball_selected := 0:
	set(value):
		ball_selected = value
		ball_selected_changed.emit(ball_selected)

## Couleur choisi par l'utilisateur pour le paddle.
var paddle_selected := 0:
	set(value):
		paddle_selected = value
		paddle_selected_changed.emit(paddle_selected)

## Couleur choisi par l'utilisateur pour le fond.
var background_selected := 3:
	set(value):
		background_selected = value
		background_selected_changed.emit(background_selected)
#endregion
