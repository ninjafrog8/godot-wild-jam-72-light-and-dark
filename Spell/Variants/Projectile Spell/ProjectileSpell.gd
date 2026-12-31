extends AbstractSpell
class_name ProjectileSpell

func _setup(p):
	pitch_lower = 3.5
	pitch_higher = 3.6
	super(p)

func create_projectile(projectile_type:GDScript, dir:Vector2, other_rotations:=[0.0],fallback_dir := Vector2.UP, add_player_speed := false) -> void:
	if dir == Vector2.ZERO:
		dir = fallback_dir

	#Divide by 20 for every tick
	var add_speed = 0.0
	if add_player_speed:
		var v = owner.linear_velocity / 20.0
		add_speed = v.length()

	var dirs = []
	for r in other_rotations:
		dirs.append(dir.rotated(deg_to_rad(r)))

	for d in dirs:#[dir, dir.rotated(deg_to_rad(180.0))]:
		var p = projectile_type.new(owner, d)

		owner.get_parent().add_child(p)
		p.global_position = owner.global_position

		if d == dir:
			p.min_speed += add_speed
