@tool
class_name StrumLine extends Node2D

var strums_group:Node2D = Node2D.new()

var key_count:int = 4
var strum_scale:float = 0.7
var position_offset:Vector2

var hud_pos:float = 0.5:
	set(v):
		hud_pos = v
		position.x = 1920 * v

var cpu:bool:
	set(v):
		cpu = v
		for strum:Strum in strums_group.get_children(): strum.cpu = v

var scroll_speed:float = 1.5:
	set(v):
		scroll_speed = v
		for strum:Strum in strums_group.get_children(): strum.scroll_speed = v

@export_tool_button("Regen StrumLine") var regen = regen_strums
func regen_strums():
	for strum:Node in strums_group.get_children(): strums_group.remove_child(strum)
	
	for idx in range(key_count):
		var strum:Strum = Strum.new()
		strum.scale = Vector2(strum_scale, strum_scale)
		strum.direction = (idx as Strum.Direction)
		strum.position.x = (position_offset.x * idx)
		strum.position.x -= position_offset.x * ((key_count-1)*0.5)
		strums_group.add_child(strum)

func _init(data:ChartStrumLine = ChartStrumLine.new()) -> void:
	key_count = data.key_count
	strum_scale = data.scale
	position_offset = Vector2(160 * strum_scale, 0)
	
	add_child(strums_group)
	regen_strums()
	scroll_speed = data.scroll_speed
	for strum:Strum in strums_group.get_children():
		strum.preload_notes(data.filter_direction(strum.direction))
	
	hud_pos = hud_pos

func _ready() -> void:
	pass
