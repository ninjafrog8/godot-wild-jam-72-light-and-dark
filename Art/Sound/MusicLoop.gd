extends AudioStreamPlayer
class_name LoopedAudio

var loop_cooldown = 0.0
var pos = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	next()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_finished():
	next()

func next():
	await get_tree().create_timer(loop_cooldown).timeout
	play(pos)

func _init(sound = get_stream(), cooldown = 0.0, position = 0.0):
	set_stream(sound)
	loop_cooldown = 0.0
	pos = position
