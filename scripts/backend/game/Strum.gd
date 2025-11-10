@tool
class_name Strum extends SparrowAtlasSprite2D

var type:StringName = &"default"

var early_press_window:float = 0.5 ## I still don't know what these calculate 😭
var late_press_window:float = 1 ## I still don't know what these calculate 😭
var hit_window:float = 160 ## I still don't know what these calculate 😭

var render_limit:float = 1500 ## Limit's the Note's rendering on screen

## Instead of having an array for all the current notes, we can just check the children of the group!
@onready var notes_group:Node2D = $Notes

@export var scroll_speed:float = 1.5:
	set(v): scroll_speed = abs(v)

enum Direction { ## The direction of the Strum enum
	LEFT = 0,
	DOWN = 1,
	UP = 2,
	RIGHT = 3,
}
static func direction_to_string(dir:Direction) -> StringName:
	match dir:
		Direction.DOWN: return &"down"
		Direction.UP: return &"up"
		Direction.RIGHT: return &"right"
		_: return &"left"

@export var direction:Direction = Direction.LEFT:
	set(v):
		direction = v
		reload_strum_anims()
var dir_name:StringName:
	get: return Strum.direction_to_string(direction)

const _INPUT_NAME:StringName = &"NOTE_%s"## Internal name for the Input for the strum being pressed
var _cur_action:StringName:
	get: return _INPUT_NAME % dir_name.to_upper()

@export_tool_button("Reload Textures") var _reload_tex = reload_strum_anims; @warning_ignore("unused_private_class_variable")
func reload_strum_anims() -> void: ## Reloads the strum's textures
	play("arrow-%s" % dir_name)


func _ready() -> void:
	reload_strum_anims()
	
	if (!Engine.is_editor_hint()):
		var kms:Note = Note.new(self)
		kms.sus_length = 500
		notes_group.add_child(kms)


func _process(_delta: float) -> void:
	pass

# TODO: have input for StrumLine and not each Strum :)
func _input(event:InputEvent):
	if (event is not InputEventKey or Engine.is_editor_hint()): return
	
	if Input.is_action_just_pressed(_cur_action):
		pass
	
	if event.is_action_pressed(_cur_action):
		var anim:String = "%s %s" % [dir_name, "press"]
		if animation != anim: play(anim)
	
		check_note_press()
	
	if event.is_action_released(_cur_action):
		play("arrow-%s" % dir_name)

func check_note_press()->void:
	var sorted_notes:Array[Node] = notes_group.get_children().filter(func(note:Note):
		return (note is Note) and (note.can_be_hit and !note.was_good_hit)
	)
	if sorted_notes.is_empty(): return
	(sorted_notes[0] as Note).on_hit()
