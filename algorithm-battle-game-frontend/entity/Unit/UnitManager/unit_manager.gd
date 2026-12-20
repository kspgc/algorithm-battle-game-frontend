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
		"attack":
			_do_directional_action(action)
		"pull":
			_do_pull(action)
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
	if action["action"] == "attack" and str(action["unit"]).begins_with("la_"):
		_spawn_la_lance(unit.board_pos, dir_vec)

func _spawn_la_lance(origin_grid: Vector2i, dir_vec: Vector2i) -> void:
	if dir_vec == Vector2i.ZERO:
		return
	const LANCE_PATH := "res://asset/vfx/la_lance.png"
	const SHADER_PATH := "res://asset/vfx/la_starlight.gdshader"
	if not ResourceLoader.exists(LANCE_PATH):
		push_warning("lance texture not found: " + LANCE_PATH)
		return
	var dir := Vector2(dir_vec.x, dir_vec.y)
	var origin := Utils.grid_to_world_pos(origin_grid)

	var sprite := Sprite2D.new()
	sprite.texture = load(LANCE_PATH)
	if ResourceLoader.exists(SHADER_PATH):
		var mat := ShaderMaterial.new()
		mat.shader = load(SHADER_PATH)
		sprite.material = mat
	# 圖片 300x300（朝上），尾端位於 (150,250)，offset 設 (0,-100) 讓旋轉中心對齊角色
	sprite.offset = Vector2(0.0, -100.0)
	sprite.rotation = dir.angle() + PI * 0.5
	sprite.z_index = 4
	sprite.position = origin - dir * 20.0
	sprite.scale = Vector2(0.88, 0.76)
	sprite.modulate.a = 0.0
	add_child(sprite)

	# 前刺 -> 短停 -> 較慢的柔和星光淡出
	var thrust_time := GameData.game_speed * 0.20
	var hold_time := GameData.game_speed * 0.15
	var fade_time := GameData.game_speed * 0.95
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "position", origin, thrust_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "scale", Vector2.ONE, thrust_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 1.0, thrust_time * 0.65)
	tween.set_parallel(false)
	tween.tween_interval(hold_time)
	tween.set_parallel(true)
	tween.tween_property(sprite, "position", origin + dir * 12.0, fade_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(sprite, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.set_parallel(false)
	tween.tween_callback(sprite.queue_free)

func _do_pull(action: Dictionary) -> void:
	var unit = _get_unit(action["unit"])
	if unit == null:
		return
	var direct = action.get("direct")
	if direct == null:
		return
	var dir_vec: Vector2i = Utils.string_direct_to_vector2i(direct)
	_spawn_pull_hook(unit.board_pos, dir_vec)

func _spawn_pull_hook(origin_grid: Vector2i, dir_vec: Vector2i) -> void:
	if dir_vec == Vector2i.ZERO:
		return
	var dir := Vector2(dir_vec.x, dir_vec.y)
	var origin := Utils.grid_to_world_pos(origin_grid)

	# 預設伸出 2.5 格；若距離 2~3 格有目標單位，就精準勾到該單位中心
	var reach_cells := 2.5
	for dist in [2, 3]:
		var dist_i: int = int(dist)
		var check_grid: Vector2i = origin_grid + dir_vec * dist_i
		if _has_unit_at(check_grid):
			reach_cells = float(dist_i)
			break
	var start_pos := origin + dir * (GameData.GRIDWIDTH * 0.35)
	var end_pos := origin + dir * (GameData.GRIDWIDTH * reach_cells)

	var chain := Line2D.new()
	chain.width = 7.0
	chain.default_color = Color("#2F3D9E")
	chain.begin_cap_mode = Line2D.LINE_CAP_ROUND
	chain.end_cap_mode = Line2D.LINE_CAP_ROUND
	chain.z_index = 4
	chain.add_point(origin)
	chain.add_point(start_pos)
	add_child(chain)

	const HOOK_PATH := "res://asset/vfx/pu_hook.png"
	var hook := Sprite2D.new()
	if ResourceLoader.exists(HOOK_PATH):
		hook.texture = load(HOOK_PATH)
	hook.rotation = dir.angle()
	hook.z_index = 5
	hook.position = start_pos
	add_child(hook)

	var update_hook := func(pos: Vector2) -> void:
		if is_instance_valid(hook):
			hook.position = pos
		if is_instance_valid(chain) and chain.get_point_count() >= 2:
			chain.set_point_position(1, pos)

	# 總長 0.80 * GameData.game_speed：伸出 -> 短停勾住 -> 往回拉 -> 清除
	var out_time := GameData.game_speed * 0.22
	var hold_time := GameData.game_speed * 0.10
	var pull_time := GameData.game_speed * 0.48
	var tween := create_tween()
	tween.tween_method(update_hook, start_pos, end_pos, out_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_interval(hold_time)
	tween.set_parallel(true)
	tween.tween_method(update_hook, end_pos, start_pos, pull_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(hook, "modulate:a", 0.0, pull_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(chain, "modulate:a", 0.0, pull_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.set_parallel(false)
	tween.tween_callback(func() -> void:
		if is_instance_valid(hook):
			hook.queue_free()
		if is_instance_valid(chain):
			chain.queue_free()
	)

func _has_unit_at(grid_pos: Vector2i) -> bool:
	for child in get_children():
		if child is Sprite2D and not child.is_queued_for_deletion() and child.has_method("move"):
			if child.board_pos == grid_pos:
				return true
	return false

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
	var marker = _create_area_marker(pos, Color(1.0, 0.35, 0.1, 0.24))
	add_child(marker)
	_spell_markers[caster] = marker
	# 詠唱期間微幅呼吸閃爍，提示即將引爆
	var pulse := marker.create_tween().set_loops()
	pulse.tween_property(marker, "modulate:a", 0.45, GameData.game_speed * 0.5).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(marker, "modulate:a", 1.0, GameData.game_speed * 0.5).set_trans(Tween.TRANS_SINE)

func _do_explode(action: Dictionary) -> void:
	var caster: String = action["unit"]
	_remove_spell_marker(caster)
	var pos = _parse_pos(action.get("pos"))
	if pos == null:
		return

	const EXPLODE_SHADER := "res://asset/vfx/ma_explode.gdshader"
	var blast := _create_area_marker(pos, Color.WHITE)
	blast.z_index = 6
	add_child(blast)

	var duration := GameData.game_speed * 0.95
	if ResourceLoader.exists(EXPLODE_SHADER):
		var mat := ShaderMaterial.new()
		mat.shader = load(EXPLODE_SHADER)
		mat.set_shader_parameter("progress", 0.0)
		blast.material = mat

		var tween := create_tween()
		tween.tween_method(func(val: float) -> void:
			if is_instance_valid(mat):
				mat.set_shader_parameter("progress", val)
		, 0.0, 1.0, duration)
		tween.tween_callback(blast.queue_free)
	else:
		blast.color = Color(1.0, 0.55, 0.1, 0.7)
		var tween := create_tween()
		tween.tween_property(blast, "modulate:a", 0.0, duration)
		tween.tween_callback(blast.queue_free)

	_shake_impact(7.0, GameData.game_speed * 0.35)

func _shake_impact(strength: float, duration: float) -> void:
	var steps := 5
	var step_time := duration / float(steps)
	var tween := create_tween()
	for i in range(steps - 1):
		var decay := 1.0 - float(i) / float(steps)
		var offset := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * strength * decay
		tween.tween_property(self, "position", offset, step_time)
	tween.tween_property(self, "position", Vector2.ZERO, step_time)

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
