extends Node


@onready var label: Label = %Label



var point = 0
func add_point():
	point += 1
	print(point)
	label.text = "Points :" + str(point)
