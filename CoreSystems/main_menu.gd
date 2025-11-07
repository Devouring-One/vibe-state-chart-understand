class_name MainMenu
extends Node2D


func _on_button_start_pressed() -> void:
	# Send event to change state to Game
	get_tree().get_first_node_in_group("MainGameStateGroup").send_event("start_game")


func _on_button_quit_pressed() -> void:
	# Send event to change state to Exit
	get_tree().get_first_node_in_group("MainGameStateGroup").send_event("exit_game")
