extends Node2D

const base_unit_scene = preload("res://entity/Unit/BaseUnit/BaseUnit.tscn")


func start_replay(data: Dictionary) -> void:
	_inst_unit("坦克b", Vector2i(0,2))
	var unit = get_node_or_null("坦克b")
	if unit == null:
		return
	unit.move(Vector2i(1,0))

func _inst_unit(type: String, pos: Vector2i) -> void:
	var unit = base_unit_scene.instantiate()
	unit.name = type
	add_child(unit)
	unit.init(type, pos)
