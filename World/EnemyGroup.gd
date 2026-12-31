extends Node

@export_node_path("PlayerEntity") var player_path
@onready var player = get_node(player_path)

var difficulty = 1.0

var enemies_near_player = []
var difficulty_near_player = 0.0

var enemies : Array[EnemyEntity] = []
var enemy_strengths = []

var enemy_strength = 0.0

const near_distance = 200.0

var spider = load("res://Entity/Enemy/Scenes/SpiderScene.tscn")
var parasite = load("res://Entity/Enemy/Scenes/ParasiteScene.tscn")
var walker = load("res://Entity/Enemy/Scenes/WalkerScene.tscn")

const cooldown = 15.0

var time_passed = 0.0

func _ready():
	for c in get_children():
		if c is EnemyEntity:
			if c is WalkerEnemy:
				add_enemy(c, 7.5, false	)
			else:
				add_enemy(c, 1.0, false)
			#enemies.append(c)

	# Input.is_action_just_pressed("dash")
	#get_node("TutorialSpider").SPEED = 50

func _process(delta):
	difficulty = (player.magic_power * 2) - 1

	var subtract = 0
	for i in range(len(enemies)):
		if is_instance_valid(enemies[i - subtract]) == false:
			enemies.remove_at(i - subtract)
			enemy_strength -= enemy_strengths[i - subtract]
			enemy_strengths.remove_at(i - subtract)
			subtract += 1

	enemies_near_player = []
	difficulty_near_player = 0.0
	for e in enemies:
		var d = e.global_position.distance_to(player.global_position)
		if d < near_distance:
			difficulty_near_player += e.enemy_strength
			enemies_near_player.append(e)
		elif d < near_distance * 10:
			if len(e.effects) == 0:
				e.apply_effect(SimpleSpeedEffect.new(0.05, 1.5))
		elif d < near_distance * 10:
			if len(e.effects) == 0:
				e.apply_effect(SimpleSpeedEffect.new(0.05, 3.0))
		elif d > near_distance * 10:
			if len(e.effects) == 0:
				e.apply_effect(SimpleSpeedEffect.new(0.05, 10.0))

	player.nearby_difficulty = difficulty_near_player

	time_passed += delta * (1 - (len(enemies_near_player) / difficulty))

	if time_passed > cooldown:
		time_passed = 0.0

		var si = sin(Time.get_unix_time_from_system() / 60.0)

		var s = 1 + (si / 2)

		var difficulty_points = (difficulty - enemy_strength) *  s#len(enemies)

		#for i in range():

		while difficulty_points > 1.0:
			var v = get_node("Spawners").get_spawn_point_pos()

			var choices = [spider, parasite, walker]
			const cost = [1.0, 3.0, 7.5]


			if v != null:
				#Num between 0.5 - 1.5
				var pick = 0.5
				for i in range(5):
					if randf_range(1, 10) >= 7.5:
						pick *= 2
				pick = randf_range(pick / 2, pick)

				var points_expending = ((difficulty / 3) * pick) + 1

				var choice_index = -1
				for c in cost:
					if points_expending > c:
						choice_index += 1
					else:
						break

				choice_index = clamp(choice_index, 0, len(cost) - 1)

				var n = choices[choice_index].instantiate()
				n.global_position = v
				add_enemy(n, cost[choice_index])
				difficulty_points -= cost[choice_index]

func add_enemy(node, strength, add_childd=true):
	node.enemy_strength = strength
	enemy_strength += strength
	enemies.append(node)
	enemy_strengths.append(strength)
	if add_childd:
		add_child(node)
