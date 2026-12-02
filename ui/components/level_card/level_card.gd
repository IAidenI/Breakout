@tool
class_name LevelCard
extends PanelContainer
## Carte de la sélection de niveaux : titre, aperçu du niveau, statistiques et bouton pour le lancer.
##
## L'aperçu est mis à jour dès qu'un paramètre change, y compris dans l'éditeur grâce à [code]@tool[/code].


#region Paramètres
## Le titre de la carte, correspondant au nom du niveau.
@export var level_name: String = "Title":
	set(value):
		level_name = value
		if is_node_ready():
			_refresh_level_name()

## Niveau affiché dans l'aperçu et lancé au clic sur le bouton.
@export var level :PackedScene:
	set(value):
		level = value
		if is_node_ready():
			_refresh()
#endregion


#region Références aux nœuds
@onready var _title             := $Layout/Content/DetailsList/LevelName
@onready var _viewport          := $Layout/PreviewFrame/PreviewFrame/PreviewContainer/Preview
@onready var _bricks_value      := $Layout/Content/DetailsList/Stats/BrickValue
@onready var _unbreakable_value := $Layout/Content/DetailsList/Stats/UnbrakableValue
@onready var _max_score_value   := $Layout/Content/DetailsList/Stats/MaxScoreValue
@onready var _best_value        := $Layout/Content/DetailsList/Stats/BestValue
#endregion


#region Cycle de vie
func _ready() -> void:
	_refresh()
#endregion


#region Logique interne
func _refresh() -> void:
	_refresh_level_name()
	_refresh_preview()

func _refresh_level_name() -> void:
	_title.text = level_name

# Remplace la miniature par une instance du niveau, zoomée sur la zone qui peut contenir des briques.
func _refresh_preview() -> void:
	for child in _viewport.get_children():
		child.queue_free()
	if level == null:
		return

	var preview: Level = level.instantiate()
	preview.process_mode = Node.PROCESS_MODE_DISABLED

	# La deadzone ne contient jamais de briques : seule la zone au-dessus est affichée
	var area  := Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), Level.DEAD_ZONE_TOP)
	var ratio := minf(_viewport.size.x / area.x, _viewport.size.y / area.y)
	preview.scale    = Vector2(ratio, ratio)
	preview.position = (Vector2(_viewport.size) - area * ratio) / 2

	_viewport.add_child(preview)
	_refresh_stats(preview)

func _refresh_stats(preview: Level) -> void:
	_title.text             = preview.display_name
	_bricks_value.text      = str(preview.get_bricks_count())
	_unbreakable_value.text = str(preview.get_unbreakable_count())
	_max_score_value.text   = str(preview.get_max_score_count())
	_best_value.text        = str(preview.get_best_count())
#endregion
