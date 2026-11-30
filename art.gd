extends RefCounted
# أدوات رسم وأشكال أصلية، كلها بالشيفرة.

class NightSky extends Node2D:
	var cam_x := 0.0
	var t := 0.0
	var size := Vector2(1280, 720)
	var stars: Array[Vector3] = []

	func _init() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for i in 140:
			stars.append(Vector3(rng.randf(), rng.randf() * 0.65, rng.randf()))

	func _process(delta: float) -> void:
		t += delta
		size = get_viewport_rect().size
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
			PackedColorArray([Color("0b1033"), Color("0b1033"), Color("6b4a7a"), Color("6b4a7a")]))
		for s in stars:
			var a := 0.45 + 0.4 * sin(t * (1.0 + s.z * 2.0) + s.z * 20.0)
			draw_circle(Vector2(s.x * w, s.y * h), 1.0 + s.z * 1.3, Color(1, 0.96, 0.85, a))
		var moon := Vector2(w * 0.78, h * 0.2)
		for i in range(6, 0, -1):
			draw_circle(moon, 48.0 + i * 13.0, Color(1, 0.93, 0.75, 0.025))
		draw_circle(moon, 48.0, Color("ffeec2"))
		_dunes(h * 0.64, 55.0, 0.08, Color("4a3566"))
		_dunes(h * 0.73, 45.0, 0.2, Color("38264f"))
		_dunes(h * 0.82, 35.0, 0.4, Color("291b3b"))

	func _dunes(base: float, amp: float, factor: float, color: Color) -> void:
		var pts := PackedVector2Array()
		var x := 0.0
		while x <= size.x + 24.0:
			var u := x + cam_x * factor
			pts.append(Vector2(x, base + sin(u * 0.006) * amp + sin(u * 0.0137 + 2.0) * amp * 0.45))
			x += 24.0
		pts.append(Vector2(x, size.y))
		pts.append(Vector2(0, size.y))
		draw_colored_polygon(pts, color)

class Robot extends Node2D:
	var facing := 1.0
	var walk := 0.0
	var moving := false
	var airborne := false
	var hanging := false
	var t := 0.0

	func _process(delta: float) -> void:
		t += delta
		if moving and not airborne:
			walk += delta * 13.0
		queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(facing, 1))
		var metal := Color("e8a96b")
		var dark := Color("7a4b3a")
		var swing := sin(walk) * 7.0 if moving and not airborne else 0.0
		var bob := absf(cos(walk)) * 2.0 if moving and not airborne else sin(t * 2.5) * 1.0
		for side in [-1.0, 1.0]:
			var foot := Vector2(side * 7.0 + side * swing, 25)
			if airborne or hanging:
				foot = Vector2(side * 9.0 - 3.0, 20)
			draw_line(Vector2(side * 6, 11), foot, dark, 5.0)
			draw_rect(Rect2(foot.x - 5, foot.y - 1, 11, 4), dark)
		draw_rect(Rect2(-12, -6 - bob, 24, 19), metal)
		draw_circle(Vector2(0, 3 - bob), 4.0, Color("7ee8fa"))
		draw_rect(Rect2(-15, -28 - bob, 30, 20), metal.lightened(0.15))
		draw_rect(Rect2(-9, -24 - bob, 22, 11), Color("18213f"))
		var blink := 1.0 if fmod(t, 3.5) < 0.12 else 5.0
		for ex in [-2.0, 7.0]:
			draw_rect(Rect2(ex, -18.5 - bob - blink / 2.0, 4, blink), Color("7ee8fa"))
		draw_line(Vector2(-6, -28 - bob), Vector2(-10, -37 - bob), dark, 2.0)
		draw_circle(Vector2(-10, -38 - bob), 3.0, Color("ff7a70"))
		var hand := Vector2(3, -42) if hanging else Vector2(9 - swing, 9 - bob)
		draw_line(Vector2(0, -3 - bob), hand, dark, 4.0)

class Ground extends Node2D:
	var size := Vector2.ZERO

	func _draw() -> void:
		var r := Rect2(-size / 2.0, size)
		draw_rect(r, Color("8a5a44"))
		draw_rect(Rect2(r.position, Vector2(size.x, 9)), Color("e0a868"))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(size.x + size.y)
		for i in int(size.x / 18.0):
			var p := r.position + Vector2(rng.randf_range(4, size.x - 4), rng.randf_range(16, maxf(17, size.y - 4)))
			draw_circle(p, rng.randf_range(1.5, 4.0), Color("6d4436"))

class Crate extends Node2D:
	func _draw() -> void:
		draw_rect(Rect2(-30, -30, 60, 60), Color("b97745"))
		draw_rect(Rect2(-27, -27, 54, 54), Color("5c3826"), false, 5.0)
		draw_line(Vector2(-24, -24), Vector2(24, 24), Color("5c3826"), 5.0)
		draw_line(Vector2(-24, 24), Vector2(24, -24), Color("5c3826"), 5.0)

class Gear extends Node2D:
	func _process(delta: float) -> void:
		rotation += delta * 4.0

	func _draw() -> void:
		for i in 10:
			var a := TAU * i / 10.0
			draw_colored_polygon(PackedVector2Array([Vector2.from_angle(a - 0.22) * 24, Vector2.from_angle(a) * 37, Vector2.from_angle(a + 0.22) * 24]), Color("c9d1e6"))
		draw_circle(Vector2.ZERO, 26, Color("8f99b8"))
		draw_circle(Vector2.ZERO, 8, Color("ff7a70"))

class Palm extends Node2D:
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		var top := Vector2(14, -150)
		draw_polyline(PackedVector2Array([Vector2.ZERO, Vector2(3, -55), Vector2(8, -105), top]), Color("6d4436"), 11.0)
		for i in 6:
			var a := -PI + i * PI / 5.0 + sin(t * 1.3 + i) * 0.05
			var tip := top + Vector2.from_angle(a) * 75 + Vector2(0, 28)
			var mid := top + Vector2.from_angle(a) * 46 + Vector2(0, -6)
			draw_colored_polygon(PackedVector2Array([top, mid, tip, top + (tip - top) * 0.55 + Vector2(0, 8)]), Color("2f8f7a"))

class Beacon extends Node2D:
	var lit := false
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(-4, -52, 8, 52), Color("5c3826"))
		var c := Color("7ee8fa") if lit else Color("6c6f8c")
		if lit:
			draw_circle(Vector2(0, -60), 22 + sin(t * 4.0) * 3.0, Color(c, 0.2))
		draw_circle(Vector2(0, -60), 10, c)

class Pool extends Node2D:
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		for i in range(4, 0, -1):
			draw_circle(Vector2(0, 0), 40.0 + i * 20.0, Color(0.5, 0.9, 1.0, 0.04))
		var pts := PackedVector2Array([Vector2(-110, 4)])
		for i in 23:
			pts.append(Vector2(-110 + i * 10, -5 + sin(t * 3.0 + i * 0.7) * 2.5))
		pts.append(Vector2(110, 4))
		draw_colored_polygon(pts, Color("48cae4"))

class Rope extends Node2D:
	var length := 260.0
	var angle := 0.0
	var t := 0.0

	func _physics_process(delta: float) -> void:
		t += delta
		angle = sin(t * 2.0) * 0.75
		queue_redraw()

	func tip() -> Vector2:
		return position + Vector2(sin(angle), cos(angle)) * length

	func _draw() -> void:
		var end := tip() - position
		draw_line(Vector2.ZERO, end, Color("d9b779"), 4.0)
		draw_circle(Vector2.ZERO, 8, Color("5c3826"))
		draw_circle(end, 9, Color("ffd166"))
