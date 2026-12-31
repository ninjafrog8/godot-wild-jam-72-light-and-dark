extends BlastSpell
class_name VoidSwallow

func _setup(p):
	super(p)
	radius = 150.0
	TEXTURE = load("res://Art/Icons/void_icon.png")
	TEXTURE_SIZE = 1.0
	corruption = 0.9

func _get_entities(pos, spawner, _r = false, _n = ""):
	var c = []
	for ch in spawner.get_parent().enemies:
		if ch.power <= 50.0:
			c.append(ch)

	var e = super(pos, spawner, true, c)
	if len(e) > 0:
		return [e[0]]
	return []

func per_entity(e):
	var v = VoidEffect.new(50.0)
	v.original = true
	e.apply_effect(v)
	#e.damage(50.0)
	#e.apply_effect(FreezeEffect.new(50.0, 1.0))
