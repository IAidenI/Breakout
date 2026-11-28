class_name Paddle
extends CharacterBody2D
## Raquette contrôlée par le joueur, qui renvoie la balle.
##
## Se déplace à la souris ou au clavier selon le mode choisi dans les paramètres.[br]
## Sa largeur change avec [method resize] : le sprite est composé de deux embouts fixes et d'un milieu étiré.[br]
## Seul le dessus renvoie la balle, les côtés la laissent passer.


#region Enums
enum Shape { LARGE, NORMAL, SMALL }
#endregion


#region Constantes
const _WIDTHS := {
	Shape.SMALL:  20.0,
	Shape.NORMAL: 32.0,
	Shape.LARGE:  44.0,
}
const _CAP_WIDTH    := 4.0   # Largeur d'un bout (gauche ou droite)
const _MIDDLE_WIDTH := 3.0   # Largeur du milieu dans la texture
const _SPEED        := 300.0
#endregion


#region Etat privé
var _move_mode :Settings.MoveMode
#endregion


#region Cycle de vie
func _ready() -> void:
	position.x = get_viewport_rect().size.x / 2     # Centre à l'écran
	position.y = get_viewport_rect().size.y * 3 / 4 # 1/4 de l'écran en partant du bas
	
	_move_mode = Settings.move_mode
	
	# Ecoute le mode de déplacement choisit dans les paramètres
	Settings.move_mode_changed.connect(_on_mode_changed)

func _physics_process(delta: float) -> void:
	# Mode de déplacement en fonction des paramètres choisi
	if _move_mode == Settings.MoveMode.MOUSE:
		_move_with_mouse(delta)
	elif _move_mode == Settings.MoveMode.KEYBOARD:
		_move_with_keyboard()
#endregion


#region API public
## Renvoie la moitier de la largeur du paddle.[br][br]
## [b]Return[/b][br]
## La moitier de la largeur en pixels, scale du paddle compris.
func get_half_width() -> float:
	return $Hitbox.shape.size.x / 2 * scale.x

## Change la largeur du paddle.[br][br]
## [b]Params[/b][br]
## - [param shape] : nouvelle taille du paddle.
func resize(shape: Shape) -> void:
	_set_witdh(_WIDTHS[shape])
#endregion


#region Logique interne
func _move_with_keyboard() -> void:
	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * _SPEED
	move_and_slide()

func _move_with_mouse(delta: float) -> void:
	var mouse_pos_x :float = get_global_mouse_position().x
	velocity.x = (mouse_pos_x - global_position.x) / delta
	move_and_slide()

func _set_witdh(total: float) -> void:
	var middle := total - 2 * _CAP_WIDTH
	var half   := total / 2
	
	# Le sprite du milieu fait _MIDDLE_WIDTH px : on l'étire pour combler l'espace entre les embouts
	$Visual/Middle.scale.x = middle / _MIDDLE_WIDTH
	
		# Les sprites sont centrés : on décale chaque embout d'une demi-largeur vers l'intérieur
	$Visual/Left.position.x  = -half + _CAP_WIDTH / 2
	$Visual/Right.position.x = half - _CAP_WIDTH / 2
	
	$Hitbox.shape.size.x = total
#endregion


#region Réaction aux signaux
func _on_mode_changed(move_mode: Settings.MoveMode) -> void:
	_move_mode = move_mode
#endregion
