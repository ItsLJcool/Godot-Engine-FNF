@tool
class_name Character extends SparrowAtlasSprite2D

@export_tool_button("Reload Sprite") var reload_tex = (func():
	sparrow_atlas = load("res://assets/game/characters/Sonic.res")
)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
