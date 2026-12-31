extends Node2D

@onready var player = get_parent()#.get_parent().get_node("Player")

var spells = [
	[null, null, null],
	[null, DashSpell.new(), null],
	[null, null, null]
]

var fallback_icon = load("res://Art/Icons/empty.png")
const fallback_size = 1.0

var sprites = []

const MAX_SPELL_DISTANCE = 30

var distance_multiplier = 0.0

const min_size = 1.25
const max_size = 2.0
const size_lerp = 0.2

var spell_count = 0

#const spell_inputs = ["left_spell", "right_spell", "up_spell", "down_spell"]
#const spell_inputs = ["left", "right", "up", "down"]

var last_spell_index = Vector2i.ZERO

var biggest_spell_pos = Vector2i(1, 1)

const move_inputs = ["up", "right", "down", "left"]
const move_input_vectors = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]

var sound_fail = load("res://Art/Sound/No ammo.ogg")

var activated_spell = null

#(was slightly after the jam, see new 'selected_spell_pos')
func new_chosen_spell():
	if Input.is_action_just_pressed("mouse_down") and activated_spell != null:
		activated_spell._activate(player.local_mouse_dir())
		#activated_spell = null


	#var nearest_mouse = get_spell_at(nearest_spell(player.local_mouse_dir()))

	if spell_wheel_just_released() and activated_spell == null:
		var pos = biggest_spell_pos

		var spell = get_spell_at(pos)
		#var spell = nearest_mouse

		if spell != null:
			activated_spell = spell
			#spell._activate(player.local_mouse_dir())

		else:
			player.play_sound(sound_fail)

	#if spell_wheel_on():
		#var sp = nearest_mouse
		#format_sprites(sp, 1.0, min_size)

func chosen_spell():
	if spell_wheel_just_released():
		var pos = biggest_spell_pos

		var spell = get_spell_at(pos)

		if spell != null:
			activated_spell = spell
			spell._activate(player.local_mouse_dir())

		else:
			player.play_sound(sound_fail)

# Called when the node enters the scene tree for the first time.
func _ready():
	for row in spells:
		for s in row:
			if s != null:
				s._setup(player)

	setup_sprites()

	#await get_tree().create_timer(3.0).timeout
	#swap(Vector2i.DOWN, Vector2i(1, 1))

func setup_sprites():
	for c in get_children():
		remove_child(c)

	sprites = []
	for y in range(-1, 2):
		var row = []
		for x in range(-1, 2):
			var s = Sprite2D.new()
			add_child(s)

			var spell = get_spell_at(Vector2i(x, y))


			var t = fallback_icon
			#var t = null
			s.scale = Vector2(min_size, min_size) * fallback_size

			if spell != null:
				s.scale = Vector2(min_size, min_size) * spell.TEXTURE_SIZE
				if spell.corruption > 0.0:
					s.material = load("res://Visual Effects/Outline Material.tres").duplicate()

				t = spell.TEXTURE
	#spell.TEXTURE if spell and spell.TEXTURE else fallback_icon
			s.texture = t

			row.append(s)
		sprites.append(row)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if get_tree().paused:
		return

	global_position = player.global_position

	#var spell_index = player.spell_index()
	var selected_pos = null #+ Vector2i(1,1)#choose_spell(player.local_mouse_dir())

	var wheel_on = (spell_wheel_on() and activated_spell == null)


	var size_target = 0.0
	var t = 0.0
	if wheel_on:
		selected_pos = selected_spell_pos()
		t = 1.0
		size_target = min_size
	distance_multiplier = lerp(distance_multiplier, t, 0.2)

	format_sprites(selected_pos, distance_multiplier, size_target)

	chosen_spell()
	if spell_wheel_just_released():
		activated_spell = null

	last_spell_index = selected_pos

