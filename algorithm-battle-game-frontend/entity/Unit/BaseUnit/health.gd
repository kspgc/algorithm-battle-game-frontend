extends Node2D

var base_scene = preload("res://entity/Base/sprite_base.tscn")
var health_text = preload("res://asset/health/health.png")

var cur_health = 3

func init() -> void:
	_create_health(Vector2(-25,40), 1)
	_create_health(Vector2(0,40), 2)
	_create_health(Vector2(25,40), 3)
	
func hurt() -> void:
	var node = get_node_or_null(str(cur_health))
	if node == null:
		push_error("Node doesn't exist: " + str(cur_health))
		return
	node.queue_free()
	cur_health -= 1
	
func _create_health(pos: Vector2, id: int) -> void:
	var entity = base_scene.instantiate()
	entity.texture = health_text
	add_child(entity)
	entity.position = pos
	entity.name = str(id)
