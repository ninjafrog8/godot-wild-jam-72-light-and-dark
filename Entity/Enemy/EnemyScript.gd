extends EntityObject
class_name EnemyEntity

@onready var nav = get_node("Navigation")

@onready var area : Area2D = get_node("Area")

var enemy_strength = 0.0

var can_attack = true
@export var DAMAGE : float = 10
var damage_multiplier := 1.0

#Attack cooldown in ticks (1/20s)
@export var ATTACK_COOLDOWN = 40.0

var death_size = 1.5

const attack_sound = preload("res://Art/Sound/Damage.wav")

const voice_sound = preload("res://Art/Sound/Voice.wav")
const voice2_sound = preload("res://Art/Sound/Voice2.wav")

var voice = null

var sound_player = null
var sound_player2 : AudioStreamPlayer2D = null
var sound_strength = null

var original_power = null

func _ready():
	super()

	var voice = [voice_sound, voice2_sound][randi_range(0,1)]
	var s = voice

	#var sound = LoopedAudio2D.new(s, ((10 - enemy_strength) * randf_range(1, 20.0)), -30)
	sound_strength = -20.0 + (enemy_strength * 4)
	sound_player = LoopedAudio2D.new(s, 1.0, sound_strength)
	var sound = sound_player
	sound.max_distance = 200.0
	sound.attenuation = 2.5
	sound.pitch_scale = randf_range(0.75, 1.25)
	sound.max_polyphony = 2.0
	sound.bus = "Game"

	sound_player2 = AudioStreamPlayer2D.new()
	sound_player2.max_distance = 400.0
	sound_player2.volume_db = sound_strength / 10.0
	sound_player2.attenuation = 0.8
	sound_player2.set_stream(voice)
	sound_player2.bus = "Game"

	sound_player2.max_polyphony = 1.0

	add_child(sound)
	add_child(sound_player2)

	sound.global_position = global_position
	sound.bus = "Game"

	original_power = power


func _process(delta):

	nav.target_position = get_parent().player.global_position

	super(delta)

	check_player()

func rotate_sprite():
	var target = math.bearing_from_points(Vector2.ZERO, _get_dir()) + 180.0
	var new_deg = Rotation_360.new(sprite.global_rotation_degrees ).lerp_to(target, 0.1)
	sprite.global_rotation_degrees = new_deg#lerp(sprite.global_rotation_degrees, new_deg, 0.1)

func if_sprite_exists():
	rotate_sprite()

func check_player():
	if can_attack:
		for b in area.get_overlapping_bodies():
			if b is PlayerEntity:
				attack_player(b)

func attack_player(player):
	const s = 1.0 / 20.0
	var d = DAMAGE * damage_multiplier
	player.damage(d)

	#0 = null
	#5 = 2.0
	#20
	#50 = 0.5

	if d > 0.0:
		var p = remap(d, 0, 50, 2, 0.5)

		player.play_sound(attack_sound, p * 0.8, p * 1.2)

	can_attack = false

	if get_tree() != null:
		await get_tree().create_timer(ATTACK_COOLDOWN * s, false).timeout
		can_attack = true

func _apply_effects(delta):
	damage_multiplier = 1.0
	super(delta)

func set_sprite(sprite_name, cords):
	get_sprite(sprite_name).frame_coords = cords

func get_sprite(sprite_name):
	return get_node("Sprite/" + sprite_name)

func _get_dir():
	var dir = nav.get_next_path_position() - global_position
	return dir

func kill(animate_death = true):
	if animate_death:
		var s = ShadowDeath.new(global_position, death_size, 0.5)
		s.setup(global_position, death_size, 0.5)
		add_to_root(s)
	var l = load("res://Visual Effects/LightPocket.tscn").instantiate()
	l.global_position = global_position
	add_to_root(l)

	super()


func damage(dmg):
	super(dmg)

	sound_player2.pitch_scale = randf_range(((2 - (power / original_power)) * 6), 15.0)
	sound_player2.play()
