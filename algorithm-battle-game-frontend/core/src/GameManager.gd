extends Node

@onready var board = $Board

func _ready() -> void:
	await get_tree().process_frame
	board.init()


func _process(delta: float) -> void:
	pass
