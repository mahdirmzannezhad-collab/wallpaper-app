extends Area2D
class_name MehrshekanMemoryShard

signal collected
var phase: int = 0
var pulse: float = 0.0
var collecting: bool = false
var collect_clock: float = 0.0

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
	if collecting:
		collect_clock = minf(0.30, collect_clock + delta)
		var progress := collect_clock / 0.30
		scale = Vector2.ONE * (1.0 + progress * 0.62)
		modulate.a = 1.0 - progress
		if collect_clock >= 0.30:
			queue_free()
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body is MehrshekanPlayer and not collecting:
		collecting = true
		set_deferred("monitoring", false)
		collected.emit()

func _draw() -> void:
	var r := 11.0 + sin(pulse) * 2.3
	var rotation := sin(pulse * 0.65) * 0.12
	var bob := sin(pulse * 0.72) * 3.0
	var tint := Color("#70dcd6") if phase == 0 else Color("#bd8bff")
	if collecting:
		tint = tint.lightened(0.34)
	draw_set_transform(Vector2(0.0, bob), rotation, Vector2.ONE)
	for ring in range(3, 0, -1):
		var radius := r + float(ring) * 8.0
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(tint.r,tint.g,tint.b,0.055), 2.0, true)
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
	if collecting:
		for spark in range(8):
			var spark_angle := TAU * float(spark) / 8.0
			var spark_radius := r + 20.0 + collect_clock * 90.0
			var spark_point := Vector2(cos(spark_angle), sin(spark_angle)) * spark_radius
			draw_circle(spark_point, 2.1, Color("#fff0ce", 0.88 * (1.0 - collect_clock / 0.30)))
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	for i in range(3):
		var angle := pulse * 0.7 + TAU * float(i) / 3.0
		var point := Vector2(cos(angle),sin(angle)) * (r + 17.0)
		draw_circle(point,2.5,Color(tint.r,tint.g,tint.b,0.75))
