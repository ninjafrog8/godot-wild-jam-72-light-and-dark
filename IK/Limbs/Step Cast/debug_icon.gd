extends Sprite2D
class_name debug_icon

@export var size := 1.0
@export var colour := Color.PURPLE
@export var debug_name = ""

@export_group("Not implemented")
@export var is_arrow : bool
@export var is_line : bool
@export var is_angle_circle : bool

var icon = load("res://Art/fire_icon.png")

var label = Label.new()

func _ready():
	self.modulate = colour
	self.scale = Vector2(1.0, 1.0) * size
	self.texture = icon

	self.add_child(label)
	label.scale = Vector2(0.5, 0.5) * size
	label.position.y -= (texture.get_height() * size) / 0.8
	label.text = debug_name

func _init(name="debug", debug_color=Color.PURPLE):
	debug_name = name
	colour = debug_color
