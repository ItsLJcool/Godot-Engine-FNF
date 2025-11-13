class_name SparrowAtlasSprite2D extends AnimatedSprite2D

var sparrow_atlas:SparrowAtlas = SparrowAtlas.new():
	set(v):
		if !v: return
		sparrow_atlas = v
		sprite_frames = v.sprite_frames

func _init() -> void:
	sparrow_atlas = sparrow_atlas
