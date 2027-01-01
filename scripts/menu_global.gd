@tool
extends Control

var directory_list: VBoxContainer
var file_names: Array
var config = ConfigFile.new()
var pack_name: String
var pack_author: String

func _ready():
	add_to_group("level_exporter_menu")
	config.load("user://level_exporter.cfg")
	%export_dir.text = config.get_value("settings", "export_dir", ProjectSettings.globalize_path("user://custom_levels"))
	%current_map.text = config.get_value("settings", "current_map", "")
	directory_list = %level_picker_window.get_node("%levels_list")
	_check_folder_exists()
	if !DirAccess.dir_exists_absolute("res://stages-unpacked"):
		DirAccess.make_dir_absolute("res://stages-unpacked")

func _on_export_button_pressed() -> void:
	var export_dir = %export_dir.text
	var package_name = %current_map.text.split("/")[-1]
	
	if !_validate_pack(export_dir, package_name): return

	var zip_writer = ZIPPacker.new()
	
	zip_writer.open(export_dir.path_join(package_name + ".zip"))
	zip_writer.add_directory("stages-unpacked".path_join(package_name))
	var packed_files_temp = []
	var full_file_paths = _pack_files_in_dir("res://stages-unpacked".path_join(package_name), zip_writer, package_name, packed_files_temp)
	_pack_godot_files(full_file_paths, zip_writer, package_name)
	zip_writer.close()
	if OS.has_feature("macos"):
		export_dir = "file://" + export_dir
	file_names = []
	OS.shell_open(export_dir)
		
func _validate_pack(export_dir, package_name) -> bool:
		var oneTscn: bool = false
		var mapFile: String
		
		for file in DirAccess.get_files_at(%current_map.text):
			if oneTscn and file.get_extension() == "tscn":
				OS.alert("Only one .tscn file allowed in project root.\nMove your other .tscn files into a subfolder and leave the main stage file at the map root.", "Error")
				return false
			if file.get_extension() == "tscn":
				oneTscn = true
				mapFile = file
		
		if package_name.is_empty():
			OS.alert("No map selected.")
			return false
		
		if mapFile.get_basename().contains(" "):
			OS.alert("Map name cannot contain spaces. Ususaly you should replace them with underscores ( _ )", "Error")
			return false
		
		if !DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(%current_map.text)):
			OS.alert("Selected map doesn't exist. Please select a map before exporting.", "Error")
			return false
			
		if !DirAccess.dir_exists_absolute(export_dir):
			OS.alert("Export directory doesn't exist. Update it to an existing folder.", "Error")
			return false
	
		if oneTscn == false:
			OS.alert("Missing main stage file. Move or create your main stage file at the project root.\n\nTip: The map creator does this for you.", "Error")
			return false

		if mapFile.get_basename() != %current_map.text.split("/")[-1]:
			var format_string = "Map name doesn't match folder name. Make sure your main .tscn file has the same name as your map file.\n\nIf unsure: rename %s to %s"
			var error_string = format_string % [mapFile, %current_map.text.split("/")[-1] + ".tscn"]
			OS.alert(error_string, "Error")
			return false

		return true

func _pack_godot_files(files, zip_writer, package_name):
	zip_writer.add_directory(".godot/imported/")
	var files_to_pack: Array[String]
	
	for _file: String in files:
		if _file.get_extension() == "import": continue
		var import_file = "res://stages-unpacked".path_join(package_name).path_join(_file) + ".import"
		var config = ConfigFile.new()
		if !FileAccess.file_exists(ProjectSettings.globalize_path(import_file)): continue
		
		if config.load(import_file) == OK and config.has_section("remap"):
			for key in config.get_section_keys("remap"):
				if key.begins_with("path."):
					var path = config.get_value("remap", key, "")
					if !path.is_empty():
						files_to_pack.append(path)
	
	for _file in files_to_pack:
		zip_writer.start_file(_file.replace("res://", ""))
		var file_bytes = FileAccess.get_file_as_bytes(_file)
		zip_writer.write_file(file_bytes)
		zip_writer.close_file()

