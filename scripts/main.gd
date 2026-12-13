extends Node

@export var pipe_scene : PackedScene

var the_pipe: int=0
var game_run : bool
var game_over : bool
var scroll
var score
var Scroll_speed:float=3
var screen_size : Vector2i
var ground_height : int
var pipes : Array
var Pipe_delay:int=100
const Pipe_range:int=200

var flap

func _ready():
	screen_size = get_window().size
	ground_height = $ground.get_node("Sprite2D").texture.get_height()
	new_game()
	flap = $bird.flap()
	load_data()

func new_game():
	game_run = false
	game_over = false
	score = 0
	scroll=0
	load_data()
	$ScoreLabel.text = "SCORE: "+ str(score)+"\n"+"HIGH SCORE: "+str(high_score)+"\n"+"press left mouse button to start"+"\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n"+"GOAL: GET TO 15 HIGH SCORE"
	$GameOver.hide()
	get_tree().call_group("pipes","queue_free")
	pipes.clear()
	generate_pipes()
	$bird.reset()
	Scroll_speed=3
	Pipe_delay=100
	if (high_score>=15):
		stop_game()

func _input(event):
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_run == false:
					start_game()
				else:
					if $bird.flying:
						$bird.flap()
						check_top()
	if Input.is_action_pressed("score0"):
		high_score=0
		save()

func start_game():
	game_run = true
	$bird.flying=true
	flap
	##$bird.flap()
	$PipeTimer.start()

func _process(delta):
	if game_run:
		scroll += Scroll_speed
		if scroll>=screen_size.x:
			scroll =0
		$ground.position.x=-scroll
		for pipe in pipes:
			pipe.position.x -= Scroll_speed


func _on_pipe_timer_timeout() -> void:
	generate_pipes()
	
func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + Pipe_delay
	pipe.position.y = (screen_size.y-ground_height)/2 + randi_range(-Pipe_range,Pipe_range)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)
	var the_pipe = the_pipe+1
	
func scored():
	score += 1
	$ScoreLabel.text = "SCORE: "+ str(score)+"\n"+"HIGH SCORE: "+str(high_score)
	if (score/6==1):
		Scroll_speed=Scroll_speed-0.5
		Pipe_delay=Pipe_delay-25
	else:
		Scroll_speed=Scroll_speed+1
		Pipe_delay=Pipe_delay+20
	

func check_top():
	if $bird.position.y<0:
		$bird.falling = true
		stop_game()
		
func stop_game():
	$PipeTimer.stop()
	$GameOver.show()
	$bird.flying = false
	game_run = false
	game_over = true
	if (score>high_score):
		high_score=score
		save()

func bird_hit():
	$bird.falling=true
	stop_game()


func _on_ground_hit() -> void:
	$bird.falling = false
	stop_game()


func _on_game_over_restart() -> void:
	new_game()

##------------------new additions-------------------
var high_score = 0
var save_path = "user://variable.save"

func save():
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	file.store_var(high_score)

func load_data():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		high_score= file.get_var(high_score)
	else:
		print("you messed up")
		high_score= 0
