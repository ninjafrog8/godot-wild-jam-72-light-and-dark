extends Node

const min_distance = 150.0

const sample_size = 15.0

func get_spawn_point_pos():
	var player_pos = get_parent().player.global_position

	var sorted = get_nodes_near_point(player_pos, get_children(), true)

	#var d2 = []
	#for s in sorted:
	#	d2.append(s.distance_to(player_pos))

	#for p in positions:


	#	for i in range(sample_size):
	#		if d < closest_distances[i]:
	#			closest_distances[i] = d
	#			closests[i] = p
	#			break

	var final = sorted.slice(0, sample_size)

	return furthest_from_others(final)

func get_nodes_near_point(pos, nodes_sorting, sort = false, min_d=min_distance, max_d=INF, return_nodes = false, ):
	var closests = []
	var nodes = []
	var closest_distances = []

	for n in nodes_sorting:
		var d = n.global_position.distance_to(pos)
		if d > min_d and d < max_d:
			closests.append(n.global_position)
			closest_distances.append(d)
			nodes.append(n)

	var output = closests
	if return_nodes:
		output = nodes

	if sort:


		var sorted = output.duplicate(false)

		sorted.sort_custom(func(a, b): return closest_distances[output.find(a)] < closest_distances[output.find(b)])
		output = sorted

	return output

func furthest_from_others(positions):
	#if len(positions) == 0:
	#	return null

	var enemy_positions = []
	for e in get_parent().enemies:
		enemy_positions.append(e.global_position)

	var totals = []

	for v in positions:
		var total_distance = 0.0
		for p in enemy_positions:
			total_distance += v.distance_to(p)
		totals.append(total_distance)

	var i = 0
	var furthest_distance = -INF
	var furthest = i
	for t in totals:
		if t > furthest_distance:
			furthest_distance = t
			furthest = i
		i += 1

	return positions[furthest]
