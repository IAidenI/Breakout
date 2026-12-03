class_name Ball
extends CharacterBody2D
## Balle qui rebondit sur les murs, le paddle et les briques.
##
## Elle démarre accrochée au paddle et part avec [method launch].[br]
## L'angle de rebond sur le paddle dépend du point d'impact.


#region Constantes
const _LAUNCH_ANGLE     := 10.0
const _SPEED            := 250.0
const _MAX_BOUNCE_ANGLE := 60.0
const _HOLD_OFFSET      := Vector2(0, -15)

const _SPRITE_START := Vector2.ZERO
const _SPRITE_SIZE  := Vector2(11.0, 11.0)
const _SPRITE_STEP  := 16

## Nombre de couleurs de balle disponibles dans la spritesheet.
const COLOR_COUNT   := 6
#endregion


#region Etat public
## Si vrai, la balle détruit les briques d'un coup et les traverse sans rebondir.
var is_on_fire := false
#endregion


#region Etat privé
enum State { HELD, MOVING }
var _state := State.HELD
var _holder: Node2D
#endregion


#region Références aux nœuds
@onready var _sprite := $Sprite2D
#endregion


#region Cycle de vie
func _ready() -> void:
	_sprite.region_rect = get_region_for(Settings.ball_selected)
	
	Settings.ball_selected_changed.connect(_on_color_changed)

func _physics_process(delta: float) -> void:
	# Attend que la balle soit en mouvement
	if _state == State.HELD:
		# Se déplace avec le holder si il existe
		if _holder:
			global_position = _holder.global_position + _HOLD_OFFSET
		return
	
	# Se déplace et vérifie une possible collision
	var collision := move_and_collide(velocity * delta)
	
	if not collision:
		return
	
	# Récupère l'obstacle qui est entré en collision
	var obstacle := collision.get_collider()
	
	# Rebond différent si il s'agit du paddle
	if obstacle is Paddle:
		_bounce_on_paddle(obstacle, collision)
		return
	
	if obstacle is Brick:
		# Ne rebondit pas et détruit complètement la brique si le powerup FIRE est actif
		if is_on_fire and obstacle.is_breakable():
			obstacle.hit(obstacle.hp)
			return
		obstacle.hit(1) # Sinon enlève simplement 1 point de vie
	
	# Rebondit contre l'obstacle
	velocity = velocity.bounce(collision.get_normal())
#endregion


#region API publique (appelée par les autres scripts)
## Accroche la balle à un nœud, qu'elle suit jusqu'au prochain [method launch].[br][br]
## [b]Params[/b][br]
## - [param holder] : nœud que la balle va suivre.
func attach_to(holder: Node2D) -> void:
	_holder = holder
	_state  = State.HELD

## Lance la balle vers le haut avec un angle aléatoire.
## Sans effet si la balle est déjà en mouvement.
func launch() -> void:
	# Ne fait rien si la balle est déjà en mouvement
	if _state != State.HELD:
		return

	# Met la balle en mouvement dans un angle aléatoire compris entre -LAUNCH_ANGLE et LAUNCH_ANGLE
	_state     = State.MOVING
	var angle := randf_range(-_LAUNCH_ANGLE, _LAUNCH_ANGLE)
	velocity   = Vector2.UP.rotated(deg_to_rad(angle)) * _SPEED

## Met la balle en mouvement à vitesse normale, quel que soit son état actuel.[br][br]
## [b]Params[/b][br]
## - [param direction] : direction de départ. Seule la direction compte, la longueur est ignorée.
func launch_in(direction: Vector2) -> void:
	_state = State.MOVING
	velocity = direction.normalized() * _SPEED

## Indique si la balle est en mouvement.[br][br]
## [b]Return[/b][br]
## [code]true[/code] si la balle bouge, [code]false[/code] si elle est accrochée.
func is_moving() -> bool:
	return true if _state == State.MOVING else false

## Renvoie la région de la balle d'une couleur donnée dans sa spritesheet.[br][br]
## [b]Params[/b][br]
## - [param color] : index de la couleur, de 0 à [constant COLOR_COUNT] - 1.[br][br]
## [b]Return[/b][br]
## La région de la balle.
static func get_region_for(color: int) -> Rect2:
	return Rect2(_SPRITE_START + Vector2(0, color * _SPRITE_STEP), _SPRITE_SIZE)
#endregion 


#region Logique interne
func _bounce_on_paddle(paddle: Paddle, collision: KinematicCollision2D) -> void:
	# Convertit la position global de la collision en un point entre -1 et 1
	# 	-1 : le point le plus à gauche du paddle
	# 	 1 : le point le plus à droite du paddle
	var offset: float = (collision.get_position().x - paddle.global_position.x) / paddle.get_half_width()
	offset            = clamp(offset, -1.0, 1.0)
	
	# Rebondit différament en fonction du point de collision
	# Centre du paddle : tout droit. Bords : jusqu'à MAX_BOUNCE_ANGLE de chaque côté.
	var angle: float = deg_to_rad(offset * _MAX_BOUNCE_ANGLE)
	velocity         = Vector2.UP.rotated(angle) * velocity.length()
#endregion


#region Réaction aux signaux
func _on_color_changed(ball_select: int) -> void:
	_sprite.region_rect = get_region_for(ball_select)
#endregion
