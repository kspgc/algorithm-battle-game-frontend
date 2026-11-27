extends Node2D

var grid_scene = preload("res://entity/Board/asset_scene/grid.tscn")
var frame_scene = preload("res://entity/Board/asset_scene/frame.tscn")

func init() -> void:
	set_board()


func set_board() -> void:
	for i in range(1, GameData.ROW - 1):
		for j in range(GameData.COLUMN):
			_inst_grid(i,j)
	_inst_grid(0,2)
	_inst_grid(0,3)
	_inst_grid(0,4)
	_inst_grid(12,2)
	_inst_grid(12,3)
	_inst_grid(12,4)
	
func _inst_grid(i,j) -> void:
	var grid = grid_scene.instantiate()
	add_child(grid)
	grid.global_position = Utils.grid_to_world_pos(Vector2i(i,j))
	
	var frame = frame_scene.instantiate()
	add_child(frame)
	frame.global_position = Utils.grid_to_world_pos(Vector2i(i,j))
