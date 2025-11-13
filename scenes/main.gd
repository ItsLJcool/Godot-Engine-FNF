# TEMPORARY SCRIPT
extends Node2D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var chart_test:Chart = Chart.from_cne_chart("vindication", "hard")
	
	var cpu:StrumLine = StrumLine.new(chart_test.strumlines[0])
	cpu.position.x = 1920 * 0.25
	cpu.position.y = 150
	cpu.cpu = false
	
	var player:StrumLine = StrumLine.new(chart_test.strumlines[1])
	player.position.x = 1920 * 0.75
	player.position.y = 150
	
	add_child(cpu)
	add_child(player)
