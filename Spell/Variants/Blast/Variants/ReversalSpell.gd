extends BlastSpell
class_name ReversalSpell

func _setup(p):
	super(p)
	radius = INF
	TEXTURE = load("res://Art/Icons/magnet_icon.png")
	TEXTURE_SIZE = 1.0
	corruption = 0.5

func per_entity(e):
	e.apply_effect(SimpleSpeedEffect.new(50.0, -1.0))
	#e.apply_effect(SimpleSpeedEffect.new(45.0, -0.3))
