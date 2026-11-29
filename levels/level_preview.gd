@tool
class_name LevelPreview
extends Node2D
## Affiche un niveau sans le jouer, pour les aperçus et l'éditeur.
##
## Construit les briques d'un [LevelData] avec un [LevelBuilder], sans balle ni paddle actifs.[br]
## Deux modes : miniature réduite pour remplir son viewport (cartes de sélection), ou taille réelle placée comme en jeu.


#region Paramètres
## Si activé, réduit le niveau pour qu'il remplisse le viewport et masque l'arène.[br]
## Sinon, affiche le niveau à sa taille réelle, placé comme en jeu.
@export var fit_to_viewport := false

## Niveau à afficher. L'aperçu est reconstruit à chaque changement.
@export var level: LevelData:
	set(value):
		level = value
		if is_node_ready():
			_refresh()
#endregion


#region Constantes
const _TOP_MARGIN := 50.0
#region


#region Cycle de vie
func _ready() -> void:
	_refresh()
#endregion


#region Logique interne
# Reconstruit l'aperçu à partir de zéro. Appelée au démarrage et à chaque changement de level ou de fit_to_viewport.
func _refresh() -> void:
	$Bricks.clear()
	
	# Pas encore de niveau : rien à afficher, ce n'est pas une erreur
	if level == null:
		return
	
	# Crée le niveau et en vérifiant les erreurs
	if not level.validate_level():
		print("Une erreur à été détecté dans le niveau.")
		return
	
	var level_size: Vector2 = $Bricks.build(level)
	if fit_to_viewport:
		_fit_to_view_port(level_size)
	else:
		_place_like_in_game(level_size)
	$Arena.visible = not fit_to_viewport

# Réduit le niveau pour qu'il remplisse le viewport en gardant ses proportions, puis le centre.
func _fit_to_view_port(level_size: Vector2) -> void:
	var view_size: Vector2 = get_viewport_rect().size
	var s: float = minf(view_size.x / level_size.x, view_size.y / level_size.y)
	$Bricks.scale = Vector2(s, s)
	$Bricks.position = (view_size - level_size * s) / 2

# Centre le niveau horizontalement en haut de l'écran, à sa taille réelle.
func _place_like_in_game(level_size: Vector2) -> void:
	var screen_width: float = ProjectSettings.get_setting("display/window/size/viewport_width")
	var real_width:   float = level_size.x * $Bricks.scale.x
	$Bricks.position = Vector2((screen_width - real_width) / 2, _TOP_MARGIN)
#endregion
