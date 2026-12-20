extends Node2D

const base_unit_scene = preload("res://entity/Unit/BaseUnit/BaseUnit.tscn")

var replay_data: Dictionary
var _replay_token: int = 0

func set_data(data: Dictionary) -> void:
	replay_data = data

func cancel_replay() -> void:
	_replay_token += 1

func start_replay() -> void:
	_replay_token += 1
	var token := _replay_token
	var init_units: Dictionary = replay_data["init"]["unit"]
	_init_unit(init_units)
	var replay_log: Array = replay_data["log"]
	for time_actions in replay_log:
		if token != _replay_token:
			return
		for action in time_actions:
			_do_action(action)
		await get_tree().create_timer(GameData.game_speed).timeout
		if token != _replay_token:
			return

func _do_action(action: Dictionary) -> void:
	if not action.get("action") is String or not action.get("unit") is String:
		push_warning("invalid action: " + str(action))
		return
	match action["action"]:
		"move":
			_do_move(action)
		"hurt":
			_do_hurt(action)
		"die":
			_do_die(action)
		_:
			push_warning("unknown action: " + str(action["action"]))

func _do_move(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	if unit == null:
		return
	var direct = action.get("direct")
	var pos_diff: Vector2i = Utils.string_direct_to_vector2i(direct)
	unit.move(pos_diff)

func _do_hurt(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	if unit == null:
		return
	unit.hurt()

func _do_die(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	if unit == null:
		return
	unit.die()

func _init_unit(init_units: Dictionary):
	for i in range(3):
		if init_units["b"][i] == "tw":
			_inst_unit(init_units["b"][i] + "1_b", Vector2i(0, i+2))
			_inst_unit(init_units["b"][i] + "0_b", Vector2i(1, i+2))
		else:
			_inst_unit(init_units["b"][i] + "_b", Vector2i(0, i+2))
	for i in range(3):
		if init_units["r"][i] == "tw":
			_inst_unit(init_units["r"][i] + "1_r", Vector2i(12, 4-i))
			_inst_unit(init_units["r"][i] + "0_r", Vector2i(11, 4-i))
		else:
			_inst_unit(init_units["r"][i] + "_r", Vector2i(12, 4-i))
		

func _inst_unit(type: String, pos: Vector2i) -> void:
	var unit = base_unit_scene.instantiate()
	unit.name = type
	add_child(unit)
	unit.init(type, pos)

func _get_unit(unit_name: String) -> Sprite2D:
	var node = get_node_or_null(unit_name) as Sprite2D
	if node == null or node.is_queued_for_deletion():
		push_warning("unit doesn't exist or isn't Sprite2D: " + str(unit_name))
		return null
	return node
