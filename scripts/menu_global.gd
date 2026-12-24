@tool
extends Control

var directory_list: VBoxContainer
var file_names: Array
var config = ConfigFile.new()
var author_name: String
var pack_name: String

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
	
	var oneTscn: bool = false
	var mapFile: String
	for file in DirAccess.get_files_at(%current_map.text):
		if oneTscn:
			OS.alert("Only one .tscn file allowed in project root.\nMove your other .tscn files into a subfolder and leave the main stage file at the map root.", "Error")
			return
		if file.get_extension() == "tscn":
			oneTscn = true
			mapFile = file
	
	if oneTscn == false:
		OS.alert("Missing main stage file. Move or create your main stage file at the project root.\n\nTip: The map creator does this for you.")
		return

	if mapFile.get_basename() != %current_map.text.split("/")[-1].split("-")[-1]:
		var format_string = "Map name doesn't match folder name. Make sure your main .tscn file has the same name as your map file.\n\nIf unsure: rename %s to %s"
		var error_string = format_string % [mapFile, %current_map.text.split("/")[-1].split("-")[-1] + ".tscn"]
		OS.alert(error_string, "Error")
		return
		
	
	if !export_dir.is_empty() && !package_name.is_empty():
		var zip_writer = ZIPPacker.new()
		
		zip_writer.open(export_dir.path_join(package_name + ".zip"))
		zip_writer.add_directory("stages-unpacked".path_join(package_name))
		_pack_files_in_dir("res://stages-unpacked".path_join(package_name), zip_writer)
		_pack_godot_files(file_names, zip_writer)
		zip_writer.close()
		if OS.has_feature("macos"):
			export_dir = "file://" + export_dir
		file_names = []
		OS.shell_open(export_dir)

func _pack_godot_files(files, zip_writer):
	zip_writer.add_directory(".godot/imported/")
	var godot_files = DirAccess.get_files_at("res://.godot/imported/")
	var files_to_pack: Array
	for _file in files:
		for _godot_file in godot_files:
			if _godot_file.contains(_file):
				files_to_pack.append(_godot_file)
	files_to_pack = unique_array_normalized(files_to_pack)
	for _file in files_to_pack:
		zip_writer.start_file(".godot/imported/".path_join(_file))
		var file_bytes = FileAccess.get_file_as_bytes("res://.godot/imported/".path_join(_file))
		zip_writer.write_file(file_bytes)
		zip_writer.close_file()

# Stolen from https://forum.godotengine.org/t/remove-duplicate-entries-from-arrays/139268/12 :nia:
func unique_array_normalized(array: Array) -> Array:
	var output := {}
	for element in array:
		if not element in output:
			output[element] = true
	return output.keys()

func _pack_files_in_dir(dir, zip_writer):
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
			_pack_files_in_dir(dir.path_join(_file), zip_writer)
		else:
			# Actions if a file
			zip_writer.start_file(dir.path_join(_file).replace("res://", ""))
			var file_bytes = FileAccess.get_file_as_bytes(dir.path_join(_file))
			zip_writer.write_file(file_bytes)
			zip_writer.close_file()
			file_names.append(_file)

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

func _on_author_name_text_changed(new_text: String) -> void:
	author_name = new_text
	_check_folder_exists()

func _on_pack_name_text_changed(new_text: String) -> void:
	pack_name = new_text
	_check_folder_exists()

func _on_create_template_button_pressed() -> void:
	if author_name.is_empty() || pack_name.is_empty():
			OS.alert("Author name and map name cannot be empty.", "Error")
			return
	if !_check_folder_exists():
		var currentMapPathFull: String = "res://stages-unpacked/" + author_name + "-" + pack_name
		DirAccess.make_dir_absolute(currentMapPathFull)
		OS.shell_open(ProjectSettings.globalize_path(currentMapPathFull))
		DirAccess.copy_absolute(ProjectSettings.globalize_path("res://addons/nophenia_level_exporter/resources/stage_testLevel.tscn"), ProjectSettings.globalize_path(currentMapPathFull + "/" + author_name + "-" + pack_name + ".tscn"))
		
		%current_map.text = currentMapPathFull
		config.set_value("settings", "current_map", currentMapPathFull)
		config.save("user://level_exporter.cfg")
	_check_folder_exists()

func _check_folder_exists() -> bool:
	if DirAccess.dir_exists_absolute("res://stages-unpacked/" + author_name + "-" + pack_name):
		%create_template_button.disabled = true
		%create_template_button.text = "Folder already exists"
		return true
	else:
		%create_template_button.disabled = false
		%create_template_button.text = "Create template"
		return false
