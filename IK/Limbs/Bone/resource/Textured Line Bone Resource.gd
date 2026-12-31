extends LinedBoneResource
class_name TexturedLineBoneResource

@export var texture : Texture2D

#Otherwise stretch
@export var tile : bool = true



func format_node(c, parent):
	var line = super(c, parent)

	line.texture = texture
	line.texture_mode = 1 + (1 - int(tile))

	line.texture_repeat = [CanvasItem.TEXTURE_REPEAT_DISABLED, CanvasItem.TEXTURE_REPEAT_ENABLED][int(tile)]
