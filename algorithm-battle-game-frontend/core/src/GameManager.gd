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
				"槍兵",
				"雙子",
				"坦克"
			]
		}
	},
	"log":[
		[
			{
				"unit": "雙子0b",
				"action": "move",
				"direct": "right"
			},
			{
				"unit": "坦克b",
				"action": "move",
				"direct": "right"
			},
		],
		[
			{
				"unit": "坦克b",
				"action": "move",
				"direct": "up"
			},
			{
				"unit": "坦克r",
				"action": "hurt",
				"direct": null
			},
		],
		[
			{
				"unit": "坦克b",
				"action": "move",
				"direct": "down"
			},
			{
				"unit": "雙子1r",
				"action": "die",
				"direct": null
			},
		],
		[
			{
				"unit": "坦克b",
				"action": "move",
				"direct": "left"
			},
		],
	]
}

func _ready() -> void:
	await get_tree().process_frame
	board.init()
	unit_manager.set_data(replay_data)
	unit_manager.start_replay()
