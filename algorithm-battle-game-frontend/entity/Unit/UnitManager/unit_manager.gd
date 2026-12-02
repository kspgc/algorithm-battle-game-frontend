extends Node2D

const base_unit_scene = preload("res://entity/Unit/BaseUnit/BaseUnit.tscn")

var replay_data: Dictionary

func set_data(data: Dictionary) -> void:
	replay_data = data

func start_replay() -> void:
	var init_units: Dictionary = replay_data["init"]["unit"]
	_init_unit(init_units)
	var replay_log: Array = replay_data["log"]
	for time_actions in replay_log:
		for action in time_actions:
			_do_action(action)
		await get_tree().create_timer(GameData.game_speed).timeout

func _do_action(action: Dictionary) -> void:
	match action["action"]:
		"move":
			_do_move(action)
		"hurt":
			_do_hurt(action)
		"die":
			_do_die(action)

func _do_move(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	var direct = action["direct"]
	var pos_diff: Vector2i = Utils.string_direct_to_vector2i(direct)
	unit.move(pos_diff)

func _do_hurt(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	unit.hurt()

func _do_die(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	unit.die()

func _init_unit(init_units: Dictionary):
	for i in range(3):
		if init_units["b"][i] == "雙子":
			_inst_unit(init_units["b"][i] + "1b", Vector2i(0, i+2))
			_inst_unit(init_units["b"][i] + "0b", Vector2i(1, i+2))
		else:
			_inst_unit(init_units["b"][i] + "b", Vector2i(0, i+2))
	for i in range(3):
		if init_units["r"][i] == "雙子":
			_inst_unit(init_units["r"][i] + "1r", Vector2i(12, 4-i))
			_inst_unit(init_units["r"][i] + "0r", Vector2i(11, 4-i))
		else:
			_inst_unit(init_units["r"][i] + "r", Vector2i(12, 4-i))
		

func _inst_unit(type: String, pos: Vector2i) -> void:
	var unit = base_unit_scene.instantiate()
	unit.name = type
	add_child(unit)
	unit.init(type, pos)

func _get_unit(name: String) -> Sprite2D:
	var node = get_node_or_null(name) as Sprite2D
	if node == null:
		push_error("unit doesn't exist or isn't Sprite2D: " + name)
	return node
