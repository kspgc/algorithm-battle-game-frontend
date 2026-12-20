extends Node2D

const base_unit_scene = preload("res://entity/Unit/BaseUnit/BaseUnit.tscn")

var replay_data: Dictionary
var _replay_token: int = 0
var _spell_markers: Dictionary = {}

func set_data(data: Dictionary) -> void:
	replay_data = data

func cancel_replay() -> void:
	_replay_token += 1
	_clear_spell_markers()

func start_replay() -> void:
	_replay_token += 1
	var token := _replay_token
	_clear_spell_markers()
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
		"attack", "pull":
			_do_directional_action(action)
		"push":
			_do_push(action)
		"explosion":
			_do_explosion_cast(action)
		"explode":
			_do_explode(action)
		"cancel":
			_do_cancel(action)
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

func _do_directional_action(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	if unit == null:
		return
	var direct = action.get("direct")
	if direct == null:
		return
	var dir_vec: Vector2i = Utils.string_direct_to_vector2i(direct)
	unit.act_lunge(dir_vec)

func _do_push(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	if unit == null:
		return
	var direct = action.get("direct")
	if direct == null:
		return
	var dir_vec: Vector2i = Utils.string_direct_to_vector2i(direct)
	unit.act_lunge(dir_vec)
	_spawn_push_wave(unit.board_pos, dir_vec)

func _spawn_push_wave(origin_grid: Vector2i, dir_vec: Vector2i) -> void:
	if dir_vec == Vector2i.ZERO:
		return
	var dir := Vector2(dir_vec.x, dir_vec.y)
	var start_center := Utils.grid_to_world_pos(origin_grid) + dir * (GameData.GRIDWIDTH * 0.5)
	var travel := dir * GameData.GRIDWIDTH
	var bar_size := Vector2(8.0, GameData.GRIDWIDTH * 0.88) if dir_vec.x != 0 else Vector2(GameData.GRIDWIDTH * 0.88, 8.0)

	# 1 條主波紋 + 3 條殘影，全部在單一 GameData.game_speed 時間框內跑完 1 格
	var layer_count := 4
	var step_delay := GameData.game_speed * 0.06
	var move_duration := GameData.game_speed * 0.72
	for i in range(layer_count):
		var bar := ColorRect.new()
		bar.size = bar_size
		bar.z_index = 4
		var alpha := 0.9 - float(i) * 0.2
		bar.color = Color(1.0, 0.86, 0.35, alpha)
		bar.position = start_center - bar_size * 0.5
		add_child(bar)

		var target_pos := start_center + travel - bar_size * 0.5
		var delay := float(i) * step_delay
		var tween := create_tween()
		if delay > 0.0:
			tween.tween_interval(delay)
		tween.set_parallel(true)
		tween.tween_property(bar, "position", target_pos, move_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(bar, "modulate:a", 0.0, move_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.set_parallel(false)
		tween.tween_callback(bar.queue_free)

func _do_explosion_cast(action: Dictionary) -> void:
	var caster: String = action["unit"]
	var pos = _parse_pos(action.get("pos"))
	if pos == null:
		push_warning("explosion missing pos: " + str(action))
		return
	_remove_spell_marker(caster)
	var marker = _create_area_marker(pos, Color(1.0, 0.35, 0.1, 0.25))
	add_child(marker)
	_spell_markers[caster] = marker

func _do_explode(action: Dictionary) -> void:
	var caster: String = action["unit"]
	_remove_spell_marker(caster)
	var pos = _parse_pos(action.get("pos"))
	if pos == null:
		return
	var flash = _create_area_marker(pos, Color(1.0, 0.55, 0.1, 0.6))
	add_child(flash)
	var tween = create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, GameData.game_speed)
	tween.tween_callback(flash.queue_free)

func _do_cancel(action: Dictionary) -> void:
	_remove_spell_marker(action["unit"])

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

func _parse_pos(raw_pos):
	if not raw_pos is Dictionary:
		return null
	if raw_pos.has("X") and raw_pos.has("Y"):
		return Vector2i(int(raw_pos["X"]), int(raw_pos["Y"]))
	if raw_pos.has("x") and raw_pos.has("y"):
		return Vector2i(int(raw_pos["x"]), int(raw_pos["y"]))
	return null

func _create_area_marker(center: Vector2i, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	var size := float(GameData.GRIDWIDTH * 3)
	rect.size = Vector2(size, size)
	rect.color = color
	rect.z_index = 2
	rect.position = Utils.grid_to_world_pos(center) - rect.size * 0.5
	return rect

func _remove_spell_marker(caster: String) -> void:
	if not _spell_markers.has(caster):
		return
	var marker = _spell_markers[caster]
	_spell_markers.erase(caster)
	if is_instance_valid(marker):
		marker.queue_free()

func _clear_spell_markers() -> void:
	for caster in _spell_markers.keys():
		var marker = _spell_markers[caster]
		if is_instance_valid(marker):
			marker.queue_free()
	_spell_markers.clear()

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
