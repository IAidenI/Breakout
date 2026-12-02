@tool
class_name MenuActionButton
extends HBoxContainer
## Bouton des menus, encadré de deux briques qui changent selon son état.
##
## S'utilise comme un bouton normal : on règle [member label] et on connecte [signal pressed].[br]


#region Signaux
## Émis quand le joueur clique sur le bouton.
signal pressed
#endregion


#region Enums
enum _State { NORMAL, HOVER, PRESSED }
#endregion


#region Constantes
# Apparence de chaque état : région de la brique dans la spritesheet, couleur du texte et ombre.
const _STYLES := {
	_State.NORMAL:  { "region": Rect2( 96.0, 32.0, 16.0, 16.0),  "color": Color("#9698A5"), "shadow": false },
	_State.HOVER:   { "region": Rect2(112.0, 32.0, 16.0, 16.0), "color": Color("#FFE9C4"), "shadow": true },
	_State.PRESSED: { "region": Rect2(112.0, 64.0, 16.0, 16.0), "color": Color("#C27F87"), "shadow": true },
}
#endregion


#region Paramètres
## Texte affiché sur le bouton.
@export var text := "Label":
	set(value):
		text = value
		if is_node_ready():
			_refresh_text()
#endregion


#region Références aux nœuds
@onready var _left_part  := $Left
@onready var _button     := $Button
@onready var _label      := $Button/Label
@onready var _right_part := $Right
#endregion


#region Cycle de vie
func _ready() -> void:
	_refresh_text()
	_set_state(_State.NORMAL)
	
	if Engine.is_editor_hint():
		return
	
	_connect_signals()
#endregion


#region Logique interne
# Le bouton n'a pas de texte propre, il prend donc la taille du label.
func _refresh_text() -> void:
	_label.text = text
	_button.custom_minimum_size = _label.get_minimum_size()

func _connect_signals() -> void:
	_button.pressed.connect(pressed.emit)
	_button.draw.connect(_refresh_state)
	_button.mouse_exited.connect(_button.release_focus)

# Le bouton connaît son état exact, on le relit à chaque redessin.
func _refresh_state() -> void:
	var state := _State.NORMAL
	match _button.get_draw_mode():
		BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED:
			state = _State.PRESSED
		BaseButton.DRAW_HOVER:
			state = _State.HOVER
	
	if _button.has_focus() and state == _State.NORMAL:
		state = _State.HOVER
	_set_state(state)

func _set_state(state: _State) -> void:
	var style: Dictionary = _STYLES[state]
	
	# Change la texture des briques
	_left_part.texture.region  = style["region"]
	_right_part.texture.region = style["region"]
	
	# Change la couleur du label
	_label.label_settings.font_color = style["color"]
	_label.label_settings.shadow_color.a = 1.0 if style["shadow"] else 0.0
#endregion
