extends AudioStreamPlayer

@export var bpm: float = 91

var beat: float = 0.0

func _process(delta):
	if playing:
		beat = get_playback_position() * bpm / 60.0
