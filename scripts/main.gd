extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var next_icicle_x = 900.0
var icicle_list = []
var score = 0
var best_score = 0
var game_over = false
var can_restart = false

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel
@onready var message_label = $UI/MessageLabel

func _ready() -> void:
	player.died.connect(_on_player_died)
	var snow = CPUParticles2D.new()
	snow.position = Vector2(576, 0)
	snow.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	snow.emission_rect_extents = Vector2(700, 1)
	snow.amount = 80
	snow.lifetime = 4.0
	snow.gravity = Vector2(-40, 140)
	snow.scale_amount_min = 2.0
	snow.scale_amount_max = 4.0
	$UI.add_child(snow)

func _process(delta: float) -> void:
	borders.position.x = player.position.x

	if player.started and not game_over:
		message_label.hide()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	icicle_list.append(icicles)

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)

func _on_player_died() -> void:
	game_over = true
	if score > best_score:
		best_score = score
	message_label.text = "cooked! score: %d | best: %d\npress space to try again" % [score, best_score]
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
