extends Area2D
class_name Page

#var spell = FireSpell.new()

@export var spell : AbstractSpell

# Called when the node enters the scene tree for the first time.
func _ready():
	get_node("Fire").play("FIRE")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

#func _init(page_spell: AbstractSpell = AbstractSpell.new()):
#	spell = page_spell

func destroy():
	queue_free()

func _on_body_entered(body):
	if body is PlayerEntity:
		if spell != null:
			body.add_spell(spell)
		destroy()
