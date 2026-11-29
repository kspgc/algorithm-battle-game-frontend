extends Node2D

const base_unit_scene = preload("res://entity/Unit/BaseUnit/BaseUnit.tscn")


func start_replay() -> void:
	_inst_unit("盜賊b", Vector2i(0,2))

func _inst_unit(type: String, pos: Vector2i) -> void:
	var unit = base_unit_scene.instantiate()
	unit.init(type, pos)
	add_child(unit)
