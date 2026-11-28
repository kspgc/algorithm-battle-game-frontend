extends Node

@onready var board = $Board

func _ready() -> void:
	await get_tree().process_frame
	board.init()
	start_replay()

func start_replay() -> void:
	pass

func _process(delta: float) -> void:
	pass
