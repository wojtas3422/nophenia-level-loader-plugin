@tool
extends Control

var directory_list: VBoxContainer

func _ready():
	add_to_group("level_exporter_menu")
	%export_dir.text = ProjectSettings.globalize_path("user://custom_levels")
	directory_list = %level_picker_window.get_node("%levels_list")

func _on_export_button_pressed() -> void:
	var export_dir = %export_dir.text
	var package_name = %current_map.text.split("/")[-1]
	if !export_dir.is_empty() && !package_name.is_empty():
		var zip_writer = ZIPPacker.new()
		zip_writer.open(export_dir.path_join(package_name + ".zip"))
		zip_writer.add_directory("stages-unpacked".path_join(package_name))
		_pack_files_in_dir("stages-unpacked".path_join(package_name), zip_writer)
		zip_writer.close()
		if OS.has_feature("macos"):
			export_dir = "file://" + export_dir
		OS.shell_open(export_dir)

func _pack_files_in_dir(dir, zip_writer):
	for file in ResourceLoader.list_directory(dir):
		if file.ends_with("/"):
			zip_writer.add_directory(dir.path_join(file))
			_pack_files_in_dir(dir.path_join(file), zip_writer)
		else:
			zip_writer.start_file(dir.path_join(file))
			var file_bytes = FileAccess.get_file_as_bytes("res://".path_join(dir).path_join(file))
			zip_writer.write_file(file_bytes)
			zip_writer.close_file()

func generate_dir_buttons() -> void:
	var levels = ResourceLoader.list_directory("res://stages-unpacked")
	for level in levels:
		level = level.replace("/", "")
		var button = Button.new()
		button.text = level
		button.set_anchors_preset(Control.PRESET_FULL_RECT)
		button.pressed.connect(func ():
			%current_map.text = "res://stages-unpacked".path_join(button.text)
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
	self.text = dir

func _on_path_picker_button_pressed() -> void:
	%file_dialog.popup_file_dialog()
