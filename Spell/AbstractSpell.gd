extends Resource
class_name AbstractSpell

var owner : PlayerEntity

var TEXTURE : Texture2D

var math = MathSuperclass.new()

var TEXTURE_SIZE := 1.0

var cooldown = 60.0

var can_play = true

var corruption = 0.0

var sound_effect = load("res://Art/Sound/Magic1.wav")
var pitch_lower = 0.9
var pitch_higher = 1.1

func _setup(player_ref):
	owner = player_ref

func _activate(dir):
	if can_play:
		if corruption > 0.0:
			owner.apply_effect(CorruptionEffect.new(corruption * 40.0, corruption))

		owner.play_sound(sound_effect, pitch_lower, pitch_higher, 1.71)

		can_play = false
		activate(dir)
		await owner.get_tree().create_timer(cooldown / 20.0).timeout
		can_play = true
	else:
		owner.play_sound(load("res://Art/Sound/No ammo.ogg"), 0.9, 1.1)


func activate(dir):
	pass
