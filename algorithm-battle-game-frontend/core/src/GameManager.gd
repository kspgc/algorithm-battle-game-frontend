extends Node

@onready var board = $Board
@onready var unit_manager = $UnitManager


func _ready() -> void:
	await get_tree().process_frame
	board.init()
	unit_manager.start_replay()
