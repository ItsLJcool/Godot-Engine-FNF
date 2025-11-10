@tool
class_name FunkinCamera2D extends Camera2D
## Follows A [Marker2D], supports lerping the Zoom, automatically bump the zoom on intervals, etc.
##
## Lerps it's current global_position to the [Marker2D] global_position[br]
## Note: The [Marker2D] must NOT be a child node of [FunkinCamera2D]

@export var focus_marker:Marker2D = null
func follow(marker:Marker2D): focus_marker = marker ## Quick setter to the focus_marker variable because yes
func snap_to_focus():
	if (!focus_marker): return
	global_position = focus_marker.global_position ## Instantly set's the camera focus to where it's supposed to be.

@export var follow_lerp:float = 0.04:
	set(value): follow_lerp = clamp(value, 0, 1)

@export var zoom_lerp:float = 0.05:
	set(value): zoom_lerp = clamp(value, 0, 1)

@export var zoom_val:float = 1
func snap_zoom(): zoom = Vector2(zoom_val, zoom_val)

func _ready() -> void:
	zoom_val = zoom.x
	if (!Engine.is_editor_hint()): Conductor.on_beat_hit.connect(beat_hit)
	snap_to_focus()

func _process(delta: float) -> void:
	if (focus_marker && (focus_marker.get_parent() != self)):
		global_position = global_position.lerp(
			focus_marker.global_position, (1.0 - pow(1.0 - follow_lerp, delta * 60))
		)
	zoom = zoom.lerp(Vector2(zoom_val, zoom_val), (1.0 - pow(1.0 - zoom_lerp, delta * 60)))

@export var do_bumping:bool = true
var bump_strength:float = 1
var bump_intensity:float = 0.05

var bump_interval:int = 4

func beat_hit(cur_beat:int):
	if cur_beat == 0 or !do_bumping or (cur_beat % bump_interval != 0): return
	zoom += Vector2(bump_intensity * bump_strength, bump_intensity * bump_strength)
