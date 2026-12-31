extends Control

@export_node_path("Node2D") var spell_wheel_path

@onready var spell_wheel = get_node(spell_wheel_path)

var paused = true

var spell_dragging = null

@onready var music = get_node("Sound/Control/HBoxContainer/VBoxContainer/Music")
@onready var game = get_node("Sound/Control/HBoxContainer/VBoxContainer2/Game")
@onready var master = get_node("Sound/Control/HBoxContainer/VBoxContainer3/Master")

@onready var pause_indicator = get_parent().get_node("Pause")

@onready var tutorial = load("res://Art/Tutorial/help.tscn")
@onready var anim = load("res://World/animation.tscn")

var tutorial_scene = null
var anim_scene = null

@onready var score_card = get_parent().get_node("Pause/Label3")
@onready var spell_card = get_parent().get_node("Pause/Label")

@onready var last_spell_count = spell_wheel.spell_count

var time_passed = 0.0

var first_tutorial = true

var anim_done = false

# Called when the node enters the scene tree for the first time.
func _ready():
	add_anim()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	spell_card.text = "Spells found: " + str(spell_wheel.spell_count) + "/8"


	if anim_done == false:
		if is_instance_valid(anim_scene) == false:
			add_tutorial()
			anim_done = true


	if paused:
		var s = spell_wheel
		var sp = null

		if s.player.get_local_mouse_position().length() < s.MAX_SPELL_DISTANCE * 1.5:
			sp = choose_spell(s.player.local_mouse_dir())

		if Input.is_action_just_pressed("mouse_down"):
			spell_dragging = sp

		s.format_sprites(sp, 1.0, s.min_size)

		if Input.is_action_just_released("mouse_down"):
			if sp != null and spell_dragging != null and sp != spell_dragging:
				s.swap(spell_dragging, sp)
			spell_dragging = null
	else:
		time_passed += delta
		score_card.text = "Time Survived: " + str(roundf(time_passed))

	self.visible = (paused)

	pause_indicator.visible = not(paused)

	get_tree().paused = (paused)

	if is_instance_valid(tutorial_scene) == false and first_tutorial and anim_done:
		first_tutorial = false
		paused = false

	if Input.is_action_just_pressed("pause") and anim_done and is_instance_valid(tutorial_scene) == false:
		paused = not(paused)

	const min_vol = -20
	const max_vol = 10

	var f = func(v): return remap(v, 0, 100, min_vol, max_vol)

	var sliders = [master, music, game]

	for i in range(0, 3):
		var amplify = AudioServer.get_bus_effect(i, 0)

		var v = sliders[i].value
		if sliders[i].value == 0:
			v = -100

		amplify.volume_db = f.call(v)

func choose_spell(target, exception=spell_dragging):
	var pos = null
	var lowest_distance = INF

	#var v = []
	for y in range(-1, 2):
		#var row = []
		for x in range(-1, 2):
			var v = Vector2i(x,y)
			if v != exception:
				var d = target.distance_to(v)
				if d < lowest_distance:
					lowest_distance = d
					pos = v
			#row.append()
		#v.append(row)
	return pos


func _on_button_pressed():
	add_tutorial()

func add_tutorial():
	tutorial_scene = tutorial.instantiate()
	add_child(tutorial_scene)
	tutorial_scene.z_index = 10
	pass # Replace with function body.

func add_anim():
	anim_scene = anim.instantiate()
	add_child(anim_scene)
	anim_scene.z_index = 11
	pass # Replace with function body.
