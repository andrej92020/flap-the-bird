extends CharacterBody2D

@export var speed = 800
var Start_pos = Vector2(100,400)
var flying : bool = false
var falling : bool = false
var target = position
var  i : int =0

func _input(event):
	# Use is_action_pressed to only accept single taps as input instead of mouse drags.
	if event.is_action_pressed(&"click"):
		target.y = get_global_mouse_position().y
		i = 1

func _physics_process(delta):
	if i == 1:
		velocity = Vector2(0, sign(target.y - position.y) * speed)
	if abs(target.y - position.y) > 10:
		move_and_slide()

func nomove():
	
	pass

func _ready():
	reset()
func reset():
	falling=false
	flying=false
	position=Start_pos
	set_rotation(0)
