extends Node

@onready var board = $Board
@onready var unit_manager = $UnitManager

var replay_data: Dictionary = {
	"init":{
		"unit": {
			"b": [
				"tw",
				"th",
				"ta"
			],
			"r": [
				"la",
				"tw",
				"ta"
			]
		}
	},
	"log":[
		[
			{
				"unit": "tw0_b",
				"action": "move",
				"direct": "right"
			},
			{
				"unit": "ta_b",
				"action": "move",
				"direct": "right"
			},
		],
		[
			{
				"unit": "ta_b",
				"action": "move",
				"direct": "up"
			},
			{
				"unit": "ta_r",
				"action": "hurt",
				"direct": null
			},
		],
		[
			{
				"unit": "ta_b",
				"action": "move",
				"direct": "down"
			},
			{
				"unit": "tw1_r",
				"action": "die",
				"direct": null
			},
		],
		[
			{
				"unit": "ta_b",
				"action": "move",
				"direct": "left"
			},
		],
	]
}

var _games: Array = []
var _play_token: int = 0
var _js_message_callback = null

func _ready() -> void:
	await get_tree().process_frame
	board.init()
	if OS.has_feature("web"):
		_setup_web_bridge()
		_post_to_parent({"source": "abg-godot", "type": "ready"})
	else:
		unit_manager.set_data(replay_data)
		unit_manager.start_replay()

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
	unit_manager.cancel_replay()
	_play_games(games, token)

func _play_games(games: Array, token: int) -> void:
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
			end_payload["result"] = games[i]["result"]
		_post_to_parent(end_payload)
	if token != _play_token:
		return
	_post_to_parent({"source": "abg-godot", "type": "allFinished"})

func _clear_units() -> void:
	for child in unit_manager.get_children():
		child.free()

func _post_to_parent(payload: Dictionary) -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("window.parent.postMessage(%s, '*');" % JSON.stringify(payload), true)
