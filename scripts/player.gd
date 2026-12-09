
extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var ray_cast_2d: RayCast2D = $RayCast2D

@export_group("Movement")
@export var speed: float = 800.0

@export_group("Jump")
@export var jump_velocity: float = -600.0
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@export_group("Gliding")
@export var glide_gravity_multiplier: float = 0.5
@export var glide_fall_speed: float = 500.0

# Init
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var climb: bool = false



func _physics_process(delta: float) -> void:

	# Handle climb
	climb = ray_cast_2d.is_colliding()

	# Gravity
	if not is_on_floor() and not climb:
		if velocity.y > 0 and Input.is_action_pressed("jump"):
			# Gliding
			velocity += get_gravity() * glide_gravity_multiplier * delta
			velocity.y = minf(velocity.y, glide_fall_speed)
		else:
			# Normal gravity
			velocity += get_gravity() * delta

	# Coyote time
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta

	# Jump buffering
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta

	# Handle jump
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	# Movement
	var dir = Input.get_axis("move_left", "move_right")

	# Flip character sprite
	if dir > 0:
		sprite_2d.flip_h = true
		ray_cast_2d.target_position = Vector2(50, 0)
	elif dir < 0:
		sprite_2d.flip_h = false
		ray_cast_2d.target_position = Vector2(-50, 0)

	# Horizontal movement
	if dir:
		if climb and not is_on_floor():
			velocity.y = -dir * speed
		else:
			velocity.x = dir * speed
	else:
		velocity.x = 0

	move_and_slide()
