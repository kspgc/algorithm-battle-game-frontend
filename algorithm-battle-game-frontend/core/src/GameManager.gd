extends Node

@onready var board = $Board
@onready var unit_manager = $UnitManager

var replay_data: Dictionary = {
	"init":{
		"first": "b",
		"unit": {
			"b": [
				"雙子",
				"盜賊",
				"坦克"
			],
			"r": [
				"雙子",
				"槍兵",
				"坦克"
			]
		}
	}
}

func _ready() -> void:
	await get_tree().process_frame
	board.init()
	unit_manager.start_replay(replay_data)
