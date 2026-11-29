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
@export var level :LevelData:
	set(value):
		level = value
		if is_node_ready():
			_update()
#endregion


#region Cycle de vie
func _ready() -> void:
	_update()
#endregion


#region Logique interne
func _update() -> void:
	$VBoxContainer/Title.text = title
	$VBoxContainer/SelectButton.text = button_text
	$VBoxContainer/SubViewportContainer/SubViewport/LevelPreview.level = level
#endregion


#region Réaction aux signaux
func _on_select_button_pressed() -> void:
	PlayerState.reset()
	SceneManager.goto("game", { "level": level })
#endregion
