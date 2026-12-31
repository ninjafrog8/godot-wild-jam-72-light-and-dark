extends AbstractSpell
class_name DashSpell


func _setup(player_ref):
	super(player_ref)
	cooldown = 20.0
	pitch_lower = 5.0
	pitch_higher = 6.0

	#TEXTURE = load("res://Art/icon.svg")
	#TEXTURE_SIZE = 0.1

func activate(dir):
	super(dir)

	owner.apply_effect(DefenseEffect.new(5.0, 1.0))
	owner.apply_effect(PushEffect.new(10.0, 0.15))
	owner.apply_impulse(dir * owner.SPEED * owner.DASH)
