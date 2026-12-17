
extends Node

@export var pipe_scene : PackedScene

var game_running : bool
var game_over : bool
var scroll : float
var score : int
const SCROLL_SPEED : int = 4
var screen_size : Vector2
var ground_height : int
var pipes : Array = []

const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 200

func _ready():
	screen_size = get_viewport().get_visible_rect().size
	ground_height = 100
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0

	for pipe in pipes:
		pipe.queue_free()

	pipes.clear()

	$Bird.reset()
	generate_pipe()

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if game_over:
				new_game()
			elif not game_running:
				start_game()
			else:
				$Bird.flap()

func start_game():
	game_running = true
	$Bird.flying = true
	$Bird.flap()
	$Timer.start()

func _process(delta: float) -> void:
	if game_running:
		scroll += SCROLL_SPEED

		if scroll >= screen_size.x:
			scroll = 0

		$ground.position.x = -scroll

		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED

func _on_timer_timeout() -> void:
	if game_running:
		generate_pipe()

func generate_pipe():
	if pipe_scene == null:
		return

	var pipe = pipe_scene.instantiate()

	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)

	pipe.hit.connect(bird_hit)

	add_child(pipe)
	pipes.append(pipe)

func bird_hit():
	game_running = false
	game_over = true
	$Timer.stop()
	$Bird.flying = false
	$Bird.falling = true
