extends Node

static var instance:FunkinGame

static var RENDER_COLOR:Color = ProjectSettings.get_setting("engine/default_bg_color", Color.BLACK):
	set(value):
		RENDER_COLOR = value
		RenderingServer.set_default_clear_color(value)

var ui_layer:CanvasLayer = CanvasLayer.new()
static var UI_LAYER:CanvasLayer:
	get: return instance.ui_layer

var fps_counter:FPS = FPS.new()
static var FPS_COUNTER:FPS:
	get: return instance.fps_counter

func _init() -> void:
	if instance != null:
		queue_free()
		return
	instance = self
	RENDER_COLOR = RENDER_COLOR
	
	add_child(ui_layer); ui_layer.name = "UILayer"
	ui_layer.add_child(fps_counter)

func _ready() -> void:
	disable_all_physics()

func _process(_delta: float) -> void:
	pass

# Internal functions ig??

func disable_all_physics() -> void:
	var disable_physics = (func(node:Node): node.set_physics_process(false) )
	disable_physics.call(self)
	call_all_function(self, disable_physics)
	get_tree().node_added.connect(disable_physics)

# Utility Here ig??

## Internal Utility to quickly call every node with a function if it exists
func call_all_method(node:Node, method_name:String):
	for child in node.get_children():
		if child.has_method(method_name): child.call(method_name)
		call_all_method(child, method_name)

## Internal Utility to get all nodes and run a function on them
func call_all_function(node:Node, fiction:Callable):
	for child:Node in node.get_children():
		fiction.call(child)
		call_all_function(child, fiction)