func _pack_files_in_dir(dir, zip_writer, package_name, packed_files):
	var files = DirAccess.get_files_at(dir)
	var dirs_current = DirAccess.get_directories_at(dir)
	var dirs_with_slash: Array
	for _dir in dirs_current:
		dirs_with_slash.append(_dir + "/")
	files.append_array(dirs_with_slash)
	for _file in files:
		if _file.ends_with("/"):
			# Actions if a dir
			zip_writer.add_directory(dir.path_join(_file).replace("res://", ""))
			_pack_files_in_dir(dir.path_join(_file), zip_writer, package_name, packed_files)
		else:
			# Actions if a file 
			zip_writer.start_file(dir.path_join(_file).replace("res://", ""))
			var file_bytes = FileAccess.get_file_as_bytes(dir.path_join(_file))
			zip_writer.write_file(file_bytes)
			packed_files.append(dir.path_join(_file).replace("res://stages-unpacked".path_join(package_name), ""))
			zip_writer.close_file()
			file_names.append(_file)
	
	return packed_files

func generate_dir_buttons() -> void:
	var levels = ResourceLoader.list_directory("res://stages-unpacked")
	for level in levels:
		level = level.replace("/", "")
		var button = Button.new()
		button.text = level
		button.set_anchors_preset(Control.PRESET_FULL_RECT)
		button.pressed.connect(func ():
			%current_map.text = "res://stages-unpacked".path_join(button.text)
			config.set_value("settings", "current_map", "res://stages-unpacked".path_join(button.text))
			config.save("user://level_exporter.cfg")
			
			%level_picker_window.hide()
			clear_directory_list() 
		)
		directory_list.add_child(button)

func clear_directory_list() -> void:
	for child in directory_list.get_children():
		directory_list.remove_child(child)
		child.queue_free()

func _on_level_picker_window_close_requested() -> void:
	clear_directory_list()
	%level_picker_window.hide()

func _on_pick_map_button_pressed() -> void:
	generate_dir_buttons()
	%level_picker_window.popup_centered()

func _on_file_dialog_dir_selected(dir: String) -> void:
	%export_dir.text = dir
	%export_dir.emit_signal("text_changed", dir)

func _on_path_picker_button_pressed() -> void:
	%file_dialog.popup_file_dialog()

func _on_export_dir_text_changed(new_text) -> void:
	config.set_value("settings", "export_dir", new_text)
	config.save("user://level_exporter.cfg")

func _on_pack_name_text_changed(new_text: String) -> void:
	pack_name = new_text
	_check_folder_exists()

func _on_pack_author_changed(new_author: String) -> void:
	pack_author = new_author

func _on_create_template_button_pressed() -> void:
	if pack_name.is_empty():
			OS.alert("Map name cannot be empty.", "Error")
			return
	
	if pack_name.contains(" "):
		OS.alert("Map name cannot contain spaces. Ususaly you should replace them with underscores ( _ )", "Error")
		return
		
	if !_check_folder_exists():
		var currentMapPathFull: String = "res://stages-unpacked/" + pack_name
		DirAccess.make_dir_absolute(currentMapPathFull)
		OS.shell_open(ProjectSettings.globalize_path(currentMapPathFull))
		var currentStagePathFull := ProjectSettings.globalize_path(currentMapPathFull + "/" + pack_name + ".tscn")
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://addons/nophenia_level_exporter/resources/stage_testLevel.tscn"), currentStagePathFull)
		
		if not edit_created_scene(currentStagePathFull):
			OS.alert("Map modifications failed.", "Error")
		
		%current_map.text = currentMapPathFull
		config.set_value("settings", "current_map", currentMapPathFull)
		config.save("user://level_exporter.cfg")
	_check_folder_exists()

func edit_created_scene(path: String) -> bool:
	var packed := load(path) as PackedScene
	if packed == null:
		OS.alert("Could not load scene " + path, "Error")
		return false
	
	var root := packed.instantiate()
	root.name = "stage_" + pack_name
	
	var pack_stage := root.get_node_or_null("stageName")
	if pack_stage == null:
		OS.alert("Could not find stageName node", "Error")
		root.free()
		return false
	pack_stage.name = pack_name
	
	root.set("stage_name", pack_name)
	root.set("stage_author", pack_author)
	
	var err := packed.pack(root)
	if err != OK:
		OS.alert("Pack failed: " + error_string(err), "Error")
		root.free()
		return false
	
	err = ResourceSaver.save(packed, path)
	if err != OK:
		OS.alert("Save failed: " + error_string(err), "Error")
		root.free()
		return false
	
	root.free()
	return true

func _check_folder_exists() -> bool:
	if DirAccess.dir_exists_absolute("res://stages-unpacked/" + pack_name):
		%create_template_button.disabled = true
		%create_template_button.text = "Folder already exists"
		return true
	else:
		%create_template_button.disabled = false
		%create_template_button.text = "Create template"
		return false
