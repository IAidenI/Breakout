class_name PowerUpEffect
extends Resource
## Classe de base de tous les effets de power-up.
##
## Chaque effet hérite de cette classe et redéfinit [method apply], [method remove] et [method is_available].[br]
## Les valeurs (icône, nom, durée, slot) se règlent dans un fichier [code].tres[/code] par power-up.[br]
## Deux effets du même [member slot] ne peuvent pas être actifs en même temps : le nouveau remplace l'ancien.


#region Enums
enum Slot { NONE, SIZE, FIRE }
#endregion


#region Paramètres
## Icône de la capsule qui tombe, aussi affichée dans le HUD.
@export var icon: Texture2D

## Nom affiché dans le HUD pendant que l'effet est actif.
@export var display_name := ""

## Durée de l'effet en secondes. 0 = effet instantané, sans timer.
@export var duration := 0.0

## Catégorie de l'effet : deux effets du même slot ne peuvent pas être actifs en même temps.[br]
## Laisser à NONE pour un effet instantané.
@export var slot := Slot.NONE
#endregion


#region API public
## Applique l'effet. À redéfinir dans chaque effet.[br][br]
## [b]Params[/b][br]
## - [param _game] : partie en cours, pour accéder au paddle, aux balles, etc.
func apply(_game: Game) -> void:
	pass

## Annule l'effet quand sa durée est écoulée. À redéfinir si l'effet a une durée.[br][br]
## [b]Params[/b][br]
## - [param _game] : partie en cours.
func remove(_game: Game) -> void:
	pass

## Indique si l'effet peut apparaître. À redéfinir pour bloquer un effet inutile (ex : Vie quand les vies sont au max).[br][br]
## [b]Return[/b][br]
## [code]true[/code] par défaut : l'effet est toujours disponible.
func is_available() -> bool:
	return true
#region
