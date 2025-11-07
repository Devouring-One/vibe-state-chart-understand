class_name Main
extends Node2D

@onready var state_chart : StateChart = $StateChart
var level_instance : Node = null
var menu_instance : Node = null

func _on_exit_state_entered() -> void:
    
    #implement save settings here
    
    get_tree().quit()

func _on_game_state_entered() -> void:
    var level_scene = preload("res://platformer/Scenes/level_1.tscn")
    level_instance = level_scene.instantiate()
    add_child(level_instance)

func _on_game_state_exited() -> void:
    if level_instance != null:
        level_instance.queue_free()
        level_instance = null

func _on_main_menu_state_entered() -> void:
    var main_menu_scene = preload("res://CoreSystems/main_menu.tscn")
    menu_instance = main_menu_scene.instantiate()
    add_child(menu_instance)

func _on_main_menu_state_exited() -> void:
    if menu_instance != null:
        menu_instance.queue_free()
        menu_instance = null
