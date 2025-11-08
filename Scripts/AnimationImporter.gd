## SCRIPT BY NEBULA ZORUA ##
# Grabs the SpriteFrames of the parent AnimatedSprite and adds them to the AnimationPlayer automatically

# WARNING! DOES NOT WORK FOR SOME REASON!!! 😭😭

@tool

extends AnimationPlayer

@export var sprite:AnimatedSprite2D = null

@export_tool_button("Export", "Reload") var expo = import_shitters

func import_shitters() -> void:
	if(has_animation_library("")):
		remove_animation_library("")
	add_animation_library("", AnimationLibrary.new());

	var lib:AnimationLibrary = get_animation_library("")
	for shit in sprite.sprite_frames.animations:
		var anim_name: String = shit.name;
		var step = shit.speed
		for dir: String in ["left", "down", "up", "right"]:
			if anim_name.substr(0, dir.length()) == dir:
				anim_name = 'sing_%s' % [anim_name]
			elif anim_name.substr(0, dir.length() + 5) == 'miss ' + dir:
				anim_name = 'sing_%s_miss' % [anim_name.substr(5)]

		var anim = Animation.new();
		anim.length = 0;

		if lib.has_animation(anim_name):
			anim = lib.get_animation(anim_name);

		var frameCount = shit.frames.size();
		var length = frameCount * (1 / shit.speed);
		anim.step = 1.0/step

		if anim.length < length:
			anim.length = length;

		var anim_track_idx = anim.add_track(Animation.TYPE_VALUE)
		var frame_track_idx = anim.add_track(Animation.TYPE_VALUE)
		var offset_track_idx = anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(anim_track_idx, sprite.name + ":animation")
		anim.track_insert_key(anim_track_idx, 0.0, shit.name)

		anim.track_set_path(frame_track_idx, sprite.name + ":frame")
		anim.track_insert_key(frame_track_idx, 0.0, 0)
		anim.track_insert_key(frame_track_idx, length, frameCount - 1)

		anim.track_set_path(anim_track_idx, sprite.name + ":animation")
		anim.track_insert_key(anim_track_idx, 0.0, shit.name)

		anim.track_set_path(offset_track_idx, sprite.name + ":offset")
		anim.track_insert_key(offset_track_idx, 0.0, Vector2.ZERO)

		lib.add_animation(anim_name, anim)
