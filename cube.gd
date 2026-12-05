extends Sprite2D

var base_scale = Vector2.ONE
var pulse_tween: Tween

func _ready():
	rotation_degrees = -45
	base_scale = scale
	hide()

func pulse():
	if pulse_tween and pulse_tween.is_running():
		pulse_tween.kill()

	scale = base_scale

	pulse_tween = create_tween()
	pulse_tween.tween_property(
		self,
		"scale",
		base_scale * 1.3,
		0.12
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	pulse_tween.tween_property(
		self,
		"scale",
		base_scale,
		0.16
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
