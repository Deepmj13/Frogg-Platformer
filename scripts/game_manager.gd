extends Node

@export var next_level_scene: PackedScene

@onready var collectables_container = get_node_or_null("../colletabels")
@onready var label: Label = %Label if has_node("%Label") else get_node_or_null("../Points/Label")
@onready var level_cleared_label: Label = get_node_or_null("../Points/LevelClearedLabel")
@onready var cheers: AudioStreamPlayer = get_node_or_null("../Cheers")
var total_collection = 0
var points = 0

func _ready() -> void:
	if collectables_container:
		total_collection = collectables_container.get_child_count()
	if level_cleared_label:
		level_cleared_label.visible = false

func add_point():
	points += 1
	if label:
		label.text = "Points :" + str(points)
	if points >= total_collection:
		trigger_level_clear()

func trigger_level_clear() -> void:
	if level_cleared_label:
		level_cleared_label.text = "Level Cleared!"
		level_cleared_label.visible = true
	if cheers:
		cheers.play()

	await get_tree().create_timer(1.5).timeout
	if next_level_scene:
		get_tree().change_scene_to_packed(next_level_scene)
	else:
		get_tree().change_scene_to_file("res://Scenes/win_screen.tscn")
