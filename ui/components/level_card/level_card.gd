@tool
class_name LevelCard
extends PanelContainer
## Carte de la sélection de niveaux : titre, aperçu du niveau et bouton pour le lancer.
##
## L'aperçu est mis à jour dès qu'un paramètre change, y compris dans l'éditeur grâce à [code]@tool[/code].


#region Paramètres
## Titre affiché en haut de la carte.
@export var title: String = "Title":
	set(value):
		title = value
		if is_node_ready():
			_update()

## Texte du bouton de lancement.
@export var button_text: String = "Select":
	set(value):
		button_text = value
		if is_node_ready():
			_update()

## Niveau affiché dans l'aperçu et lancé au clic sur le bouton.
@export var level :PackedScene:
	set(value):
		level = value
		if is_node_ready():
			_update()
#endregion


#region Références aux nœuds
@onready var _viewport: SubViewport = $VBoxContainer/SubViewportContainer/SubViewport
#endregion


#region Cycle de vie
func _ready() -> void:
	_update()
#endregion


#region Logique interne
func _update() -> void:
	$VBoxContainer/Title.text = title
	$VBoxContainer/SelectButton.text = button_text
	_update_preview()

# Remplace la miniature par une instance du niveau, zoomée sur la zone qui peut contenir des briques.
func _update_preview() -> void:
	for child in _viewport.get_children():
		child.queue_free()
	if level == null:
		return

	var preview := level.instantiate()
	preview.process_mode = Node.PROCESS_MODE_DISABLED

	# La deadzone ne contient jamais de briques : seule la zone au-dessus est affichée
	var area  := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), Level.DEAD_ZONE_TOP)
	var ratio := minf(_viewport.size.x / area.x, _viewport.size.y / area.y)
	preview.scale    = Vector2(ratio, ratio)
	preview.position = (Vector2(_viewport.size) - area * ratio) / 2

	_viewport.add_child(preview)
#endregion


#region Réaction aux signaux
func _on_select_button_pressed() -> void:
	PlayerState.reset()
	SceneManager.goto("game", { "level": level })
#endregion
