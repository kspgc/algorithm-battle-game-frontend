extends Node2D

var base_scene = preload("res://entity/Base/sprite_base.tscn")
var health_text = preload("res://asset/health/health.png")

func init() -> void:
	_create_health(Vector2(-25,40), 1)
	_create_health(Vector2(0,40), 2)
	_create_health(Vector2(25,40), 3)
	
func _create_health(pos: Vector2, id: int) -> void:
	var entity = base_scene.instantiate()
	entity.texture = health_text
	add_child(entity)
	entity.position = pos
	entity.name = str(id)
