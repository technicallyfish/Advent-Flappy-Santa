extends Node

@export var pipe_scene : PackedScene
@export var present_scene : PackedScene

var game_running : bool
var game_over : bool
var scroll
var score
const SCROLL_SPEED : int = 4 # game mvoe faster/slower
var screen_size : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 100 # pipe generatrion
const PIPE_RANGE : int = 200

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_window().size
	ground_height = $ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game():
	#resest
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$score_label.text = "HAPPY CHILDREN: " + str(score)
	$game_over.hide()
	get_tree().call_group("pipes", "queue_free")
	get_tree().call_group("presents", "queue_free")
	pipes.clear()
	#gen pipes
	generate_pipes()
	$bird.reset()

func _input(event) -> void:
	if game_over == false:
		if event.is_action_pressed("flap"):
			if game_running == false:
				start_game()
			else:
				if $bird.flying:
					$bird.flap()
					check_top()
		if event.is_action_pressed("deliver") and game_running:
			deliver_present()

func deliver_present():
	var present = present_scene.instantiate()
	present.position = $bird.position
	add_child(present)

func start_game():
	game_running = true
	$bird.flying = true
	$bird.flap()
	# start pipe timer
	$pipe_timer.start()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta) -> void:
	if game_running:
		scroll += SCROLL_SPEED
		# reset
		if scroll >= screen_size.x:
			scroll = 0
		# move ground
		$ground.position.x = -scroll
		# move pieps
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED
	


func _on_pipe_timer_timeout() -> void:
	generate_pipes()
	
func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	#pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.position.y = (screen_size.y) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored():
	score += 1
	$score_label.text = "HAPPY CHILDREN: " + str(score)

func check_top():
	if $bird.position.y < 0:
		$bird.falling = true
		stop_game()

func stop_game():
	$pipe_timer.stop()
	$game_over.show()
	$bird.flying = false
	game_running = false
	game_over = true

func bird_hit():
	$bird.falling = true
	stop_game()

func _on_ground_hit() -> void:
	$bird.falling = false
	stop_game()


func _on_game_over_restart() -> void:
	new_game()
