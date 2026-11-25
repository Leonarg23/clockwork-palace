# Look-dev: the look of this game, one screen: palette + form + light.
# Captured to .studioigor/captures/lookdev/*.png by tools/capture.gd.
extends Node2D

var PALETTE = [
	Color("#2b1d13"),  # dominant - umber shadow
	Color("#d8c39b"),  # secondary - bleached sand
	Color("#8b6b46"),  # supporting - weathered wood/brass
	Color("#4a3828"),  # supporting - deep shadow
	Color("#c99a4e"),  # accent - brass
	Color("#2f6f6a"),  # reserved - time magic
]


func _draw() -> void:
	var ox := 0.0
	var oy := -100.0
	# ground: bleached sand with a umber shadow band
	draw_rect(Rect2(-800, 620, 1600, 280), PALETTE[0])
	draw_rect(Rect2(-800, 640, 1600, 260), PALETTE[1])
	draw_rect(Rect2(-800, 760, 1600, 120), PALETTE[3])
	# ornamental band, from ORNAMENT pattern on the homepage PNG (flat line art)
	var m := 120.0
	while m < 900:
		draw_rect(Rect2(m - 4, 440, 8, 120), PALETTE[2])
		m += 180
	draw_rect(Rect2(-100, 440, 40, 120), PALETTE[5])  # reserved accent band
	draw_rect(Rect2(600, 440, 40, 120), PALETTE[2])
	# hero silhouette, black, on the lit sand (the parallax rule)
	draw_rect(Rect2(720, 470, 90, 260), Color("#1c120a"))
	draw_rect(Rect2(800, 480, 50, 150), Color("#2f1c0a"))  # scarf top
	draw_rect(Rect2(860, 470, 60, 260), Color("#1a1009"))  # another leg
	# brass key on the back
	draw_rect(Rect2(852, 500, 18, 30), PALETTE[4])
	# dust gradient along the ground
	for i in range(40):
		var x := -800 + i * 40
		draw_rect(Rect2(x, 790, 2, 2 + (i % 20)), Color(PALETTE[2].r * 0.6, PALETTE[2].g * 0.6, PALETTE[2].b * 0.6, 0.3 + 0.08 * i))
