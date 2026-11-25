# Look-dev: the look of this game, one screen: palette + form + light.
# Captured to .studioigor/captures/lookdev/*.png by tools/capture.gd.
extends Node2D

var palette := [
	Color("#2b1d13"),  # 0 dominant - umber shadow
	Color("#d8c39b"),  # 1 secondary - bleached sand
	Color("#8b6b46"),  # 2 supporting - weathered wood/brass
	Color("#4a3828"),  # 3 supporting - deep shadow
	Color("#c99a4e"),  # 4 accent - brass (mechanisms)
	Color("#2f6f6a"),  # 5 reserved - time magic (only here)
]


func _draw() -> void:
	# sky, two bands: a bleached strip and a lower shadow, at different heights
	draw_rect(Rect2(0, 60, 1600, 70), palette[1])
	draw_rect(Rect2(0, 200, 1600, 40), palette[3])
	# arch row: three arches, different widths and offsets, as separate slabs
	draw_rect(Rect2(200, 130, 200, 90), palette[2])
	draw_rect(Rect2(500, 100, 260, 70), palette[4])
	draw_rect(Rect2(880, 150, 220, 100), palette[2])
	# the divider between the halves: a band across the middle with a gap
	draw_rect(Rect2(150, 220, 250, 10), palette[2])
	draw_rect(Rect2(550, 240, 130, 10), palette[4])
	# the ruined half: two platforms of different heights and widths
	draw_rect(Rect2(100, 290, 500, 160), palette[0])
	draw_rect(Rect2(200, 430, 260, 100), palette[3])
	# the prosperous half: a higher, bleached platform with a deep shadow ring
	draw_rect(Rect2(700, 240, 900, 260), palette[1])
	draw_rect(Rect2(600, 220, 700, 40), palette[3])
	# the camel, as an off-center silhouette, not on the ground
	draw_rect(Rect2(600, 180, 200, 90), palette[0])
	draw_rect(Rect2(820, 150, 120, 40), palette[2])
	# brass mechanisms as stands: two shapes of very different sizes
	draw_rect(Rect2(250, 380, 160, 60), palette[4])
	draw_rect(Rect2(900, 460, 120, 130), palette[2])
