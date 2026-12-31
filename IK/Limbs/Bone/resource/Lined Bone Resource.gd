extends SimpleBoneResource
class_name LinedBoneResource

@export var line_color : Color = Color.RED

@export var line_width : float = 10.0

func format_node(c, parent):
	super(c, parent)

	var line = Line2D.new()
	line.default_color = line_color
	line.add_point(Vector2(0,0))
	line.add_point(Vector2(0,-bone_length))
	line.width = line_width
	line.use_parent_material = true

	c.add_child(line)

	#For resources to extend
	return line
