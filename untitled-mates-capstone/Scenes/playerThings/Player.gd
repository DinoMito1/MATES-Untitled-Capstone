extends CharacterBody2D


const SPEED : float = 575.0
const JUMP_VELOCITY : float = -1050.0
var time_since_floor_touch : float = 0.0 #used for coyote time (lets you jump for a moment after falling off an edge)
var can_jump : bool = false
var maxFallSpeed = 2000 # you should still be able to go faster than 2000 units down if something pushes you like wind or an explosion

enum states {
	idle,
	walking,
	jumping,
	dashing,
	falling,
	hurt,
	basicAttack,
	rangedAttack
}
var playerState : states

@export var XexternalForce : float = 0 #externalForce is for wind and stuff pushing the player
@export var YexternalForce : float = 0

func _ready() -> void:
	playerState = states.idle
	
	if $"../../camLimits/leftCamLimit":
		$"../Camera2D".limit_left = $"../../camLimits/leftCamLimit".position.x
		$"../Camera2D".limit_right = $"../../camLimits/rightCamLimit".position.x
		$"../Camera2D".limit_top = $"../../camLimits/upCamLimit".position.y
		$"../Camera2D".limit_bottom = $"../../camLimits/downCamLimit".position.y

func _physics_process(delta: float) -> void:
	if Global.camLocked == false:
		$"../Camera2D".position.x = self.position.x + (get_local_mouse_position().x * Global.cameraMouseInfluence) + Global.playerDirection * 45
		$"../Camera2D".position.y = self.position.y + (get_local_mouse_position().y * Global.cameraMouseInfluence) - 20
	else: # if camera is locked
		$"../Camera2D".global_position = Global.lockedCameraPos + (get_local_mouse_position() * Global.cameraMouseInfluence)
		#need to make the camera still be able to move down slightly when at limit
	
	if Global.playerDirection != $CollisionShape2D.scale.x:
		$CollisionShape2D.scale.x = Global.playerDirection #after anim
		#play turn around anim. should be quick maybe like 4 frames or so. anims will prbably be 12 fps
		
		
	if not is_on_floor():
		velocity += get_gravity() * delta
		time_since_floor_touch += delta
	else:
		time_since_floor_touch = 0
		can_jump = true
	if velocity.y > maxFallSpeed: # terminal velocity
		velocity.y = maxFallSpeed	
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and time_since_floor_touch < .18 and can_jump == true: # time_since_floor_touch is how many seconds the player can falling and still be able to jump
		velocity.y = JUMP_VELOCITY
		can_jump = false

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		Global.playerDirection = direction
		velocity.x = move_toward(velocity.x, direction * SPEED, SPEED/(1*Global.groundSlipperyness))
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED/(1*Global.groundSlipperyness))
	
	#bunch of stuff for wind boxes
	if XexternalForce != 0:
		velocity.x += XexternalForce # used for stuff like wind

	if YexternalForce < 0:
		velocity.y = move_toward(velocity.y, YexternalForce, YexternalForce/-5)
	if YexternalForce > 0:
		velocity.y += YexternalForce
		
	print(velocity.y)
	move_and_slide()
	
