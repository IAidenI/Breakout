@tool
class_name LevelSelectButton
extends HBoxContainer
## Bouton des menus, encadré de deux briques qui changent selon son état.
##
## S'utilise comme un bouton normal : on règle [member label] et on connecte [signal pressed].[br]


#region Signaux
## Émis quand le joueur clique sur le bouton.
signal pressed
#endregion


#region Enums
enum _State { NORMAL, HOVER, PRESSED, SELECTED }
#endregion


#region Constantes
# Apparence de chaque état : région de la brique dans la spritesheet, couleur du texte et ombre.
const _STYLES := {
	_State.NORMAL:   { "region": Rect2( 96.0, 32.0, 16.0, 16.0), "label_color": Color("#9698A5"), "id_color": Color("#464655") },
	_State.HOVER:    { "region": Rect2(112.0,  0.0, 16.0, 16.0), "label_color": Color("#FAF6EE"), "id_color": Color("#9698A5") },
	_State.PRESSED:  { "region": Rect2(112.0, 64.0, 16.0, 16.0), "label_color": Color("#C27F87"), "id_color": Color("#C27F87") },
	_State.SELECTED: { "region": Rect2(112.0, 32.0, 16.0, 16.0), "label_color": Color("#FFE9C4"), "id_color": Color("#CAA05A") },
}
#endregion


#region Paramètres
## Le numéro du niveau a affichiier sur le boutton.
@export var id := "ID":
	set(value):
		id = value
		if is_node_ready():
			_refresh_text()

## Texte affiché sur le bouton.
@export var text := "Label":
	set(value):
		text = value
		if is_node_ready():
			_refresh_text()

## Indique si ce niveau est celui affiché dans l'aperçu.
var is_selected := false:
	set(value):
		is_selected = value
		if is_node_ready():
			_button.queue_redraw()
#endregion


#region Etat publique
## Indique si le niveau a déjà été terminé : une brique verte s'affiche alors à côté du nom.
var is_cleared := false:
	set(value):
		is_cleared = value
		if is_node_ready():
			_refresh_cleared()
#endregion


#region Références aux nœuds
@onready var _selected := $Selected
@onready var _button   := $Button
@onready var _content  := $Button/Content
@onready var _id       := $Button/Content/ID
@onready var _label    := $Button/Content/Text
@onready var _cleared  := $Cleared
#endregion


#region Cycle de vie
func _ready() -> void:
	_refresh_text()
	_refresh_cleared()
	_set_state(_State.NORMAL)
	
	if Engine.is_editor_hint():
		return
	
	_connect_signals()
#endregion


#region Logique interne
# Le bouton n'a pas de texte propre, il prend donc la taille du label.
func _refresh_text() -> void:
	_id.text = id
	_label.text = text
	_refresh_button_size()

# Le bouton n'a pas de texte propre : il prend la taille de son contenu (ID + texte), à chaque changement.
func _refresh_button_size() -> void:
	_button.custom_minimum_size = _content.get_combined_minimum_size()

# La brique reste dans le layout même cachée, pour que tous les boutons aient la même largeur.
func _refresh_cleared() -> void:
	_cleared.modulate.a = 1.0 if is_cleared else 0.0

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
	
	# La sélection passe avant le survol, mais l'appui reste visible pendant le clic
	if is_selected and state != _State.PRESSED:
		state = _State.SELECTED
	_set_state(state)

func _set_state(state: _State) -> void:
	var style: Dictionary = _STYLES[state]
	
	# Change la texture des briques
	_selected.texture.region = style["region"]
	
	# Change la couleur du label
	_label.label_settings.font_color = style["label_color"]
	_id.label_settings.font_color    = style["id_color"]
#endregion
