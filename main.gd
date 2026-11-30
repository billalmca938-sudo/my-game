extends Node2D
# الواحة الليلية: مرحلة أصلية قصيرة.

const Player = preload("res://player.gd")
const Art = preload("res://art.gd")

var player: CharacterBody2D
var box: RigidBody2D
var rope
var trap: Area2D
var trap_time := 0.0
var beacons: Array = []
var checkpoint := Vector2(150, 570)
var box_start := Vector2(520, 570)
var deaths := 0
var won := false
var sky
var menu: Control
var pause_button: Button
var title: Label
var play_button: Button
var restart_button: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var back := CanvasLayer.new()
	back.layer = -1
	add_child(back)
	sky = Art.NightSky.new()
	back.add_child(sky)

	var world := Node2D.new()
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(world)

	for x in [330, 1560, 2700, 2930]:
		var palm = Art.Palm.new()
		palm.position = Vector2(x, 600)
		world.add_child(palm)

	_ground(world, Rect2(-60, 0, 60, 900))
	_ground(world, Rect2(0, 600, 1300, 400))
	_ground(world, Rect2(820, 470, 120, 130))    # صخرة عالية: تحتاج الصندوق
	_ground(world, Rect2(1440, 600, 560, 400))
	_ground(world, Rect2(2380, 600, 760, 400))
	_ground(world, Rect2(3140, 0, 60, 900))

	for x in [1100, 1900]:
		var beacon = Art.Beacon.new()
		beacon.position = Vector2(x, 600)
		world.add_child(beacon)
		beacons.append(beacon)
		_area(world, Vector2(x, 560), Vector2(24, 80), _on_beacon.bind(beacon))

	rope = Art.Rope.new()
	rope.position = Vector2(2190, 260)
	world.add_child(rope)

	trap = _area(world, Vector2(1700, 500), Vector2(48, 48), _on_hazard)
	trap.add_child(Art.Gear.new())
	_area(world, Vector2(1500, 900), Vector2(4000, 120), _on_hazard)

	var pool = Art.Pool.new()
	pool.position = Vector2(2820, 598)
	world.add_child(pool)
	_area(world, Vector2(2820, 560), Vector2(150, 80), _on_goal)

	box = RigidBody2D.new()
	box.mass = 2.0
	box.lock_rotation = true
	box.position = box_start
	_add_shape(box, Vector2(60, 60))
	box.add_child(Art.Crate.new())
	world.add_child(box)

	player = Player.new()
	player.rope = rope
	player.position = checkpoint
	_add_shape(player, Vector2(30, 56))
	player.art = Art.Robot.new()
	player.art.position = Vector2(0, 1)
	player.add_child(player.art)
	world.add_child(player)

	var dust := CPUParticles2D.new()
	dust.amount = 45
	dust.lifetime = 7.0
	dust.preprocess = 7.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(600, 260)
	dust.gravity = Vector2.ZERO
	dust.direction = Vector2(-1, -0.15)
	dust.initial_velocity_min = 8.0
	dust.initial_velocity_max = 26.0
	dust.scale_amount_min = 1.0
	dust.scale_amount_max = 3.0
	dust.color = Color(1, 0.9, 0.7, 0.3)
	dust.position = Vector2(0, -100)
	player.add_child(dust)

	var cam := Camera2D.new()
	cam.position = Vector2(100, -110)
	cam.zoom = Vector2(1.25, 1.25)
	cam.limit_left = -60
	cam.limit_right = 3200
	cam.limit_bottom = 740
	cam.position_smoothing_enabled = true
	player.add_child(cam)

	_build_ui()
	_show_menu("الواحة الليلية", "ابدأ", false)

func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	trap_time += delta
	trap.position.y = 495.0 + sin(trap_time * 1.8) * 75.0

func _process(_delta: float) -> void:
	sky.cam_x = player.position.x

func _add_shape(body: Node2D, size: Vector2) -> void:
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)

func _ground(parent: Node, r: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = r.get_center()
	_add_shape(body, r.size)
	var art = Art.Ground.new()
	art.size = r.size
	body.add_child(art)
	parent.add_child(body)

func _area(parent: Node, pos: Vector2, size: Vector2, callback: Callable) -> Area2D:
	var area := Area2D.new()
	area.position = pos
	_add_shape(area, size)
	area.body_entered.connect(callback)
	parent.add_child(area)
	return area

func _button(text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(340, 78)
	b.add_theme_font_size_override("font_size", 34)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(callback)
	return b

func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	pause_button = _button("II", func(): _show_menu("استراحة", "متابعة", true))
	pause_button.custom_minimum_size = Vector2(84, 72)
	pause_button.position = Vector2(24, 24)
	ui.add_child(pause_button)

	menu = ColorRect.new()
	menu.color = Color(0.03, 0.04, 0.12, 0.55)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(menu)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(center)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	center.add_child(column)
	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color("ffeec2"))
	column.add_child(title)
	play_button = _button("", _on_play)
	column.add_child(play_button)
	restart_button = _button("ارجع لآخر نقطة حفظ", func():
		respawn()
		_on_play())
	column.add_child(restart_button)

func _show_menu(heading: String, action: String, can_restart: bool) -> void:
	title.text = heading
	play_button.text = action
	restart_button.visible = can_restart
	menu.visible = true
	pause_button.visible = false
	player.clear_touches()
	get_tree().paused = true

func _on_play() -> void:
	if won:
		get_tree().paused = false
		get_tree().reload_current_scene()
		return
	menu.visible = false
	pause_button.visible = true
	get_tree().paused = false

func _on_beacon(body: Node2D, beacon) -> void:
	if body == player and not beacon.lit:
		beacon.lit = true
		checkpoint = Vector2(beacon.position.x, 570)

func _on_hazard(body: Node2D) -> void:
	if body == player:
		deaths += 1
		respawn.call_deferred()

func _on_goal(body: Node2D) -> void:
	if body == player and not won:
		won = true
		_show_menu.call_deferred("وصلت إلى الماء!\nعدد المحاولات الضائعة: %d" % deaths, "العب من جديد", false)

func respawn() -> void:
	player.reset(checkpoint)
	# الصندوق يرجع فقط إذا لم نتجاوز الصخرة بعد
	if checkpoint.x < 940:
		PhysicsServer2D.body_set_state(box.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0, box_start))
		box.linear_velocity = Vector2.ZERO
