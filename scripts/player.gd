extends CharacterBody2D

@onready var sprite_2d: Sprite2D = $Sprite2D #sprite
@onready var ray_cast_2d: RayCast2D = $RayCast2D #climb detection

@export_group("Movement")
@export var speed: float = 300.0
@export var acceleration: float = 1000.0 #for accelerating
@export var friction: float = 1200.0 #for stopping

@export_group("Jump")
@export var jump_velocity: float = -400.0 
@export var air_friction: float = 500.0
@export var gravity: float = 1200.0 #TO-DO: adjust to find correct jump speed
@export var coyote_time: float = 0.12
@export var jump_buffer_time: float = 0.12

@export_group("Gliding")
@export var glide_gravity_multiplier: float = 0.25
@export var glide_fall_speed: float = 100.0

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

var climb: bool = false

func _physics_process(delta): #delta to keep constistence regardless of framerate
	# Handle climb
	climb = ray_cast_2d.is_colliding()
	
	
	# Gravity
	if not is_on_floor() and not climb:
		if velocity.y > 0 and Input.is_action_pressed("jump"):
			# Gliding
			velocity.y += gravity * glide_gravity_multiplier * delta
			velocity.y = minf(velocity.y, glide_fall_speed)
		else:
			# Normal gravity
			velocity.y += gravity * delta


	#Handle jump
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
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		
	if jump_buffer_timer > 0 and coyote_timer > 0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
	
	
	# Movement
	# Get input direction
	var dir = Input.get_axis("move_left", "move_right")
	
	# Flip character sprite
	if dir > 0:
		sprite_2d.flip_h = true
		ray_cast_2d.target_position = Vector2(50,0)
	elif dir < 0:
		sprite_2d.flip_h = false
		ray_cast_2d.target_position = Vector2(-50,0)
	
	if dir:
		if climb:
			velocity.y = move_toward(velocity.y, -dir * speed, acceleration * delta)
		else:
			velocity.x = move_toward(velocity.x, dir * speed, acceleration * delta)
	else:
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0, friction * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, air_friction * delta)
	

	move_and_slide()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
#	pass
