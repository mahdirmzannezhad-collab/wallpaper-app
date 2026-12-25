extends Area2D
class_name MehrshekanMemoryShard

signal collected
var phase: int = 0
var pulse: float = 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	var shape_node := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 23.0
	shape_node.shape = shape
	add_child(shape_node)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	pulse += delta * 2.8
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body is MehrshekanPlayer:
		collected.emit()
		queue_free()

func _draw() -> void:
	var r := 10.0 + sin(pulse) * 2.0
	var tint := Color(0.34,0.91,0.92) if phase == 0 else Color(0.76,0.53,1.0)
	draw_circle(Vector2.ZERO, r + 9.0, Color(tint.r,tint.g,tint.b,0.16))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-r),Vector2(r*0.7,0),Vector2(0,r),Vector2(-r*0.7,0)]), tint)
	draw_circle(Vector2.ZERO, 3.0, Color(1,1,1,0.9))
