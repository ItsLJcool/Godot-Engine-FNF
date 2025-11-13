@tool
extends FileDialog

func _init():
	file_mode = FileDialog.FILE_MODE_OPEN_FILE
	add_filter("*.xml")
	file_selected.connect((func(xml_path):
		ResourceSaver.save(SparrowAtlas.load_from_xml(xml_path),
			&'%s.res' % [xml_path.get_basename()],
			ResourceSaver.FLAG_COMPRESS
		)
	))
