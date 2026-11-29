extends CharacterBody2D
# الكمبيوتر: الأسهم والمسافة. الهاتف: اسحب أفقياً للحركة، ولأعلى للقفز.

const SPEED := 240.0
const JUMP := -470.0
const GRAVITY := 1200.0
const PUSH := 40.0
const PUSH_SPEED := 110.0
const DEADZONE := 30.0
const SWIPE_UP := 60.0

var touches := {}      # رقم الإصبع -> نقطة البداية
var directions := {}   # رقم الإصبع -> اتجاه الحركة
var jumped := {}
var jump_requested := false

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
			directions.erase(event.index)
			jumped.erase(event.index)
	elif event is InputEventScreenDrag and touches.has(event.index):
		var delta: Vector2 = event.position - touches[event.index]
		if absf(delta.x) > DEADZONE:
			directions[event.index] = signf(delta.x)
		if delta.y < -SWIPE_UP and not jumped.has(event.index):
			jumped[event.index] = true
			jump_requested = true
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_up"):
		jump_requested = true

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("ui_left", "ui_right")
	for d in directions.values():
		dir = d
	velocity.x = dir * SPEED
	velocity.y += GRAVITY * delta
	if jump_requested and is_on_floor():
		velocity.y = JUMP
	jump_requested = false
	move_and_slide()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var other := c.get_collider()
		var side := -signf(c.get_normal().x)
		if other is RigidBody2D and absf(c.get_normal().x) > 0.7 and other.linear_velocity.x * side < PUSH_SPEED:
			other.apply_central_impulse(Vector2(side * PUSH, 0))
