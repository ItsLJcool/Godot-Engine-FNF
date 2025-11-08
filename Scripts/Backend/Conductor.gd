extends Node
## Basic Rythmn Game Conductor that is as optimised as can be in GDScript.[br]
## Calculating the Steps, Beats, and Measures only uses 7 real variables!!
##
## TODO: Make BPM Changes & Linear BPM Changes 🙏
# Hi, LJ here. Im basing the backbone of this conductor on CodenameEngine's implementation of it.
# I'm calling it the "Magic Time Signature Forumla", but there is no real official name for this formula. It's weird.
# It's widely known as the "Quarter note duration in milliseconds" which is exactly what the formula calculates.
# You take your BPM, and divide it by 60,000. Which in this case is 60 milliseconds.
# The result is the time in milliseconds it takes for a step to hit. (1 Quarter Note)

# "Why don't we just do 60/bpm"?
# because that's in seconds, we want milliseconds for only 1 reason. Precision, and also proper Time Signature Changes.
# usually when doing 60/bpm we would still need to convert it into milliseconds anyways, so we multiply by 1,000 to convert seconds to milliseconds.
# If we want to have Time Signature Changes, we would then need to divide crotchet by our Steps Per Beat,
# which then gives us the final result.
# Where as the "Magic Time Signature Formula" lets skips a whopping 1 extra calculation, which doesn't seem like too much
# but it's actually really good, because now `crotchet` and `step_crotchet` are no longer bound by eachother,
# as they are bound specifically to the current Time Signature!
# You can still somewhat have Time Signature Changes with the go-to "60/bpm" but you are just doing more calculations per frame
# then you really should be doing.
# It's better this way honestly, as your doing all the calcuations on run-time so the only things you need to keep
# track of is BPM, Time Signature (4/4), Current Step, Current Beat, and Current Measure (if you want to). 
# Everything else is calculated based on the current Time Signature, and Song's Position.

# Also this entire code only relies on 3 division calculations, and 3 calls of `floor` every frame.
# Though, it has `cur_step_float` and `cur_step`!! It's as efficient as possible with 

signal on_step_hit(step:int)## Emitted when the [member cur_step] changes
signal on_beat_hit(beat:int)## Emitted when the [member cur_beat] changes
signal on_measure_hit(measure:int)## Emitted when the [member cur_measure] changes

signal on_bpm_change(new_bpm:float)## Emitted when the [member bpm] changes
signal on_time_signature_change(beats_measure:int, steps_measure:int)## Emitted when we have changed Time Signatures

signal on_start()## Emitted when we start the audio for the [Conductor]
signal on_pause()## Emitted when we pause the audio for the [Conductor]
signal on_resume()## Emitted when we resume the audio for the [Conductor]
signal on_conductor_finished()## Emitted when the audio finishes for the [Conductor]

var beats_per_measure:int = 4:## Number of beats per measure[br](value/4 in Time Signature)
	set(v):
		on_time_signature_change.emit(v)
		beats_per_measure = v
var steps_per_beat:int = 4:## Number of step per beat[br](4/value in Time Signature)
	set(v):
		on_time_signature_change.emit(v)
		steps_per_beat = v

var bpm:float = 100:## Beats Per Minute.
	set(v):
		if (v <= 0): return # If we attempt to set it lower or to 0, we just ignore it.
		bpm = v
		on_bpm_change.emit(v)

var cur_step_float:float = 0:## Current Step as a [float]. See [member cur_step] for the [int] value
	set(v):
		if (v >= cur_step+1): on_step_hit.emit(cur_step)
		cur_step_float = v
var cur_step:int:## Current Step as a [int]. See [member cur_step_float] for the [float] value
	get: return floor(cur_step_float)

var cur_beat_float:float = 0:## Current Beat as a [float]. See [member cur_beat] for the [int] value
	set(v):
		if (v >= cur_beat+1): on_beat_hit.emit(cur_beat)
		cur_beat_float = v
var cur_beat:int:## Current Beat as a [int]. See [member cur_beat_float] for the [float] value
	get: return floor(cur_beat_float)

var cur_measure_float:float = 0:## Current Measure as a [float]. See [member cur_measure] for the [int] value
	set(v):
		if (v >= cur_measure+1): on_measure_hit.emit(cur_measure)
		cur_measure_float = v
var cur_measure:int:## Current Measure as a [int]. See [member cur_measure_float] for the [float] value
	get: return floor(cur_measure_float)


var step_crotchet:float:## Time per step, in milliseconds
	get: return 15000 / bpm

var crotchet:float:## Time per beat, in milliseconds
	get: return (15000 * steps_per_beat) / bpm

var offset:float = 0## Offset in milliseconds

var song_position:float:## Current position in milliseconds.
	get: return ((playback_position + AudioServer.get_time_since_last_mix())*1000) - offset

## Used for checking actual position, [member song_position] is used for exact current time.
var playback_position:float:
	get: return _audio_player.get_playback_position()
	set(v): _audio_player.seek(v) # Really you shouldn't be able to set it, but what the heck lol

## [AudioStream] that will be played by [member _audio_player][br]
## If Audio has a BPM attached to it, it will update [member bpm] automatically
var audio_stream:AudioStream:
	get: return _audio_player.stream
	set(v):
		_audio_player.stream = v
		bpm = _audio_player.stream.bpm

var audio_bus:StringName:
	get: return _audio_player.bus
	set(v): _audio_player.bus = v

var _audio_player:AudioStreamPlayer = AudioStreamPlayer.new()
func _init() -> void:
	audio_bus = &"Music"
	_audio_player.finished.connect(finished)
	add_child(_audio_player)

func _ready() -> void:
	# This is for debugging, in real case you set `_audio_player` directly.
	audio_stream = (load("res://Assets/trinity-inst.ogg") as AudioStreamOggVorbis)
	play()

func _process(_delta: float) -> void:
	if paused or !has_started: return # No need to calculate if we aren't progressing lol
	cur_step_float = song_position / step_crotchet
	cur_beat_float = cur_step_float / steps_per_beat;
	cur_measure_float = cur_beat_float / beats_per_measure

var paused:bool:##Setting this directly will pause or resume the audio. You can also call [member pause()] / [member resume()] if you really want to.
	get: return _audio_player.stream_paused
	set(v):
		if (v): on_pause.emit()
		else: on_resume.emit()
		_audio_player.stream_paused = v

var has_started:bool:## Just returns a [bool] if our position is above 0
	get: return playback_position > 0

func play() -> void:## Starts playing the audio for the conductor
	_audio_player.play()
	on_start.emit()

func pause() -> void: paused = true ## Really you shouldn't call this, see [member paused] for just setting it directly
func resume() -> void: paused = false ## Really you shouldn't call this, see [member paused] for just setting it directly
func stop() -> void: _audio_player.stop()## Stops the audio from playing.

func finished() -> void: on_conductor_finished.emit()## When the audio is [finished] playeing
