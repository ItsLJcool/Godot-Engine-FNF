# TEMPORARY SCRIPT
extends Node2D


var cpu:StrumLine;
var player:StrumLine
func _ready() -> void:
	#Conductor.on_beat_hit.connect(beat_hit)
	var chart_test:Chart = Chart.from_cne_chart("vindication", "hard")
	
	cpu = StrumLine.new(chart_test.strumlines[0])
	cpu.hud_pos = 0.25
	cpu.position.y = 150
	(cpu.strums_group.get_children()[1] as Strum).notes_group.rotation_degrees = -90
	#cpu.cpu = false
	
	var strum:Strum = cpu.strums_group.get_children()[0]
	strum.position.y += 250
	
	player = StrumLine.new(chart_test.strumlines[1])
	player.hud_pos = 0.75
	player.position.y = 150
	
	add_child(cpu)
	#add_child(player)
	
	#peak_incoming(cpu)
	#peak_incoming(player)

func _process(_delta: float) -> void:
	for strumline:StrumLine in [cpu, player]:
		var idx:int = 1
		for strum:Strum in strumline.strums_group.get_children():
			strum.position.y = 25 * sin((Conductor.song_position*0.001)*3 + (Conductor.step_crotchet * 0.001) * (idx*2) * 4)
			idx += 1

func peak_incoming(strumline:StrumLine):
	var is_negative:bool = (strumline.scroll_speed < 0.0)
	var tween:Tween = create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(strumline, "scroll_speed", -strumline.scroll_speed, (Conductor.crotchet*0.001) * 8)
	tween.parallel().tween_property(strumline, "position:y", 150 if is_negative else 1080-150, (Conductor.crotchet*0.001) * 8)
	await tween.finished
	peak_incoming(strumline)

func beat_hit(cur_beat:int):
	print("current beat: ", cur_beat)
	match cur_beat:
		7:
			var tween:Tween = create_tween()
			tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(cpu, "rotation_degrees", -90, 1.2)
			tween.parallel().tween_property(cpu, "position", Vector2(150, 1080*0.5), 1)
			pass
