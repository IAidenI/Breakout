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

const _SPRITE_START := Vector2(43.0, 0.0)
const _SPRITE_SIZE  := Vector2(11.0, 10.0)
const _SPRITE_STEP  := 15

## Nombre de couleurs de paddle disponibles dans la spritesheet.
const COLOR_COUNT   := 6
#endregion


#region Références aux nœuds
@onready var _hitbox := $Hitbox
@onready var _paddle := $Paddle
#endregion


#region Etat privé
var _move_mode :Settings.MoveMode
#endregion


#region Cycle de vie
func _ready() -> void:
	position.x = get_viewport_rect().size.x / 2     # Centre à l'écran
	position.y = get_viewport_rect().size.y * 3 / 4 # 1/4 de l'écran en partant du bas
	
	_move_mode = Settings.move_mode
	
	_paddle.region_rect = get_region_for(Settings.paddle_selected)
	
	# Ecoute le mode de déplacement choisit dans les paramètres
	Settings.move_mode_changed.connect(_on_mode_changed)
	Settings.paddle_selected_changed.connect(_on_color_changed)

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
	return _hitbox.shape.size.x / 2 * scale.x

## Change la largeur du paddle.[br][br]
## [b]Params[/b][br]
## - [param shape] : nouvelle taille du paddle.
func resize(shape: Shape) -> void:
	_set_witdh(_WIDTHS[shape])

## Renvoie la région du paddle d'une couleur donnée dans sa spritesheet.[br][br]
## [b]Params[/b][br]
## - [param color] : index de la couleur, de 0 à [constant COLOR_COUNT] - 1.[br][br]
## [b]Return[/b][br]
## La région du paddle assemblé (embouts et milieu), à utiliser dans un [NinePatchRect]
static func get_region_for(color: int) -> Rect2:
	return Rect2(_SPRITE_START + Vector2(0, color * _SPRITE_STEP), _SPRITE_SIZE)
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
	_paddle.size.x = total
	_paddle.position.x = -total / 2
	_hitbox.shape.size.x = total
#endregion


#region Réaction aux signaux
func _on_mode_changed(move_mode: Settings.MoveMode) -> void:
	_move_mode = move_mode

func _on_color_changed(paddle_select: int) -> void:
	_paddle.region_rect = get_region_for(paddle_select)
#endregion
