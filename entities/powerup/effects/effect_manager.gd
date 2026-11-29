class_name EffectManager
extends Node
## Gère les effets de power-up actifs et leur durée.
##
## Applique chaque effet, lui associe un timer et le retire quand sa durée est écoulée.[br]
## Un seul effet par slot, un nouvel effet du même slot remplace l'ancien, et le même effet relance son timer.[br]
## Émet [signal effect_started] et [signal effect_ended] pour que le HUD affiche les effets en cours.


#region Signaux
## Émis lorsque le timer du power-up est lancé.[br][br]
## [b]Params[/b][br]
## - [param effect] : l'effet lié au power-up.
## - [param timer]  : le timer lié au power-up.
signal effect_started(effect: PowerUpEffect, timer: Timer)
## Émis lorsque le timer du power-up est terminé.[br][br]
## [b]Params[/b][br]
## - [param effect] : l'effet lié au power-up.
signal effect_ended(effect: PowerUpEffect)
#endregion


#region Etats privé
var _game: Game

class _ActiveEffect:
	var effect: PowerUpEffect
	var timer:  Timer
	
	func _init(p_effect: PowerUpEffect, p_timer: Timer) -> void:
		self.effect = p_effect
		self.timer  = p_timer
var _active: Dictionary[PowerUpEffect.Slot, _ActiveEffect] = {}
#endregion


#region Etat public
## Donne au manager l'accès à la partie, nécessaire pour appliquer les effets.[br]
## À appeler une fois au lancement de la partie, avant tout [method activate].[br][br]
## [b]Params[/b][br]
## - [param game] : partie en cours.
func setup(game: Game) -> void:
	_game = game

## Active un effet de power-up.[br]
## Un effet sans durée est appliqué une seule fois. Sinon, il remplace l'effet du même slot, ou relance son timer si c'est le même effet.[br][br]
## [b]Params[/b][br]
## - [param effect] : effet à activer. 
func activate(effect: PowerUpEffect) -> void:
	# Applique simplement l'effet si aucune durée n'est précisé
	if effect.duration <= 0.0:
		effect.apply(_game)
		return
	
	var entry: _ActiveEffect = _active.get(effect.slot)
	if entry == null: # Si aucun effet n'est actif
		entry = _ActiveEffect.new(effect, _create_timer(effect.slot))
		_active[effect.slot] = entry
	elif entry.effect != effect: # Si un autre effet occupe ce slot, on annule l'ancien
		entry.effect.remove(_game)
		effect_ended.emit(entry.effect)
		entry.effect = effect
	
	# Applique l'effet et lance le timer
	effect.apply(_game)
	entry.timer.start(effect.duration)
	effect_started.emit(effect, entry.timer)
#endregion


#region Logique interne
# Crée le timer d'un effet, non démarré.
func _create_timer(slot: PowerUpEffect.Slot) -> Timer:
	var timer := Timer.new()
	timer.one_shot = true
	add_child(timer)
	timer.timeout.connect(_on_timeout.bind(slot))
	return timer
#endregion


#region Réaction aux signaux
# Appelée par le timer d'un effet quand sa durée est écoulée.
func _on_timeout(slot: PowerUpEffect.Slot) -> void:
	var entry: _ActiveEffect = _active[slot]
	entry.effect.remove(_game)
	effect_ended.emit(entry.effect)
	entry.timer.queue_free()
	_active.erase(slot)
#endregion
