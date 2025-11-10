@tool
class_name SparrowAtlasSprite2D extends AnimatedSprite2D

@export var sparrow_atlas:SparrowAtlas = SparrowAtlas.new():
	set(v):
		sparrow_atlas = v
		sprite_frames = v.sprite_frames

func _init() -> void:
	sparrow_atlas = sparrow_atlas


@export var _xml_path:String = ""

func _debug_load_xml() -> void:
	var path:StringName = &'%s.res' % [_xml_path.get_basename()]
	if (_xml_path.length() <= 0): return
	ResourceSaver.save(SparrowAtlas.load_from_xml(_xml_path), path, ResourceSaver.FLAG_COMPRESS)
	sparrow_atlas = load(path)
@warning_ignore("unused_private_class_variable") @export_tool_button("Reload Current XML", "Clear") var _debug_reload = _debug_load_xml
