extends CharacterBody2D

signal died

const SPEED = 250.0

const GRAVITY = 1500.0

const FLAP_STRENGTH = -500.0

var started = false

var alive = true

func _physics_process(delta: float) -> void:
    if not alive:
        return

    if Input.is_action_just_pressed("jump"):
        if not BgMusic.playing:
            BgMusic.play()
        velocity.y = FLAP_STRENGTH
        started = true
        $Sprite2D.frame = ($Sprite2D.frame + 1) % $Sprite2D.hframes

    if not started:
        return

    velocity.x = SPEED
    velocity.y += GRAVITY * delta
    move_and_slide()

    $Sprite2D.rotation = clampf(velocity.y / 1000.0, -0.5, 0.8)

    if get_slide_collision_count() > 0:
        die()

func die() -> void:
    alive = false
    velocity = Vector2.ZERO
    died.emit()