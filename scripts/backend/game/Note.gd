@tool
class_name Note extends SparrowAtlasSprite2D
# TODO (later): Make the Note not bound by the [Strum] class, so we can spawn it outside of PlayState :)

var type:StringName = &"default"

var clip_rect:Control = Control.new()
var sustain:TextureRect = TextureRect.new()
var end:Sprite2D = Sprite2D.new()

var time:float = 1500: ## The time in milliseconds when the note should be hit
	set(v): time = abs(v)
var is_sustain_note:bool = false: ## If the note should have a sustain and end tail.
	set(v):
		is_sustain_note = v
		if !sustain or !end: return
		sustain.visible = v
		end.visible = v
@export var sus_length:float = 0:
	set(v):
		sus_length = abs(v)
		is_sustain_note = (sus_length > 0.0)
		if !sustain or !end: return
		_set_sus_displacement(v)

func _set_sus_displacement(v:float) -> void:
	var end_size:Vector2 = end.texture.get_size()
	var is_flipped:bool = (v < 0.0)
	end.position.y = abs(v) - end_size.y
	end.offset.y = -1 # for any floating point rounding errors :)
	
	sustain.size = Vector2(end_size.x, end.position.y)
	sustain.position = Vector2.ZERO
	
	clip_rect.rotation_degrees = 0 if !is_flipped else 180
	clip_rect.size = sustain.size; clip_rect.size.y += end_size.y
	clip_rect.position.x = -clip_rect.size.x * 0.5 if !is_flipped else clip_rect.size.x * 0.5

var can_be_hit:bool = false ## If the note can be hit when in range of the Static Strum
var too_late:bool = false ## If the note was too late to be hit
var was_good_hit:bool = false ## If the note was hit

var avoid:bool = false ## If you should avoid hitting this note

# Since every note will be a parent of `strum` anyways, this is fine.
# For Editor Hint, it returns null so handle it accordingly
var strum:Strum = null
@export var direction:Strum.Direction = Strum.Direction.LEFT:
	get: return strum.direction if (strum) else direction
	set(v):
		if (strum): strum.direction = v
		else: direction = v
		reload_note_anims()

var dir_name:String:
	get: return Strum.direction_to_string(direction)

var failed_hit:bool = false:
	set(v):
		failed_hit = v
		if v: was_good_hit = false
		if !is_sustain_note: return
		self_modulate.a = 1
		modulate.a = 0.5
		z_index = -2

func on_hit() -> void:
	if failed_hit: return
	was_good_hit = true
	
	if is_sustain_note: self_modulate.a = 0
	else: delete()

func delete() -> void:
	self.queue_free()

var _scroll_length:float:
	get: return (0.6 * ((strum.scroll_speed) * 100) / 100)

func _update_note() -> void:
	self.position.y = (time - Conductor.song_position) * _scroll_length
	
	if (!strum): return
	#global_position.x = strum.global_position.x
	
	can_be_hit = (
		(time + sus_length) > Conductor.song_position - (strum.hit_window * strum.late_press_window)
		and time < Conductor.song_position + (strum.hit_window * strum.early_press_window)
	)
	
	if (strum.cpu and !avoid and !was_good_hit && time < Conductor.song_position):
		on_hit()
	
	if ((time + sus_length) < (Conductor.song_position - strum.hit_window) and !was_good_hit):
		too_late = true
		delete()
	
	if (was_good_hit and (time + sus_length) < Conductor.song_position):
		delete()
		return
	
	if is_sustain_note: _update_sustain()

func _update_sustain() -> void:
	if was_good_hit:
		_set_sus_displacement(((sus_length + time) - Conductor.song_position) * _scroll_length)
		global_position = strum.global_position
		clip_rect.global_position.y = strum.global_position.y
	else:
		_set_sus_displacement(sus_length * _scroll_length)
		clip_rect.global_position.y = global_position.y

# Initalize shit here

@export var use_sustain_texture:bool = true

var _texture_path:String:
	get: return ("res://assets/game/notes/%s.res" % type)
func reload_note_anims() -> void: ## Reloads the note's textures
	if (!FileAccess.file_exists(_texture_path)):
		if strum and strum.filter_invalid_types:
			queue_free()
			return
		type = &"default"
	sparrow_atlas = load(_texture_path)
	play(dir_name)
	
	if !use_sustain_texture:
		var tex := AtlasTexture.new();
		tex.filter_clip = true
		tex.atlas = sprite_frames.get_frame_texture("%s hold end" % dir_name, 0)
		tex.region.size.y = 1
		sustain.texture = tex
		sustain.stretch_mode = TextureRect.STRETCH_SCALE
	else:
		sustain.texture = sprite_frames.get_frame_texture("%s hold piece" % dir_name, 0)
		sustain.stretch_mode = TextureRect.STRETCH_TILE
	
	sustain.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	
	var end_tex := AtlasTexture.new()
	end_tex.filter_clip = true
	end_tex.atlas = sprite_frames.get_frame_texture("%s hold end" % dir_name, 0)
	end.texture = end_tex
	
	_set_sus_displacement(sus_length)

func _init(_strum:Strum = null):
	if _strum: strum = _strum
	self.z_index = 1
	clip_rect.z_index = -1
	
	clip_rect.clip_contents = true
	sustain.clip_contents = true
	end.centered = false
	
	add_child(clip_rect)
	clip_rect.add_child(sustain)
	clip_rect.add_child(end)
	
	reload_note_anims()
	
	if !Engine.is_editor_hint(): position.y -= 9999



func _process(_delta: float) -> void:
	if Engine.is_editor_hint(): return
	
	_update_note()
