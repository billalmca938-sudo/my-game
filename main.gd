extends Node2D
# نموذج أولي: كل الأشكال تُنشأ من الشيفرة، دون أي ملفات رسومات.

const Player = preload("res://player.gd")

var player: CharacterBody2D
var box: RigidBody2D
var checkpoint := Vector2(150, 500)
var box_start := Vector2(600, 570)

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("1d3a4a"))
	_ground(Rect2(0, 600, 1300, 200))
	_ground(Rect2(760, 460, 260, 24))   # منصة عالية: ادفع الصندوق لتصل إليها
	_ground(Rect2(1440, 600, 900, 200)) # بعد الحفرة
	_ground(Rect2(-40, 0, 40, 800))
	_area(Rect2(1180, 540, 20, 60), Color("e9c46a"), _on_checkpoint)
	_area(Rect2(1300, 760, 140, 40), Color("e76f51"), _on_hazard)
	_area(Rect2(-200, 900, 3000, 100), Color.TRANSPARENT, _on_hazard)

	box = RigidBody2D.new()
	box.mass = 2.0
	box.lock_rotation = true
	box.position = box_start
	_add_rect(box, Vector2(60, 60), Color("f4a261"))
	add_child(box)

	player = Player.new()
	player.position = checkpoint
	_add_rect(player, Vector2(32, 56), Color("f1faee"))
	add_child(player)

	var cam := Camera2D.new()
	cam.position = Vector2(0, -120)
	cam.position_smoothing_enabled = true
	player.add_child(cam)

func _add_rect(body: Node2D, size: Vector2, color: Color) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	var poly := Polygon2D.new()
	var h := size / 2
	poly.polygon = PackedVector2Array([-h, Vector2(h.x, -h.y), h, Vector2(-h.x, h.y)])
	poly.color = color
	body.add_child(poly)

func _ground(r: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = r.get_center()
	_add_rect(body, r.size, Color("457b6d"))
	add_child(body)

func _area(r: Rect2, color: Color, callback: Callable) -> void:
	var area := Area2D.new()
	area.position = r.get_center()
	_add_rect(area, r.size, color)
	area.body_entered.connect(callback)
	add_child(area)

func _on_checkpoint(body: Node2D) -> void:
	if body == player:
		checkpoint = Vector2(1190, 560)

func _on_hazard(body: Node2D) -> void:
	if body == player:
		respawn.call_deferred()

func respawn() -> void:
	player.position = checkpoint
	player.velocity = Vector2.ZERO
	PhysicsServer2D.body_set_state(box.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0, box_start))
	box.linear_velocity = Vector2.ZERO
