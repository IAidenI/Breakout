class_name Game
extends Node2D
## Scène principale d'une partie : niveau, balles, paddle, power-ups et écrans de fin.
##
## Charge le niveau reçu du [code]SceneManager[/code], gère les vies, la victoire et l'apparition des power-ups.[br]
## Les effets de power-ups reçoivent la partie en paramètre et passent par [member balls] et [member paddle] pour agir.


#region Constants
const _POWERUP_SCENE := preload("res://entities/powerup/powerup.tscn")
const _POWERUP_RATE: float = 0.5

const _BACKGROUND_SPRITE_START := Vector2.ZERO
const _BACKGROUND_SPRITE_SIZE  := Vector2(32.0, 96.0)
const _BACKGROUND_SPRITE_STEP  := 32

## Nombre de couleurs de fond disponibles dans la spritesheet.
const COLOR_COUNT   := 8

const _POWERUP_DIR := "res://entities/powerup/types/"
#endregion


#region État privé
var _level_scene: PackedScene
var _level: Level
var _powerup_effects: Array[PowerUpEffect]
#endregion


#region Références aux nœuds
## Gestionnaire des balles, utilisé par les effets de power-ups (feu, multi-balles).
@onready var balls: BallManager = $Balls

## Paddle du joueur, utilisé par les effets de power-ups (changement de taille).
@onready var paddle: Paddle = $Arena/Paddle

@onready var _powerups: Node2D = $PowerUps
@onready var _background: TileMapLayer = $Background
@onready var _level_slot: Node2D = $LevelSlot
@onready var _dead_zone: Area2D = $Arena/Deadzone
@onready var _effect_manager: EffectManager = $EffectManager
@onready var _hud: Control = $CanvasLayer/Hud
@onready var _game_over: Control = $CanvasLayer/GameOver
@onready var _victory: Control = $CanvasLayer/Victory
@onready var _pause: Control = $CanvasLayer/Pause

#endregion


#region Cycle de vie
func _ready() -> void:
	_load_powerups()
	_load_level()
	_connect_signals()
	_effect_manager.setup(self)
	balls.spawn_on(paddle)
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	
	_change_background(Settings.background_selected)
	Settings.background_selected_changed.connect(_on_color_changed)
#endregion


#region Entrées
func _unhandled_input(event: InputEvent) -> void:
	var action := "launch_mouse" if Settings.move_mode == Settings.MoveMode.MOUSE else "launch_keyboard"
	if event.is_action_pressed(action):
		balls.launch_all()
#endregion


#region API publique
## Renvoie la région de la balle d'une couleur donnée dans sa spritesheet.[br][br]
## [b]Params[/b][br]
## - [param color] : index de la couleur, de 0 à [constant COLOR_COUNT] - 1.[br][br]
## [b]Return[/b][br]
## La région de la balle.
static func get_region_for(color: int) -> Rect2:
	return Rect2(_BACKGROUND_SPRITE_START + Vector2(color * _BACKGROUND_SPRITE_STEP, 0), _BACKGROUND_SPRITE_SIZE)
#endregion


#region Logique interne
# Construit le niveau reçu du SceneManager et le centre.
# Renvoie false si le niveau est invalide.
func _load_level() -> void:
	# Récupère le niveau à charger
	var chosen: PackedScene = SceneManager.get_param("level")
	if chosen:
		_level_scene = chosen
	
	_level = _level_scene.instantiate()
	_level_slot.add_child(_level)

func _connect_signals() -> void:
	# Partie
	_dead_zone.body_entered.connect(_on_deadzone_body_entered)
	_level.level_cleared.connect(_on_level_cleared)
	_level.brick_destroyed.connect(_on_brick_destroyed)

	# Effets -> HUD
	_effect_manager.effect_started.connect(_hud.on_effect_started)
	_effect_manager.effect_ended.connect(_hud.on_effect_ended)

	# Menus
	_game_over.retry_requested.connect(_on_retry_requested)
	_game_over.main_menu_requested.connect(_on_main_menu_requested)
	_victory.new_game_requested.connect(_on_new_game_requested)
	_victory.main_menu_requested.connect(_on_main_menu_requested)
	_pause.retry_requested.connect(_on_retry_requested)
	_pause.main_menu_requested.connect(_on_main_menu_requested)

func _load_powerups() -> void:
	var result: Array[PowerUpEffect] = []
	var files := Array(ResourceLoader.list_directory(_POWERUP_DIR))
	files.sort()
	for file in files:
		if file.ends_with(".tres"):
			result.append(load(_POWERUP_DIR + file))
	_powerup_effects = result

# Affiche l'écran de fin et fige le jeu. La pause est désactivée pour qu'Échap n'ouvre pas le menu par-dessus.
func _end_game(screen: Control) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	screen.visible = true
	screen.show_results(_level, PlayerState.score)
	_pause.set_process_unhandled_input(false)
	get_tree().paused = true

# Fait tomber un power-up tiré au hasard parmi ceux qui ont un intérêt.
func _spawn_powerup(at: Vector2) -> void:
	var powerup: PowerUp = _POWERUP_SCENE.instantiate()
	var canditates := _powerup_effects.filter(func(effect: PowerUpEffect): return effect.is_available())
	powerup.effect = canditates.pick_random()
	powerup.global_position = at
	powerup.collected.connect(_on_powerup_collected)
	_powerups.add_child.call_deferred(powerup)

func _change_background(background_selected: int) -> void:
	for cell in _background.get_used_cells():
		var source := _background.get_cell_source_id(cell)
		var atlas := _background.get_cell_atlas_coords(cell)
		_background.set_cell(cell, source, Vector2i(background_selected, atlas.y))
#endregion


#region Réaction aux signaux
func _on_color_changed(background_selected: int):
	_change_background(background_selected)

#region Briques
func _on_brick_destroyed(points: int, at: Vector2) -> void:
	PlayerState.score += points
	if randf() < _POWERUP_RATE and not balls.is_fire_active():
		_spawn_powerup(at)

func _on_powerup_collected(effect: PowerUpEffect) -> void:
	_effect_manager.activate(effect)
#endregion

func _on_level_cleared() -> void:
	_end_game(_victory)

func _on_deadzone_body_entered(body: Node2D) -> void:
	if body is not Ball:
		return
	
	# Détruit la balle
	body.queue_free()
	
	# Ne fait rien si il reste des balles
	if balls.count_remaining(body) > 0:
		return
	
	# Enlève une vie si il n'en reste plus
	PlayerState.lives -= 1
	if PlayerState.lives > 0:
		pass
		balls.spawn_on(paddle)
	else:
		_end_game(_game_over)

#region Menu
func _on_retry_requested() -> void:
	PlayerState.reset()
	SceneManager.goto("game", { "level": _level_scene })

func _on_main_menu_requested() -> void:
	SceneManager.goto("main_menu")

func _on_new_game_requested() -> void:
	PlayerState.reset()
	SceneManager.goto("level_selector")
#endregion

#endregion
