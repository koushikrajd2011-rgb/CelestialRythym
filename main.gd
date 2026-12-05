extends Node2D

@onready var conductor = $Conductor
@onready var cube = $Cube
@onready var play_button = $CanvasLayer/PlayButton

const ARROW_TEXTURE = preload("res://arrow.png")
const VERTICAL_LINE_TEXTURE = preload("res://horizontalline.png")
const HORIZONTAL_LINE_TEXTURE = preload("res://verticalline.png")

const JUDGE_Y = 620.0
const NOTE_SPEED = 100.0
const ARROW_SIZE = Vector2(100, 100)

@export var score_font: Font

var game_started = false
var score = 0
var animation_time = 0.0

var notes = [
	[0, 4, 8, 11, 14, 17, 20, 23, 27, 30, 33, 36, 39, 42, 46, 49, 52, 55, 58, 61, 64, 67, 71, 74, 77, 80, 83, 86, 90, 93, 96, 99, 102, 105, 108, 111, 115, 118, 121, 124, 127, 130, 134, 137, 140, 143, 146, 149, 152, 155, 159, 162, 165, 168, 171, 174, 178, 181, 184, 187, 190, 193, 196, 199, 203, 206, 209, 212, 215, 218, 222, 225, 228, 231, 234, 237, 240, 243, 247, 250, 253, 256, 259, 262, 266, 269, 272, 275, 278, 281],
	[1, 5, 9, 12, 15, 18, 21, 24, 28, 31, 34, 37, 40, 43, 47, 50, 53, 56, 59, 62, 65, 68, 72, 75, 78, 81, 84, 87, 91, 94, 97, 100, 103, 106, 109, 112, 116, 119, 122, 125, 128, 131, 135, 138, 141, 144, 147, 150, 153, 156, 160, 163, 166, 169, 172, 175, 179, 182, 185, 188, 191, 194, 197, 200, 204, 207, 210, 213, 216, 219, 223, 226, 229, 232, 235, 238, 241, 244, 248, 251, 254, 257, 260, 263],
	[2, 6, 10, 13, 16, 19, 22, 25, 29, 32, 35, 38, 41, 44, 48, 51, 54, 57, 60, 63, 66, 69, 73, 76, 79, 82, 85, 88, 92, 95, 98, 101, 104, 107, 110, 113, 117, 120, 123, 126, 129, 132, 136, 139, 142, 145, 148, 151, 154, 157, 161, 164, 167, 170, 173, 176, 180, 183, 186, 189, 192, 195, 198, 201, 205, 208, 211, 214, 217, 220, 224, 227, 230, 233, 236, 239, 242, 245, 249, 252, 255, 258, 261, 264, 267, 270, 273, 276, 279, 282],
	[3, 7, 11, 14, 17, 20, 23, 26, 30, 33, 36, 39, 42, 45, 49, 52, 55, 58, 61, 64, 67, 70, 74, 77, 80, 83, 86, 89, 93, 96, 99, 102, 105, 108, 111, 114, 118, 121, 124, 127, 130, 133, 137, 140, 143, 146, 149, 152, 155, 158, 162, 165, 168, 171, 174, 177, 181, 184, 187, 190, 193, 196, 199, 202, 206, 209, 212, 215, 218, 221, 225, 228, 231, 234, 237, 240, 243, 246, 250, 253, 256, 259, 262, 265]
]


func _ready():
	game_started = false
	score = 0

	conductor.stop()
	conductor.beat = 0.0

	cube.hide()
	play_button.show()

	if not play_button.pressed.is_connected(_on_play_button_pressed):
		play_button.pressed.connect(_on_play_button_pressed)

	queue_redraw()


func _on_play_button_pressed():
	if game_started:
		return

	game_started = true
	score = 0
	animation_time = 0.0

	play_button.hide()
	cube.show()

	conductor.beat = 0.0
	conductor.play()

	queue_redraw()


func _process(delta):
	if not game_started:
		return

	animation_time += delta

	for lane in range(4):
		while notes[lane].size() > 0 and notes[lane][0] < conductor.beat - 0.5:
			notes[lane].pop_front()

	queue_redraw()


func _draw():
	if not game_started:
		return

	for i in range(5):
		var x = 200 + i * 100

		draw_texture_rect(
			VERTICAL_LINE_TEXTURE,
			Rect2(x - 60, -28, 120, 950),
			false
		)

	draw_texture_rect(
		HORIZONTAL_LINE_TEXTURE,
		Rect2(180, 428, 460, 400),
		false
	)

	for lane in range(4):
		for note in notes[lane]:
			var x = 250 + lane * 100
			var y = JUDGE_Y + NOTE_SPEED * (conductor.beat - note)

			if y < -100 or y > 850:
				continue

			var shift = sin(animation_time * 3.0 + float(note)) * 5.0
			var zoom = 1.0 + sin(animation_time * 3.0 + float(note)) * 0.06

			var animated_size = ARROW_SIZE * zoom

			draw_texture_rect(
				ARROW_TEXTURE,
				Rect2(
					Vector2(x + shift, y) - animated_size / 2.0,
					animated_size
				),
				false
			)

	var font_to_use = score_font if score_font != null else ThemeDB.fallback_font

	draw_string(
		font_to_use,
		Vector2(60, 60),
		"SCORE: " + str(score),
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		28,
		Color.WHITE
	)


func spawn_hit_particles(position: Vector2):
	var particles = CPUParticles2D.new()

	particles.position = position
	particles.amount = 24
	particles.lifetime = 0.45
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.direction = Vector2(0, -1)
	particles.spread = 180.0
	particles.initial_velocity_min = 100.0
	particles.initial_velocity_max = 240.0
	particles.gravity = Vector2(0, 180)
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 5.0
	particles.color = Color("#A6F0FF")

	add_child(particles)

	particles.finished.connect(particles.queue_free)
	particles.emitting = true


func _unhandled_key_input(event):
	if not game_started:
		return

	if not event is InputEventKey:
		return

	if not event.pressed or event.echo:
		return

	var lane = -1

	match event.keycode:
		KEY_1:
			lane = 0
		KEY_2:
			lane = 1
		KEY_3:
			lane = 2
		KEY_4:
			lane = 3

	if lane == -1:
		return

	if notes[lane].is_empty():
		return

	var difference = abs(conductor.beat - notes[lane][0])

	if difference <= 0.15:
		var hit_x = 250 + lane * 100
		var hit_y = JUDGE_Y + NOTE_SPEED * (conductor.beat - notes[lane][0])

		spawn_hit_particles(Vector2(hit_x, hit_y))

		notes[lane].pop_front()
		score += 1
		cube.pulse()

		queue_redraw()
