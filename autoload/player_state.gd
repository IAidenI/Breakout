extends Node
## État du joueur pour la session en cours : vies, score et progression.
##
## Autoload accessible partout via [code]PlayerState[/code].[br]
## Les vies et le score sont remis à zéro à chaque partie avec [method reset], la progression est conservée.[br]
## Le HUD écoute [signal lives_changed] pour mettre à jour l'affichage des cœurs.


#region Signaux
## Émis à chaque changement du nombre de vies.[br][br]
## [b]Params[/b][br]
## - [param lives] : nouveau nombre de vies.
signal lives_changed(lives: int)

## Émis à chaque changement du score.[br][br]
## [b]Params[/b][br]
## - [param score] : nouveau score.
signal score_changed(score: int)
#endregion


#region Constantes
## Nombre de vies maximum, et nombre de vies au début d'une partie.
const MAX_LIVES := 3
#region


#region Etats public
## Vies restantes du joueur, jamais au-dessus de [constant MAX_LIVES].[br]
## Émet [signal lives_changed] à chaque modification.
var lives := MAX_LIVES:
	set(value):
		if value > MAX_LIVES:
			return
		lives = value
		lives_changed.emit(lives)

## Score de la partie en cours.
var score := 0:
	set(value):
		score = value
		score_changed.emit(score)

## Liste des niveaux completé.
var completed_levels: Array[int]
#endregion


#region API public
## Remet les vies et le score à zéro pour une nouvelle partie.[br]
func reset() -> void:
	lives = MAX_LIVES
	score = 0
#endregion
