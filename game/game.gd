class_name Game
extends Node2D
## Scène principale d'une partie : niveau, balles, paddle, power-ups et écrans de fin.
##
## Charge le niveau reçu du [code]SceneManager[/code], gère les vies, la victoire et l'apparition des power-ups.[br]
## Les effets de power-ups reçoivent la partie en paramètre et passent par [member balls] et [member paddle] pour agir.


#region Constants
const _TOP_MARGIN    := 50.0
const _POWERUP_SCENE := preload("res://entities/powerup/powerup.tscn")
const _POWERUP_RATE: float = 1.0
#endregion


#region Paramètres
## Niveau joué quand la scène est lancée seule, sans passer par la sélection de niveaux (pour tester).
@export var level: LevelData

## Power-ups qui peuvent tomber des briques, tirés au hasard parmi ceux disponibles.
@export var powerup_effects: Array[PowerUpEffect]
#endregion


#region Références aux nœuds
## Gestionnaire des balles, utilisé par les effets de power-ups (feu, multi-balles).
@onready var balls:  BallManager = $Balls

## Paddle du joueur, utilisé par les effets de power-ups (changement de taille).
@onready var paddle: Paddle = $Arena/Paddle
#endregion


#region Cycle de vie
func _ready() -> void:
	if not _load_level(): 
		return
	
	_connect_signals()
	$EffectManager.setup(self)
	$Balls.spawn_on(paddle)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
#endregion


#region Entrées
func _unhandled_input(event: InputEvent) -> void:
	var action := "launch_mouse" if Settings.move_mode == Settings.MoveMode.MOUSE else "launch_keyboard"
	if event.is_action_pressed(action):
		$Balls.launch_all()
#endregion


#region Logique interne
# Construit le niveau reçu du SceneManager et le centre.
# Renvoie false si le niveau est invalide.
func _load_level() -> bool:
	# Récupère le niveau à charger
	var chosen: LevelData = SceneManager.get_param("level")
	if chosen:
		level = chosen
	
	# Crée le niveau et en vérifiant les erreurs
	if not level.validate_level():
		print("Une erreur à été détecté dans le niveau.")
		return false
	
	var level_size: Vector2 = $Bricks.build(level) * $Bricks.scale
	
	# Repositionnement du niveau pour le centrer
	$Bricks.position.x = (get_viewport_rect().size.x - level_size.x) / 2
	$Bricks.position.y = _TOP_MARGIN
	return true

func _connect_signals() -> void:
	# Partie
	$Arena/Deadzone.body_entered.connect(_on_deadzone_body_entered)
	$Bricks.level_cleared.connect(_on_level_cleared)
	$Bricks.brick_destroyed.connect(_on_brick_destroyed)

	# Effets -> HUD
	$EffectManager.effect_started.connect($CanvasLayer/Hud.on_effect_started)
	$EffectManager.effect_ended.connect($CanvasLayer/Hud.on_effect_ended)

	# Menus
	$CanvasLayer/GameOver.retry_requested.connect(_on_retry_requested)
	$CanvasLayer/GameOver.main_menu_requested.connect(_on_main_menu_requested)
	$CanvasLayer/Victory.new_game_requested.connect(_on_new_game_requested)
	$CanvasLayer/Victory.main_menu_requested.connect(_on_main_menu_requested)
	$CanvasLayer/Pause.retry_requested.connect(_on_retry_requested)
	$CanvasLayer/Pause.main_menu_requested.connect(_on_main_menu_requested)

# Affiche l'écran de fin et fige le jeu. La pause est désactivée pour qu'Échap n'ouvre pas le menu par-dessus.
func _end_game(screen: Control) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	screen.visible = true
	$CanvasLayer/Pause.set_process_unhandled_input(false)
	get_tree().paused = true

# Fait tomber un power-up tiré au hasard parmi ceux qui ont un intérêt.
func _spawn_powerup(at: Vector2) -> void:
	var powerup: PowerUp = _POWERUP_SCENE.instantiate()
	var canditates := powerup_effects.filter(func(effect: PowerUpEffect): return effect.is_available())
	powerup.effect = canditates.pick_random()
	powerup.global_position = at
	powerup.collected.connect(_on_powerup_collected)
	$PowerUps.add_child.call_deferred(powerup)
#endregion


#region Réaction aux signaux

#region Briques
func _on_brick_destroyed(at: Vector2) -> void:
	PlayerState.score += 1
	if randf() < _POWERUP_RATE:
		_spawn_powerup(at)

func _on_powerup_collected(effect: PowerUpEffect) -> void:
	$EffectManager.activate(effect)
#endregion

func _on_level_cleared() -> void:
	_end_game($CanvasLayer/Victory)

func _on_deadzone_body_entered(body: Node2D) -> void:
	if body is not Ball:
		return
	
	# Détruit la balle
	body.queue_free()
	
	# Ne fait rien si il reste des balles
	if $Balls.count_remaining(body) > 0:
		return
	
	# Enlève une vie si il n'en reste plus
	PlayerState.lives -= 1
	if PlayerState.lives > 0:
		pass
		$Balls.spawn_on(paddle)
	else:
		_end_game($CanvasLayer/GameOver)

#region Menu
func _on_retry_requested() -> void:
	PlayerState.reset()
	SceneManager.goto("game", { "level": level })

func _on_main_menu_requested() -> void:
	SceneManager.goto("main_menu")

func _on_new_game_requested() -> void:
	PlayerState.reset()
	SceneManager.goto("level_selector")
#endregion

#endregion
