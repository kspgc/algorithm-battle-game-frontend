extends Node

@onready var board = $Board
@onready var unit_manager = $UnitManager

var replay_data: Dictionary = {
	"init": {
		"unit": {
			"b": [
				"th",
				"tw",
				"ta"
			],
			"r": [
				"la",
				"pu",
				"ma"
			]
		}
	},
	"log": [
		# Tick 1: th_b 與 ta_b 右移
		[
			{"unit": "th_b", "action": "move", "direct": "right"},
			{"unit": "ta_b", "action": "move", "direct": "right"},
		],
		# Tick 2: th_b 再右移一格；la_r 左移
		[
			{"unit": "th_b", "action": "move", "direct": "right"},
			{"unit": "la_r", "action": "move", "direct": "left"},
		],
		# Tick 3: ta_b 向上推 tw0_b（垂直推人波紋特效）
		[
			{"unit": "ta_b", "action": "push", "direct": "up"},
			{"unit": "tw0_b", "action": "move", "direct": "up"},
		],
		# Tick 4: tw0_b 被推的第 2 格移動
		[
			{"unit": "tw0_b", "action": "move", "direct": "up"},
		],
		# Tick 5: ma_r 詠唱 explosion（顯示 3x3 預警框）
		[
			{"unit": "ma_r", "action": "explosion", "direct": null, "pos": {"X": 2, "Y": 2}},
		],
		# Tick 6: ta_b 向上補位；pu_r 左移
		[
			{"unit": "ta_b", "action": "move", "direct": "up"},
			{"unit": "pu_r", "action": "move", "direct": "left"},
		],
		# Tick 7: ta_b 再向上貼到 th_b 身旁；la_r 攻擊示意
		[
			{"unit": "ta_b", "action": "move", "direct": "up"},
			{"unit": "la_r", "action": "attack", "direct": "left"},
		],
		# Tick 8: ta_b 向右推 th_b（水平推人波紋特效）
		[
			{"unit": "ta_b", "action": "push", "direct": "right"},
			{"unit": "th_b", "action": "move", "direct": "right"},
		],
		# Tick 9: th_b 被推的第 2 格移動；pu_r 拉人示意
		[
			{"unit": "th_b", "action": "move", "direct": "right"},
			{"unit": "pu_r", "action": "pull", "direct": "left"},
		],
		# Tick 10: ma_r 引爆 (2,2)，範圍內 ta_b 受傷、tw0_b 死亡
		[
			{"unit": "ma_r", "action": "explode", "direct": null, "pos": {"X": 2, "Y": 2}},
			{"unit": "ta_b", "action": "hurt", "direct": null},
			{"unit": "tw0_b", "action": "die", "direct": null},
		],
		# Tick 11: ma_r 再次詠唱 explosion
		[
			{"unit": "ma_r", "action": "explosion", "direct": null, "pos": {"X": 5, "Y": 2}},
		],
		# Tick 12: ma_r 被打斷（移除預警框）
		[
			{"unit": "ma_r", "action": "cancel", "direct": null},
		],
	],
	"result": {
		"winner": "b",
		"reason": "normal"
	}
}

var _games: Array = []
var _play_token: int = 0
var _js_message_callback = null
var _result_layer: CanvasLayer = null
var _result_panel: PanelContainer = null
var _result_title_label: Label = null
var _result_reason_label: Label = null

func _ready() -> void:
	await get_tree().process_frame
	board.init()
	_setup_result_overlay()
	if OS.has_feature("web"):
		_setup_web_bridge()
		_post_to_parent({"source": "abg-godot", "type": "ready"})
	else:
		_games = [replay_data]
		_start_playback(_games)

func _setup_web_bridge() -> void:
	_js_message_callback = JavaScriptBridge.create_callback(_on_web_message)
	var window = JavaScriptBridge.get_interface("window")
	window.abgWebMessageCallback = _js_message_callback
	JavaScriptBridge.eval("""
		if (!window.abgWebMessageListenerInstalled) {
			window.abgWebMessageListenerInstalled = true;
			window.addEventListener('message', function (event) {
				var data = event.data;
				if (!data || data.source !== 'abg-web') {
					return;
				}
				if (typeof window.abgWebMessageCallback !== 'function') {
					return;
				}
				try {
					window.abgWebMessageCallback(JSON.stringify(data));
				} catch (err) {
					console.error('abg-godot: failed to handle message', err);
				}
			});
		}
	""", true)

func _on_web_message(args: Array) -> void:
	if args.is_empty():
		return
	var parsed = JSON.parse_string(str(args[0]))
	if not parsed is Dictionary:
		_post_to_parent({"source": "abg-godot", "type": "error", "message": "invalid message payload"})
		return
	_handle_web_message(parsed)

func _handle_web_message(payload: Dictionary) -> void:
	var type := str(payload.get("type", ""))
	match type:
		"load":
			var games = payload.get("games", null)
			if not _validate_games(games):
				_post_to_parent({"source": "abg-godot", "type": "error", "message": "invalid games payload"})
				return
			_games = games
			_start_playback(games)
		"restart":
			if _games.is_empty():
				_post_to_parent({"source": "abg-godot", "type": "error", "message": "no games loaded"})
				return
			_start_playback(_games)
		_: 
			pass

