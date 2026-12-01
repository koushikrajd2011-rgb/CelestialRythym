extends AudioStreamPlayer
@export var bpm = 91

var beat := 0.0

func _ready() -> void:
	pass 

func _process(delta: float) -> void:
	beat = get_playback_position() * bpm / 60
