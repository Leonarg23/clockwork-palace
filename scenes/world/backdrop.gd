# One parallax layer of the palace. layer 0 far arches, 1 columns and gears, 2 near pillars.
extends Node2D

var layer := 0


func _draw() -> void:
	if layer == 0:
		_far()
	elif layer == 1:
		_mid()
	else:
		_near()


func _far() -> void:
	for i in range(5):
		var x := 40.0 + i * 260.0
		draw_rect(Rect2(x, 120, 120, 600), Color("#241a12"))
		draw_rect(Rect2(x - 14, 104, 148, 18), Color("#2a1e15"))
		draw_circle(Vector2(x + 60, 96), 44, Color("#2a1e15"))
	draw_circle(Vector2(640, 210), 130, Color("#241a12"))
	draw_circle(Vector2(640, 210), 106, Color("#1d140d"))
	draw_line(Vector2(640, 210), Vector2(640, 140), Color("#2f2318"), 5)
	draw_line(Vector2(640, 210), Vector2(690, 210), Color("#2f2318"), 5)


func _mid() -> void:
	for i in range(4):
		var x := 120.0 + i * 320.0
		draw_rect(Rect2(x, 200, 60, 520), Color("#2a1e15"))
		draw_rect(Rect2(x - 8, 190, 76, 12), Color("#3b2a1d"))
		draw_line(Vector2(x + 30, 0), Vector2(x + 30, 120), Color("#2a1e15"), 3)
		draw_circle(Vector2(x + 30, 152), 36, Color("#2f2318"))
		draw_circle(Vector2(x + 30, 152), 22, Color("#1d140d"))


func _near() -> void:
	draw_rect(Rect2(-20, 0, 80, 720), Color(0.05, 0.03, 0.02, 0.9))
	draw_rect(Rect2(1220, 0, 80, 720), Color(0.05, 0.03, 0.02, 0.9))
