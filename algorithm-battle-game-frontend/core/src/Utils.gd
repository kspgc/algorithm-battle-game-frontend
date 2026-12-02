extends Node

static func grid_to_world_pos(pos: Vector2i) -> Vector2:
	var x = pos.x * GameData.GRIDWIDTH
	var y = pos.y * GameData.GRIDWIDTH
	return Vector2(x,y) + GameData.TOPLEFTPOS

static func string_direct_to_vector2i(direct) -> Vector2i:
	match direct:
		"up":
			return Vector2i.UP
		"right":
			return Vector2i.RIGHT
		"down":
			return Vector2i.DOWN
		"left":
			return Vector2i.LEFT
		_:
			push_error("undefined direct: ", direct)
			return Vector2i(0,0)
