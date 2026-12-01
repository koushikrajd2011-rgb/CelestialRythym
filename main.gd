extends Node2D

var notes = [
	[0, 4, 8, 11, 14, 17, 20, 23, 27, 30, 33, 36, 39, 42, 46, 49, 52, 55, 58, 61, 64, 67, 71, 74, 77, 80, 83, 86, 90, 93, 96, 99, 102, 105, 108, 111, 115, 118, 121, 124, 127, 130, 134, 137, 140, 143, 146, 149, 152, 155, 159, 162, 165, 168, 171, 174, 178, 181, 184, 187, 190, 193, 196, 199, 203, 206, 209, 212, 215, 218, 222, 225, 228, 231, 234, 237, 240, 243, 247, 250, 253, 256, 259, 262, 266, 269, 272, 275, 278, 281],
	[1, 5, 9, 12, 15, 18, 21, 24, 28, 31, 34, 37, 40, 43, 47, 50, 53, 56, 59, 62, 65, 68, 72, 75, 78, 81, 84, 87, 91, 94, 97, 100, 103, 106, 109, 112, 116, 119, 122, 125, 128, 131, 135, 138, 141, 144, 147, 150, 153, 156, 160, 163, 166, 169, 172, 175, 179, 182, 185, 188, 191, 194, 197, 200, 204, 207, 210, 213, 216, 219, 223, 226, 229, 232, 235, 238, 241, 244, 248, 251, 254, 257, 260, 263],
	[2, 6, 10, 13, 16, 19, 22, 25, 29, 32, 35, 38, 41, 44, 48, 51, 54, 57, 60, 63, 66, 69, 73, 76, 79, 82, 85, 88, 92, 95, 98, 101, 104, 107, 110, 113, 117, 120, 123, 126, 129, 132, 136, 139, 142, 145, 148, 151, 154, 157, 161, 164, 167, 170, 173, 176, 180, 183, 186, 189, 192, 195, 198, 201, 205, 208, 211, 214, 217, 220, 224, 227, 230, 233, 236, 239, 242, 245, 249, 252, 255, 258, 261, 264, 267, 270, 273, 276, 279, 282],
	[3, 7, 11, 14, 17, 20, 23, 26, 30, 33, 36, 39, 42, 45, 49, 52, 55, 58, 61, 64, 67, 70, 74, 77, 80, 83, 86, 89, 93, 96, 99, 102, 105, 108, 111, 114, 118, 121, 124, 127, 130, 133, 137, 140, 143, 146, 149, 152, 155, 158, 162, 165, 168, 171, 174, 177, 181, 184, 187, 190, 193, 196, 199, 202, 206, 209, 212, 215, 218, 221, 225, 228, 231, 234, 237, 240, 243, 246, 250, 253, 256, 259, 262, 265]
]

var score := 0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	queue_redraw()

	for i in 4:
		var lane = notes[i]
		while not lane.is_empty():
			var note = lane[0]
			if note < $Conductor.beat - 0.5:
				lane.pop_front()
			else:
				break

func _draw() -> void:
	for i in 5:
		var start = Vector2(100 * i + 200, 0)
		var end = Vector2(100 * i + 200, 720)
		draw_line(start, end, Color.WHITE)
		if i < 4:
			var label_pos = Vector2(100 * (i+0.5) + 200, 620 + 30)
			draw_string(ThemeDB.fallback_font, label_pos, str(i+1), HORIZONTAL_ALIGNMENT_CENTER)

	var judge_start = Vector2(200, 620)
	var judge_end = Vector2(100 * 4 + 200, 620)
	draw_line(judge_start, judge_end, Color.WHITE)

	for i in 4:
		for note in notes[i]:
			var y = 620 + 100 * ($Conductor.beat - note)
			var start = Vector2(100 * i + 200, y)
			var end = Vector2(100 * (i+1) + 200, y)
			draw_line(start, end, Color.WHITE, 5)

	draw_string(ThemeDB.fallback_font, Vector2(60, 60), "Score: " + str(score))

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("1"):
		_handle_lane_press(0)
	elif event.is_action_pressed("2"):
		_handle_lane_press(1)
	elif event.is_action_pressed("3"):
		_handle_lane_press(2)
	elif event.is_action_pressed("4"):
		_handle_lane_press(3)

func _handle_lane_press(lane: int) -> void:
	var lane_notes = notes[lane]
	if lane_notes.is_empty():
		return

	var note = lane_notes[0]

	if abs($Conductor.beat - note) < 0.5:
		lane_notes.pop_front()
		score += 1
