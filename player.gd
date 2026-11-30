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
var art
var rope
var hanging := false
var momentum := 0.0
var grab_wait := 0.0

func clear_touches() -> void:
	touches.clear()
	directions.clear()
	jumped.clear()
	jump_requested = false

func reset(pos: Vector2) -> void:
	position = pos
	velocity = Vector2.ZERO
	momentum = 0.0
	hanging = false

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
	if dir != 0.0:
		art.facing = signf(dir)
	art.moving = dir != 0.0
	art.hanging = hanging
	grab_wait = maxf(0.0, grab_wait - delta)
	if hanging:
		position = rope.tip() + Vector2(0, 28)
		velocity = Vector2.ZERO
		if jump_requested:
			hanging = false
			grab_wait = 0.6
			momentum = 330.0 * art.facing
			velocity = Vector2(momentum, -430.0)
		jump_requested = false
		return
	if not is_on_floor() and grab_wait == 0.0 and rope != null and position.distance_to(rope.tip() + Vector2(0, 28)) < 70.0:
		hanging = true
		momentum = 0.0
		art.facing = 1.0
		return
	velocity.x = momentum if momentum != 0.0 else dir * SPEED
	velocity.y += GRAVITY * delta
	if jump_requested and is_on_floor():
		velocity.y = JUMP
	jump_requested = false
	move_and_slide()
	if is_on_floor() or is_on_wall():
		momentum = 0.0
	art.airborne = not is_on_floor()
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		var other := c.get_collider()
		var side := -signf(c.get_normal().x)
		if other is RigidBody2D and absf(c.get_normal().x) > 0.7 and other.linear_velocity.x * side < PUSH_SPEED:
			other.apply_central_impulse(Vector2(side * PUSH, 0))
