extends Node

@onready var collectables_container = get_node_or_null("../colletabels") if get_node_or_null("../colletabels") else get_node_or_null("../Cherries")
@onready var label: Label = %Label if has_node("%Label") else get_node_or_null("../Points/Label")
@onready var level_cleared_label: Label = get_node_or_null("../Points/LevelClearedLabel")

var total_collection = 0
var points = 0

func _ready() -> void:
	if collectables_container:
		total_collection = collectables_container.get_child_count()
	if level_cleared_label:
		level_cleared_label.visible = false
		
func add_point():
	points += 1
	print(points)
	if label:
		label.text = "Points :" + str(points)
	if collectables_container:
		total_collection = collectables_container.get_child_count()
	if points >= total_collection:
		trigger_level_clear()
	
func trigger_level_clear()-> void:
	print("Level Cleared!")
	if level_cleared_label:
		level_cleared_label.text = "Level Cleared!"
		level_cleared_label.visible = true
		
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file("res://level2.tscn")

	
	
		
