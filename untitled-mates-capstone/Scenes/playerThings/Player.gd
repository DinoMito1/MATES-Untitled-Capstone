extends CharacterBody2D


const SPEED : float = 575.0
const JUMP_VELOCITY : float = -1050.0
var time_since_floor_touch : float = 0.0 #used for coyote time (lets you jump for a moment after falling off an edge)
var can_jump : bool = false
var maxFallSpeed = 2000 # you should still be able to go faster than 2000 units down if something pushes you like wind or an explosion
var attack1cooldown : float = 0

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
@export var baseDamage : int = 10

@onready var baseSprite = preload("res://Sprites and Assets/2D/Characters/Player/SketchTurnaround.png")

func _ready() -> void:
	playerState = states.idle
	$CollisionShape2D/SketchHead.texture = baseSprite
	$CollisionShape2D/SketchHead.frame=7
	$CollisionShape2D/SketchBody.texture = baseSprite
	$CollisionShape2D/SketchBody.frame=3
	$Attack1Area.hide()
	$Attack1Area.monitorable = false
	$Attack1Area.monitoring = false
	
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
	#print(get_last_slide_collision() )
	if Global.playerDirection != $CollisionShape2D.scale.x:
		$CollisionShape2D.scale.x = Global.playerDirection
		if (playerState == states.idle or playerState == states.walking or playerState == states.falling) and ($PlayerAnimationPlayer.is_playing() == false or $PlayerAnimationPlayer.current_animation == "Sketch_turnaround") :
			$PlayerAnimationPlayer.stop(true)
			#print('turn')
			$PlayerAnimationPlayer.play("Sketch_turnaround")
		pass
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
	
	if Input.is_action_just_pressed("attack") and attack1cooldown <= 0:
		#print('attack')
		#playerState = states.basicAttack
		$Attack1Area.look_at(get_global_mouse_position())
		$AttackAnimationPlayer.play("Attack1")
		attack1cooldown = 0.3
		#set playerstate back to idle after animation is over
		
		
		
	
	#bunch of stuff for wind boxes
	if XexternalForce != 0:
		velocity.x += XexternalForce # used for stuff like wind

	if YexternalForce < 0:
		velocity.y = move_toward(velocity.y, YexternalForce, YexternalForce/-5)
	if YexternalForce > 0:
		velocity.y += YexternalForce
	
		#decrease all cooldown stuff
	attack1cooldown -= delta
	
	move_and_slide()
	

func _on_attack_1_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.get("isEnemy")==true:
		body.incomingDamage = baseDamage
		#print(body.health)
		
