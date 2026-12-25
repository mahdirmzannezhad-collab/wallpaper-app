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
	shape.radius = 25.0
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
	var r := 11.0 + sin(pulse) * 2.3
	var rotation := sin(pulse * 0.65) * 0.12
	var tint := Color("#70dcd6") if phase == 0 else Color("#bd8bff")
	for ring in range(3, 0, -1):
		var radius := r + float(ring) * 8.0
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(tint.r,tint.g,tint.b,0.055), 2.0, true)
	draw_set_transform(Vector2.ZERO, rotation, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([
		Vector2(0,-r-7),Vector2(r*0.65,-r*0.18),Vector2(r*0.48,r*0.72),
		Vector2(0,r+7),Vector2(-r*0.48,r*0.72),Vector2(-r*0.65,-r*0.18)
	]), tint.darkened(0.18))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0,-r-3),Vector2(r*0.38,-r*0.12),Vector2(0,r+3)
	]), tint.lightened(0.24))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0,-r-3),Vector2(-r*0.38,-r*0.12),Vector2(0,r+3)
	]), tint)
	draw_line(Vector2(0,-r-3),Vector2(0,r+3),Color("#fff1cf"),1.2,true)
	draw_circle(Vector2.ZERO,3.4,Color("#fff5d9"))
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	for i in range(3):
		var angle := pulse * 0.7 + TAU * float(i) / 3.0
		var point := Vector2(cos(angle),sin(angle)) * (r + 17.0)
		draw_circle(point,2.5,Color(tint.r,tint.g,tint.b,0.75))
