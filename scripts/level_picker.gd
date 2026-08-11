@tool
extends Window


@onready var directory_list: VBoxContainer = $"%levels_list"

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

func _on_close_requested() -> void:
	clear_directory_list()
	hide()

func _on_pick_map_button_pressed() -> void:
	generate_dir_buttons()
	self.popup_centered()

func _ready() -> void:
	%export_dir.text = ProjectSettings.globalize_path("user://custom_levels")

func _on_file_dialog_dir_selected(dir: String) -> void:
	self.text = dir

func _on_pressed() -> void:
	%file_dialog.popup_file_dialog()
