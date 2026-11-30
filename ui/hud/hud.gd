@tool
class_name Hud
extends Control
## Interface affichée pendant la partie : vies restantes et power-ups actifs.
##
## Les cœurs sont créés au démarrage selon [constant PlayerState.MAX_LIVES] et se mettent à jour à chaque changement de vies.[br]
## Chaque power-up actif affiche son nom et une barre qui se vide jusqu'à la fin de l'effet.


#region Constantes
const _HUD_SCALE   := 3
const _SCORE_LABEL := "SCORE : "
#endregion


#region Paramètres
## Texture d'un cœur plein, pour une vie restante.
@export var heart_full:  Texture2D

## Texture d'un cœur vide, pour une vie perdue.
@export var heart_empty: Texture2D
#endregion


#region Références aux nœuds
@onready var _bars: Dictionary[String, TextureProgressBar] = {
	"FIRE": $ActiveEffects/Effects/FireProgressBar,
	"LARGE": $ActiveEffects/Effects/LargeProgressBar,
	"SMALL": $ActiveEffects/Effects/SmallProgressBar,
}
@onready var _labels: Dictionary[String, Label] = {
	"FIRE": $ActiveEffects/Effects/FireLabel,
	"LARGE": $ActiveEffects/Effects/LargeLabel,
	"SMALL": $ActiveEffects/Effects/SmallLabel,
}
@onready var _hearts      := $MarginContainer/VBoxContainer/Hearts
@onready var _score_label := $MarginContainer/VBoxContainer/ScoreLabel
#endregion


#region Etats privé
var _timers: Dictionary[String, Timer] = {}
#endregion


#region Cycle de vie
func _ready() -> void:
	for i in PlayerState.MAX_LIVES:
		_build_heart()
	
	if Engine.is_editor_hint():
		return
	
	PlayerState.lives_changed.connect(_on_lives_changed)
	_on_lives_changed(PlayerState.lives) # Affiche l'état actuel sans attendre le premier changement de vies
	
	PlayerState.score_changed.connect(_on_score_changed)
	_on_score_changed(PlayerState.score) # Affiche l'état actuel sans attendre le premier changement de score

func _process(_delta: float) -> void:
	for effect_name in _timers:
		_bars[effect_name].value = _timers[effect_name].time_left
#endregion


#region Logique interne
# Crée un cœur vide dans la rangée. Sa texture est choisie ensuite par _on_lives_changed.
func _build_heart() -> void:
	var heart := TextureRect.new()
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heart.custom_minimum_size = heart_full.get_size() * _HUD_SCALE
	_hearts.add_child(heart)

# Affiche ou masque la ligne d'un effet
func _set_row_visible(effect_name: String, on: bool) -> void:
	_labels[effect_name].visible = on
	_bars[effect_name].visible = on
#endregion


#region Réaction aux signaux
# Les premiers cœurs sont pleins, les suivants vides.
func _on_lives_changed(lives: int) -> void:
	var hearts := _hearts.get_children()
	
	for i in hearts.size():
		hearts[i].texture = heart_full if i < lives else heart_empty

# Les premiers cœurs sont pleins, les suivants vides.
func _on_score_changed(score: int) -> void:
	_score_label.text = _SCORE_LABEL + str(score)

#region Public
## Affiche la ligne d'un effet qui vient de démarrer, avec sa barre pleine.[br]
## Branché sur [signal EffectManager.effect_started].[br][br]
## [b]Params[/b][br]
## - [param effect] : effet démarré.[br]
## - [param timer] : timer de l'effet, lu à chaque frame pour vider la barre.
func on_effect_started(effect: PowerUpEffect, timer: Timer) -> void:
	_timers[effect.display_name] = timer
	_bars[effect.display_name].max_value = effect.duration
	_set_row_visible(effect.display_name, true)

## Masque la ligne d'un effet terminé.[br]
## Branché sur [signal EffectManager.effect_ended].[br][br]
## [b]Params[/b][br]
## - [param effect] : effet terminé.
func on_effect_ended(effect: PowerUpEffect) -> void:
	_timers.erase(effect.display_name)
	_bars[effect.display_name].value = 0
	_set_row_visible(effect.display_name, false)
#endregion

#endregion