func _validate_games(games) -> bool:
	if not games is Array or games.is_empty():
		return false
	for game in games:
		if not game is Dictionary:
			return false
		if not game.has("init") or not game.has("log"):
			return false
		var init_data = game["init"]
		var log_data = game["log"]
		if not init_data is Dictionary or not log_data is Array:
			return false
		var unit_data = init_data.get("unit")
		if not unit_data is Dictionary:
			return false
		var b_units = unit_data.get("b")
		var r_units = unit_data.get("r")
		if not b_units is Array or not r_units is Array:
			return false
		if b_units.size() < 3 or r_units.size() < 3:
			return false
		for unit_type in b_units:
			if not unit_type is String:
				return false
		for unit_type in r_units:
			if not unit_type is String:
				return false
		for time_actions in log_data:
			if not time_actions is Array:
				return false
			for action in time_actions:
				if not action is Dictionary:
					return false
				if action.has("pos") and action["pos"] != null:
					var pos = action["pos"]
					if not pos is Dictionary:
						return false
					var has_upper = pos.has("X") and pos.has("Y")
					var has_lower = pos.has("x") and pos.has("y")
					if not has_upper and not has_lower:
						return false
	return true

func _start_playback(games: Array) -> void:
	_play_token += 1
	var token := _play_token
	_hide_result_overlay()
	unit_manager.cancel_replay()
	_play_games(games, token)

func _play_games(games: Array, token: int) -> void:
	var last_result: Dictionary = {}
	for i in range(games.size()):
		if token != _play_token:
			return
		var game_number := i + 1
		_clear_units()
		await get_tree().process_frame
		if token != _play_token:
			return
		_post_to_parent({"source": "abg-godot", "type": "gameStart", "gameNumber": game_number})
		unit_manager.set_data(games[i])
		await unit_manager.start_replay()
		if token != _play_token:
			return
		var end_payload := {"source": "abg-godot", "type": "gameEnd", "gameNumber": game_number}
		if games[i].has("result") and games[i]["result"] is Dictionary:
			last_result = games[i]["result"]
			end_payload["result"] = last_result
		_post_to_parent(end_payload)
	if token != _play_token:
		return
	_show_result_overlay(last_result)
	_post_to_parent({"source": "abg-godot", "type": "allFinished"})

func _setup_result_overlay() -> void:
	_result_layer = CanvasLayer.new()
	_result_layer.layer = 10
	_result_layer.visible = false
	add_child(_result_layer)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_layer.add_child(center)

	_result_panel = PanelContainer.new()
	_result_panel.custom_minimum_size = Vector2(360.0, 0.0)
	center.add_child(_result_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 28)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_result_panel.add_child(hbox)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	hbox.add_child(vbox)

	_result_title_label = Label.new()
	_result_title_label.add_theme_font_size_override("font_size", 28)
	vbox.add_child(_result_title_label)

	_result_reason_label = Label.new()
	_result_reason_label.add_theme_font_size_override("font_size", 16)
	_result_reason_label.add_theme_color_override("font_color", Color("#E2E8F0"))
	vbox.add_child(_result_reason_label)

	var replay_btn := Button.new()
	replay_btn.text = "重看"
	replay_btn.custom_minimum_size = Vector2(96.0, 46.0)
	replay_btn.add_theme_font_size_override("font_size", 18)
	replay_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color("#334155")
	btn_style.border_color = Color("#94A3B8")
	btn_style.set_border_width_all(2)
	btn_style.set_corner_radius_all(8)
	btn_style.content_margin_left = 18.0
	btn_style.content_margin_right = 18.0
	replay_btn.add_theme_stylebox_override("normal", btn_style)
	var btn_hover := btn_style.duplicate()
	btn_hover.bg_color = Color("#475569")
	replay_btn.add_theme_stylebox_override("hover", btn_hover)
	replay_btn.pressed.connect(_on_replay_pressed)
	hbox.add_child(replay_btn)

func _show_result_overlay(result: Dictionary) -> void:
	if _result_layer == null:
		return
	var winner := str(result.get("winner", "draw"))
	var reason := str(result.get("reason", ""))
	var title := "平局"
	var accent := Color("#94A3B8")
	match winner:
		"b":
			title = "藍方獲勝"
			accent = Color("#60A5FA")
		"r":
			title = "紅方獲勝"
			accent = Color("#F87171")

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.08, 0.11, 0.16, 0.90)
	panel_style.border_color = accent
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(12)
	panel_style.content_margin_left = 28.0
	panel_style.content_margin_right = 28.0
	panel_style.content_margin_top = 20.0
	panel_style.content_margin_bottom = 20.0
	_result_panel.add_theme_stylebox_override("panel", panel_style)

	_result_title_label.text = title
	_result_title_label.add_theme_color_override("font_color", accent)
	_result_reason_label.text = "原因：" + (reason if reason != "" else "未知")
	_result_layer.visible = true

func _hide_result_overlay() -> void:
	if _result_layer != null:
		_result_layer.visible = false

func _on_replay_pressed() -> void:
	if _games.is_empty():
		return
	_start_playback(_games)

func _clear_units() -> void:
	for child in unit_manager.get_children():
		child.free()

func _post_to_parent(payload: Dictionary) -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("window.parent.postMessage(%s, '*');" % JSON.stringify(payload), true)
