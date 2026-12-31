extends EntityObject
class_name PlayerEntity

const DASH = 0.2

@onready var light = get_node("Light")
@onready var cam = get_node("Camera")

@export var healing_tick := 0.1

const corruption_color = "682ca0"

var corruption_health = 100.0

var heartbeat_color = "0e0103"


#var recent_x = 0
#var recent_y = 0

#@onready var move_to = null

var ignore_move_input = false

const move_inputs = ["up", "right", "down", "left"]

@onready var spell_wheel = get_node("SpellSelect")

var magic_power = 1.0

var purpleness = 0.0

var nearby_difficulty = 0.0

var last_nearby_difficulty = 0.0

var time = 0.0

func _process(delta):
	time += delta

	if corruption_health <= 0.0:
		kill()

	super(delta)

	set_light()

	heal(delta)

	set_sprite()

	set_purple(purpleness)

	set_music(nearby_difficulty, last_nearby_difficulty)
	last_nearby_difficulty = nearby_difficulty

	heartbeat()

func heartbeat():

	var life = min(power, corruption_health)

	if life < 80.0:
		var strength_ratio = remap(life, 0.0, 80.0, 1.0, 0.0)

		var speed = remap(life, 0.0, 80.0, 8.0, 2.0)

		#var strength = remap()


		var r = 2
		var idk = heartbeat_color
		if corruption_health < power:
			idk = "070210"#"03000d"
			r = 1

		#var total = (100 - corruption_health) + (100 - power)

		#var color_ratio = remap((100 - corruption_health), 0.0, total, 0.0, 1.0)

		#var idk2 = Color.from_string(heartbeat_color, Color.WHITE).lerp(Color.from_string("03000d", Color.WHITE), color_ratio)

		var s = (sin(time * PI * speed * 1.5) + 1) * r#((strength_ratio + 1) * 1.5))
		var c = get_purple_from_lerp(s, Color.BLACK, Color.from_string(idk, Color.WHITE))
		get_node("Darkness").color = c

	#decide_move_to()

#func decide_move_to():
#	if Input.is_action_just_pressed("mouse_down"):
#		move_to = get_global_mouse_position()

func set_music(d, last_d):
	var new_d = lerp(last_d, d, 0.005)

	const max_difficulty = 10.0

	const m1_min = -30
	const m1_max = -20
	var diff1 = m1_max - m1_min

	const m2_min = -50
	const m2_max = -20
	var diff2 = m2_max - m2_min

	var ratio = clamp(d / max_difficulty, 0.0, 1.0)

	var r1 = diff1 * (1 - lerp(ratio, 1.0, 0.05))
	var r2 = diff2 * lerp(ratio, 0.0, 0.05)

	get_node("Music/Background").volume_db = m1_min + r1
	get_node("Music/Tension").volume_db = m2_min + r2

func set_sprite():
	var deg = math.bearing_from_points(Vector2.ZERO, linear_velocity)

	var final = Rotation_360.new(deg).closest_from_cycle(45.0)

	var frame = int(final / 45.0)

	get_node("Sprite").frame = clamp(frame, 0, 7)

func _ready():
	super()

	get_node("Anim").play("fire")

	#set_purple(0.0)

func setup():
	DAMPING = 10
	SPEED = 200

func heal(delta):
	var add = math._val_tick(healing_tick, delta)
	power = clamp(power + add, 0.0, 100.0)
	corruption_health = clamp(corruption_health + add, 0.0, 100.0)

func set_light():
	_light_size()

	#get_node("Modulate")
	light.energy = 1 - (purpleness * 0.85) #power / 100.0 #0.8 - (power / 120.0)

func set_purple(val):
	get_node("Background").color = get_purple_from_lerp(val, Color.DARK_SLATE_GRAY)

func get_purple_from_lerp(val, base = Color.WHITE, color2 = Color.from_string(corruption_color, base)):
	return base.lerp(color2, val)

func _light_size():
	const min_size = 0.2
	const max_size = 1.25
	light.texture_scale = remap(min(corruption_health, power), 0, 100, min_size, max_size)

func _get_dir():
	if spell_wheel.spell_wheel_on():
		ignore_move_input = true

	else:
		var l = move_inputs.duplicate()
		l.append_array(["dash"])
		for i in l:
			if Input.is_action_just_pressed(i):
		#if Input.is_anything_pressed():
				ignore_move_input = false

	var inp = spell_wheel.input_as_vector()

	if ignore_move_input:
		return Vector2.ZERO

	#if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
	#	inp = math.normalised_vector(inp)
	#	inp += math.normalised_vector(get_global_mouse_position() - global_position)

	return inp

	#if move_to != null:
	#	var diff = move_to - global_position
	#	if diff.length_squared() < 100:
	#		move_to = null
	#	else:
	#		return diff
	#return Vector2.ZERO

func movement(dir = _get_dir()):
	super(dir)

	abilities(dir)

func abilities(dir):
	if Input.is_action_just_pressed("dash"):
		var s = spell_wheel.get_spell_at(Vector2i.ZERO)
		if s is AbstractSpell:
			s._activate(dir)
			#s.activate((get_global_mouse_position() - global_position).normalized())

func damage(dmg):
	dmg = dmg * 2
	super(dmg)

	if dmg > 0:
		cam.shake(float(dmg))

func kill():
	light.enabled = false
	get_tree().paused = true
	await get_tree().create_timer(3).timeout
	get_tree().paused = false

	get_tree().reload_current_scene()

func dash_spell(dir):
	apply_impulse(dir * SPEED * DASH)

func local_mouse_dir():
	return get_local_mouse_position().normalized()

func add_spell(spell):
	magic_power += 0.9 * ((0.5 * spell.corruption) + 1)
	get_node("ShadowFire").scale = Vector2(1,1) * magic_power / 2
	if get_node("ShadowFire").scale.x > 2:
		get_node("ShadowFire").visible = true
	spell_wheel.add_spell(spell)

func _apply_effects(delta):
	purpleness = 0.0
	super(delta)

func play_sound(sound, pitch_lower=0.9, pitch_upper=1.1, pos=0.0):
	get_node("Music").play_sound(sound, pitch_lower, pitch_upper, pos)
