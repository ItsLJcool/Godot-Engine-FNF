@tool
class_name Note extends SparrowAtlasSprite2D

var clip_rect:Control = Control.new()
var sustain:TextureRect = TextureRect.new()
var end:Sprite2D = Sprite2D.new()

var strum_time:float = 1500: ## The time in milliseconds when the note should be hit
	set(v): strum_time = abs(v)
var is_sustain_note:bool = false: ## If the note should have a sustain and end tail.
	set(v):
		is_sustain_note = v
		if !sustain or !end: return
		sustain.visible = v
		end.visible = v
var sus_length:float = 0:
	set(v):
		sus_length = abs(v)
		is_sustain_note = (v > 0.0)
		if !sustain or !end: return
		_set_sus_displacement(v)

func _set_sus_displacement(v:float) -> void:
	var end_size:Vector2 = end.texture.get_size()
	end.position.y = v - end_size.y
	end.offset.y = -1 # for any floating point rounding errors :)
	
	sustain.size = Vector2(end_size.x, end.position.y)
	sustain.position = Vector2.ZERO
	
	clip_rect.size = sustain.size; clip_rect.size.y += end_size.y
	clip_rect.position.x = -clip_rect.size.x * 0.5

## Internal variable for telling the note if it should render, and do calculations
var _render:bool = true

var can_be_hit:bool = false ## If the note can be hit when in range of the Static Strum
var too_late:bool = false ## If the note was too late to be hit
var was_good_hit:bool = false ## If the note was hit

var avoid:bool = false ## If you should avoid hitting this note

# Since every note will be a parent of `strum` anyways, this is fine.
# For Editor Hint, it returns null so handle it accordingly
var strum:Strum = null
var direction:Strum.Direction = Strum.Direction.LEFT:
	get: return strum.direction if (strum) else direction
	set(v):
		if (strum): strum.direction = v
		else: direction = v
		reload_note_anims()

var dir_name:String:
	get: return Strum.direction_to_string(direction)

func on_hit() -> void:
	was_good_hit = true
	
	if is_sustain_note: self_modulate.a = 0
	else: delete()

func delete() -> void:
	self.queue_free()

var _scroll_length:float:
	get: return (0.6 * ((strum.scroll_speed) * 100) / 100)


func _update_note() -> void:
	self.position.y = (strum_time - Conductor.song_position) * _scroll_length
	
	if (!strum): return
	global_position.x = strum.global_position.x
	
	can_be_hit = (
		(strum_time + sus_length) > Conductor.song_position - (strum.hit_window * strum.late_press_window)
		and strum_time < Conductor.song_position + (strum.hit_window * strum.early_press_window)
	)
	
	if ((strum_time + sus_length) < (Conductor.song_position - strum.hit_window) and !was_good_hit):
		too_late = true
		delete()
	
	if (was_good_hit and (strum_time + sus_length) < Conductor.song_position):
		delete()
		return
	
	if is_sustain_note: _update_sustain()

func _update_sustain() -> void:
	if was_good_hit:
		_set_sus_displacement(((sus_length + strum_time) - Conductor.song_position) * _scroll_length)
		clip_rect.global_position.y = strum.global_position.y
	else:
		_set_sus_displacement(sus_length * _scroll_length)
		clip_rect.global_position.y = global_position.y

# Initalize shit here

func reload_note_anims() -> void: ## Reloads the note's textures
	sparrow_atlas = load("res://assets/game/notes/%s/default.res" % strum.type)
	play(dir_name)
	
	var tex := AtlasTexture.new();
	tex.filter_clip = true
	tex.atlas = load("res://assets/game/notes/%s/%s-end.png" % [strum.type, dir_name])
	tex.region.size.y = 1
	sustain.texture = tex
	
	var end_tex := AtlasTexture.new()
	end_tex.filter_clip = true
	end_tex.atlas = tex.atlas
	end.texture = end_tex
	_set_sus_displacement(sus_length)
	
func _init(_strum:Strum):
	strum = _strum
	self.z_index = 1
	clip_rect.z_index = -1
	add_child(clip_rect)
	clip_rect.add_child(sustain)
	clip_rect.add_child(end)
	
	clip_rect.clip_contents = true
	sustain.clip_contents = true
	end.centered = false
	reload_note_anims()

func _process(_delta: float) -> void:
	if !_render or Engine.is_editor_hint(): return
	
	_update_note()
