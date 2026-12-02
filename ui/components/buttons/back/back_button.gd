@tool
class_name BackButton
extends Button
## Bouton de retour en arrière, avec une icône qui change selon son état.
##
## S'utilise comme un bouton normal : on règle [member label] et on connecte [signal BaseButton.pressed].


#region Enums
enum _State { NORMAL, HOVER, PRESSED }
#endregion


#region Constantes
# Apparence de chaque état : région de la brique dans la spritesheet, couleur du texte et ombre.
const _STYLES := {
	_State.NORMAL:  { "region": Rect2(112.0,  0.0, 16.0, 16.0),  "color": Color("#9698A5"), "shadow": false },
	_State.HOVER:   { "region": Rect2(112.0, 32.0, 16.0, 16.0), "color": Color("#FFE9C4"), "shadow": true },
	_State.PRESSED: { "region": Rect2(112.0, 64.0, 16.0, 16.0), "color": Color("#C27F87"), "shadow": true },
}
#endregion


#region Paramètres
## Texte affiché sur le bouton.
@export var label := "BACK":
	set(value):
		label = value
		if is_node_ready():
			_label.text = label
#endregion


#region Références aux nœuds
@onready var _content := $Content
@onready var _icon    := $Content/Icon
@onready var _label   := $Content/Label
#endregion


#region Cycle de vie
func _ready() -> void:
	_content.minimum_size_changed.connect(_refresh_size)
	_label.text = label
	_refresh_size()
	_set_state(_State.NORMAL)
	
	if Engine.is_editor_hint():
		return
	
	_connect_signals()
#endregion


#region Logique interne
# Le bouton n'a pas de texte propre : il prend la taille de son contenu, à chaque changement.
func _refresh_size() -> void:
	custom_minimum_size = _content.get_combined_minimum_size()

func _connect_signals() -> void:
	draw.connect(_refresh_state)
	mouse_exited.connect(release_focus)

# Le bouton connaît son état exact, on le relit à chaque redessin.
func _refresh_state() -> void:
	var state := _State.NORMAL
	match get_draw_mode():
		BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED:
			state = _State.PRESSED
		BaseButton.DRAW_HOVER:
			state = _State.HOVER
	
	if has_focus() and state == _State.NORMAL:
		state = _State.HOVER
	_set_state(state)

func _set_state(state: _State) -> void:
	var style: Dictionary = _STYLES[state]
	
	# Change la texture des briques
	_icon.texture.region  = style["region"]
	
	# Change la couleur du label
	_label.label_settings.font_color = style["color"]
	_label.label_settings.shadow_color.a = 1.0 if style["shadow"] else 0.0
#endregion
