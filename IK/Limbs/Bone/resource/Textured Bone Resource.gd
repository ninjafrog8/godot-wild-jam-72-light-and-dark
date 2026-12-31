extends SimpleBoneResource
class_name TexturedBoneResource

@export var textures : Array[FormatedTextureResource] = []


func format_node(c, parent):
	super(c, parent)

	for txt in textures:

		var s = Sprite2D.new()
		s.use_parent_material = true
		s.texture = txt.texture
		s.position = txt.offset
		s.scale = txt.scale
		s.rotation_degrees = txt.rotation
		s.modulate = txt.modulate

		c.add_child(s)

func return_collision_node():
	var c = super()
	c.visible = false
	return c
