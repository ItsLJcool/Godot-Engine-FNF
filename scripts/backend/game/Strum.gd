class_name Strum extends SparrowAtlasSprite2D

var type:StringName = &"default"

var early_press_window:float = 0.5 ## I still don't know what these calculate 😭
var late_press_window:float = 1 ## I still don't know what these calculate 😭
var hit_window:float = 160 ## I still don't know what these calculate 😭

var render_limit:float = 1500 ## Limit's the Note's rendering on screen

## Instead of having an array for all the current notes, we can just check the children of the group!
var notes_group:Node2D = Node2D.new()

var cpu:bool = true

var scroll_speed:float = 1.5:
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

var direction:Direction = Direction.LEFT:
	set(v):
		direction = v
		reload_strum_anims()
var dir_name:StringName:
	get: return Strum.direction_to_string(direction)

const _INPUT_NAME:StringName = &"NOTE_%s"## Internal name for the Input for the strum being pressed
var _cur_action:StringName:
	get: return _INPUT_NAME % dir_name.to_upper()

func reload_strum_anims() -> void: ## Reloads the strum's textures
	sparrow_atlas = load("res://assets/game/notes/%s.res" % type)
	play("arrow-%s" % dir_name)

func _init() -> void:
	add_child(notes_group)
	reload_strum_anims()

func _ready() -> void:
	if (!Engine.is_editor_hint()):
		pass

func _process(_delta: float) -> void:
	
	
	if _first_note and (_first_note.time - Conductor.song_position) <= render_limit:
		spawn_note(notes_to_spawn.pop_front())
	
	
	pass

var notes_to_spawn:Array[ChartNote] = []
var _first_note:ChartNote:
	get: return notes_to_spawn[0] if !notes_to_spawn.is_empty() else null
var filter_invalid_types:bool = true
func preload_notes(notes:Array[ChartNote]) -> void:
	notes_to_spawn.append_array(notes)
	notes_to_spawn.sort_custom((func(a:ChartNote, b:ChartNote): return a.time < b.time))

func spawn_note(data:ChartNote):
	var note:Note = Note.new(self)
	note.time = data.time
	note.sus_length = data.sus_length
	note.type = data.type
	notes_group.add_child(note)

# TODO: have input for StrumLine and not each Strum :)
func _input(event:InputEvent):
	if (cpu or event is not InputEventKey or Engine.is_editor_hint()): return
	
	var did_press:bool = false
	if Input.is_action_just_pressed(_cur_action):
		did_press = check_note_press()
	
	if event.is_action_pressed(_cur_action):
		var anim:String = "%s %s" % [dir_name, "confirm" if did_press else "press"]
		if animation != anim: play(anim)
	
	if event.is_action_released(_cur_action):
		play("arrow-%s" % dir_name)
		notes_group.get_children().filter(func(note:Note):
			if (note is Note) and (note.can_be_hit and note.was_good_hit):
				note.failed_hit = true
				return true
			return false
		)

func check_note_press()->bool:
	var sorted_notes:Array[Node] = notes_group.get_children().filter(func(note:Note):
		return (note is Note) and (note.can_be_hit and !note.was_good_hit and !note.failed_hit)
	)
	if sorted_notes.is_empty(): return false
	(sorted_notes[0] as Note).on_hit()
	return true