func format_sprites(selected_pos, d, unselected_size):
	var biggest_size = -INF

	var sined_time = (sin(Time.get_unix_time_from_system() * PI) / 2.0) + 1.0

	for y in range(-1, 2):
		for x in range(-1, 2):
			var s = sprites[y + 1][x + 1]

			var pos = Vector2i(x,y) #+ Vector2i(1,1)
			#_format_sprite(s, x, y, Vector2i(x,y) + Vector2i(1,1) == index, wheel_on)
			_position_sprite(s, x, y, d)

			var sp = get_spell_at(pos)

			if sp != null:
				var gray = [Color.WHITE.lerp(Color.BLACK, 0.9), Color.WHITE][int(sp.can_play)]

				s.modulate = gray #

				if sp.corruption > 0.0:
					var c = player.get_purple_from_lerp((sp.corruption * 0.5) * sined_time, Color.TRANSPARENT)
					glint(c, s)

			var size = _resize_sprite(s, sp, pos == selected_pos, unselected_size)

			if size > biggest_size:
				biggest_size = size
				biggest_spell_pos = pos

func _position_sprite(node, x, y, d):

	node.position = Vector2(x, y).normalized() * MAX_SPELL_DISTANCE * d

func _resize_sprite(node, spell, selected, unselected_size):
	var target = unselected_size

	if selected:
		target = max_size

	var ts = spell.TEXTURE_SIZE if spell != null else fallback_size

	var current =  node.scale.x / ts

	var n = lerp(current, target, size_lerp)

	node.scale = Vector2(n, n) * ts

	return n

#func choose_spell(dir):
#	return player.spell_index()

func get_spell_at(pos):
	var c = pos + Vector2i(1,1)#spell_index()

	return spells[c.y][c.x]

func set_spell_at(pos, new_spell):
	spells[pos.y + 1][pos.x + 1] = new_spell

func selected_spell_pos(normalised = false):
	#var v = _input_as_vector(true)
	var v = input_as_vector()
	if normalised == true:
		return player.math.normalised_vector(v)
	return v

#(was slightly after the jam)
func new_selected_spell_pos(normalised = false):
	return nearest_spell(player.local_mouse_dir())

func selected_spell():
	return get_spell_at(selected_spell_pos(false))

#func selected_spell():
#	return get_spell_at(nearest_spell(player.local_mouse_dir()))

func input_as_vector():
	var v = Vector2i(0, 0)

	for i in range(4):
		if Input.is_action_pressed(move_inputs[i]):
			v += Vector2i(move_input_vectors[i])
	return v

func spell_wheel_on():
	return Input.is_action_pressed("mouse_down")

func spell_wheel_just_released():
	return Input.is_action_just_released("mouse_down")

func swap(pos1, pos2):
	var buffer = get_spell_at(pos1)
	set_spell_at(pos1, get_spell_at(pos2))
	set_spell_at(pos2, buffer)

	setup_sprites()

func add_spell(spell):
	spell_count += 1

	var pos = available_slot()
	if pos != null:
		set_spell_at(pos, spell)
		spell._setup(player)
		setup_sprites()

func available_slot():
	for x in range(-1, 2):
		for y in range(-1, 2):
			var v = Vector2i(x,y)
			if get_spell_at(v) == null:
				return v
	return null


func glint(color, sprite, ticks=null):
	set_shader_properties(color, 100, true, sprite, ticks)

func set_shader_properties(color, width, inside, sprite, ticks=null):
	var values = [color, width, inside]
	_set_shader_properties(values, sprite, ticks)

func _set_shader_properties(array, sprite, ticks = null):
	if sprite != null:
		const properties = ["color", "width", "inside"]
		var old_properties = []

		for i in range(3):
			var val = array[i]
			if val != null:
				var path = "shader_parameter/" + properties[i]
				old_properties.append(sprite.material.get(path))
				sprite.material.set(path, val)
			else:
				old_properties.append(null)

func nearest_spell(local_target, exception=null):
	var pos = null
	var lowest_distance = INF

	#var v = []
	for y in range(-1, 2):
		#var row = []
		for x in range(-1, 2):
			var v = Vector2i(x,y)
			if v != exception:
				var d = local_target.distance_to(v)
				if d < lowest_distance:
					lowest_distance = d
					pos = v
			#row.append()
		#v.append(row)
	return pos

		#if ticks != null:
		#	if shader_layers == 0:
		#		original_shader_values = old_properties
		#		shader_layers += 1
		#	await get_tree().create_timer(ticks / 20.0, false).timeout
		#	_set_shader_properties(original_shader_values)
		#	shader_layers -= 1

#func get_shader_properties():
#	const names = ["color", "width", "inside"]
#	var properties = []
#	for i in range(3):
#		var path = "shader_parameter/" + names[i]
#		properties.append(sprite.material.get(path))
#	return properties
