extends Sprite2D

@onready var Health = $Health

var unit_type: String
var health: int = 3
var board_pos: Vector2i

func init(type: String, init_pos: Vector2i) -> void:
	unit_type = type
	board_pos = init_pos
	var pos = Utils.grid_to_world_pos(board_pos)
	self.global_position = pos
	_set_texture()
	Health.init()

func move(pos_diff: Vector2i) -> void:
	board_pos += pos_diff
	var tar_pos = Utils.grid_to_world_pos(board_pos)
	var tween = create_tween()
	tween.tween_property(self, "position", tar_pos, GameData.game_speed)

func act_lunge(direct: Vector2i) -> void:
	if direct == Vector2i.ZERO:
		return
	var origin = Utils.grid_to_world_pos(board_pos)
	var offset = Vector2(direct.x, direct.y) * (GameData.GRIDWIDTH * 0.32)
	var tween = create_tween()
	tween.tween_property(self, "position", origin + offset, GameData.game_speed * 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", origin, GameData.game_speed * 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	
func hurt() -> void:
	Health.hurt()

func die() -> void:
	queue_free()

func _set_texture() -> void:
	var text_path = "res://asset/unit/%s.png" % unit_type
	if !ResourceLoader.exists(text_path):
		push_error("path not exist: ", text_path)
		return
	var text = load(text_path)
	self.texture = text
