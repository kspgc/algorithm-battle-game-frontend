extends Node2D

const base_unit_scene = preload("res://entity/Unit/BaseUnit/BaseUnit.tscn")


func start_replay(data: Dictionary) -> void:
	var init_units: Dictionary = data["init"]["unit"]
	_init_unit(init_units)

func _init_unit(init_units: Dictionary):
	for i in range(3):
		if init_units["b"][i] == "雙子":
			_inst_unit(init_units["b"][i] + "1b", Vector2i(0, i+2))
			_inst_unit(init_units["b"][i] + "0b", Vector2i(1, i+2))
		else:
			_inst_unit(init_units["b"][i] + "b", Vector2i(0, i+2))
	for i in range(3):
		if init_units["r"][i] == "雙子":
			_inst_unit(init_units["r"][i] + "1r", Vector2i(12, 4-i))
			_inst_unit(init_units["r"][i] + "0r", Vector2i(11, 4-i))
		else:
			_inst_unit(init_units["r"][i] + "r", Vector2i(12, 4-i))
		

func _inst_unit(type: String, pos: Vector2i) -> void:
	var unit = base_unit_scene.instantiate()
	unit.name = type
	add_child(unit)
	unit.init(type, pos)
