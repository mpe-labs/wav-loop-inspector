@tool
extends EditorPlugin

const CHECK := preload("res://addons/mpe_wav_loop_inspector/loop_readout.gd")
const LABEL := "Inspect Selected WAV Loop"


func _enter_tree() -> void:
	add_tool_menu_item(LABEL, _inspect)


func _exit_tree() -> void:
	remove_tool_menu_item(LABEL)


func _inspect() -> void:
	var paths := EditorInterface.get_selected_paths()
	if paths.size() != 1 or paths[0].get_extension().to_lower() != "wav":
		_show_result("Select one imported WAV file in the FileSystem dock.")
		return
	_show_result(CHECK.describe(paths[0]))


func _show_result(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "WAV Loop Inspector"
	dialog.dialog_text = message
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	EditorInterface.get_base_control().add_child(dialog)
	dialog.popup_centered()
