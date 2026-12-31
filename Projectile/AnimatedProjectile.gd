extends InstancedProjectile
class_name AnimatedProjectile

var anim_node = null

var death_anim_speed = 1.0
var firing_anim_speed = 1.0

func instance_scene():
	super()
	anim_node = get_node("Animations")

	anim_node.play("firing", -1, firing_anim_speed)

func destroy():
	anim_node.play("death", -1, death_anim_speed)

	await anim_node.animation_finished
	super()
