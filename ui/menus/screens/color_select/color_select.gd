class_name ColorSelect
extends Control
## Écran de personnalisation : le joueur choisit la couleur de sa balle et de son paddle.
##
## Chaque élément a son propre sélecteur avec un aperçu, et le choix est enregistré dans [code]Settings[/code] dès qu'il change.


#region Signaux
## Émis quand le joueur ferme le menu (bouton retour ou Échap).
signal closed
#endregion


#region Etats privé
var _current_ball       := 0
var _current_paddle     := 0
var _current_background := 0
#endregion


#region Références aux nœuds
@onready var _ball_selector       := $Content/Layout/Selector/Entities/BallSelector
@onready var _paddle_selector     := $Content/Layout/Selector/Entities/PaddleSelector
@onready var _background_selector := $Content/Layout/Selector/BackgroundSelector

@onready var _ball       := $Content/Layout/Selector/Entities/BallSelector/Content/Ball
@onready var _paddle     := $Content/Layout/Selector/Entities/PaddleSelector/Content/Paddle
@onready var _background := $Content/Layout/Selector/BackgroundSelector/Content/Background
#endregion


#region Cycle de vie
func _ready() -> void:
	_current_ball       = Settings.ball_selected
	_current_paddle     = Settings.paddle_selected
	_current_background = Settings.background_selected
	
	_setup(_ball_selector, Ball.COLOR_COUNT, Settings.ball_selected, _show_ball)
	_setup(_paddle_selector, Paddle.COLOR_COUNT, Settings.paddle_selected, _show_paddle)
	_setup(_background_selector, Game.COLOR_COUNT, Settings.background_selected, _show_background)
#endregion


#region Logique interne
# Branche un sélecteur : nombre d'options, choix actuel du joueur, et fonction qui met l'aperçu à jour.
func _setup(selector: CycleSelector, count: int, current: int, on_change: Callable) -> void:
	selector.count = count
	selector.index = current
	selector.index_changed.connect(on_change)
	on_change.call(current)

# Met a jour la nouvelle région et sauvegarde la préférence.
func _show_ball(index: int) -> void:
	_ball.texture.region = Ball.get_region_for(index)
	Settings.ball_selected = index

# Met a jour la nouvelle région et sauvegarde la préférence.
func _show_paddle(index: int) -> void:
	_paddle.region_rect = Paddle.get_region_for(index)
	Settings.paddle_selected = index

# Met a jour la nouvelle région et sauvegarde la préférence.
func _show_background(index: int) -> void:
	_background.texture.region = Game.get_region_for(index)
	Settings.background_selected = index

func _on_back_button_pressed() -> void:
	closed.emit()
#endregion
