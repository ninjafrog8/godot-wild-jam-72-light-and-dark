extends AbstractSpell
class_name SwordSpell

var sword = load("res://World/sword.tscn")

func _setup(player_ref):
	super(player_ref)
	TEXTURE = load("res://Art/Icons/sword_icon.png")
	TEXTURE_SIZE = 0.75
	corruption = 1.0

func activate(dir: Vector2):
	super(dir)

	var s = sword.instantiate()

	var a = rad_to_deg(dir.angle()) #- 90.0
	s.start = a

	owner.add_child(s)

	var s2 = sword.instantiate()

	var a2 = rad_to_deg(dir.angle()) #- 90.0
	s2.start = a2 - 180.0

	owner.add_child(s2)

	owner.apply_effect(PushEffect.new(20.0, 0.3))
	owner.apply_effect(DefenseEffect.new(20.0, 0.5))
