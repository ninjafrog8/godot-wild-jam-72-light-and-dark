extends Node


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func play_sound(sound: AudioStream, lower_pitch = 0.9, upper_pitch = 1.1, position = 0.0):
	var n = get_node("SoundEffects").duplicate()
	add_child(n)

	n.set_stream(sound)
	n.pitch_scale = randf_range(lower_pitch, upper_pitch)
	n.play(position)
