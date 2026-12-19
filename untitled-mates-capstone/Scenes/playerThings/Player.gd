extends CharacterBody2D


const SPEED : float = 575.0
const JUMP_VELOCITY : float = -1050.0
var time_since_floor_touch : float = 0.0 #used for coyote time (lets you jump for a moment after falling off an edge)
var can_jump : bool = false
var canDash : bool = true
var maxFallSpeed = 1500 # you should still be able to go faster than 2000 units down if something pushes you like wind or an explosion
var jumpTime = 0
var dashTime : float = 0
var attack1cooldown : float = 0
var dashCooldown : float = .5
var dashDirectionX: int = 0
var dashDirectionY: int = 0
var airDashCount : int = 0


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

var playerState : states = states.idle
var camera : Node2D



@export var XexternalForce : float = 0 #externalForce is for wind and stuff pushing the player
@export var YexternalForce : float = 0
@export var baseDamage : int = 10

@onready var baseSprite = preload("res://Sprites and Assets/2D/Characters/Player/SketchTurnaround.png")

func _ready() -> void:
	$CollisionShape2D/SketchHead.texture = baseSprite
	$CollisionShape2D/SketchHead.frame=5
	$CollisionShape2D/SketchBody.texture = baseSprite
	$CollisionShape2D/SketchBody.frame=2
	$Attack1Area.hide()
	$Attack1Area.monitorable = false
	$Attack1Area.monitoring = false
	
	camera = $"../Camera2D"
	
	if $"../../camLimits/leftCamLimit":
		camera.limit_left = $"../../camLimits/leftCamLimit".position.x
		camera.limit_right = $"../../camLimits/rightCamLimit".position.x
		camera.limit_top = $"../../camLimits/upCamLimit".position.y
		camera.limit_bottom = $"../../camLimits/downCamLimit".position.y

	if OS.is_debug_build():
		$CurrentStateLabel.show()
	else:
		$CurrentStateLabel.hide()
		
func _physics_process(delta: float) -> void:
	if Global.camLocked == false:
		camera.position.x = self.position.x + (get_local_mouse_position().x * Global.cameraMouseInfluence) + Global.playerDirection * 45
		camera.position.y = self.position.y + (get_local_mouse_position().y * Global.cameraMouseInfluence) - 25
	else: # if camera is locked
		camera.global_position = Global.lockedCameraPos + (get_local_mouse_position() * Global.cameraMouseInfluence)

	if not is_on_floor():
		velocity += get_gravity() * delta
		time_since_floor_touch += delta
	else:
		time_since_floor_touch = 0
		jumpTime = 0
		can_jump = true
		airDashCount = 0
		
	if velocity.y > maxFallSpeed: # terminal velocity
		velocity.y = maxFallSpeed	



	#state stuff
	if playerState == states.idle:
		#turnaround anim
		attemptTurnaround()
		
		var direction := Input.get_axis("move_left", "move_right")
		if direction:
			playerState = states.walking
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED/(1*Global.groundSlipperyness))

		if Input.is_action_just_pressed("jump") and time_since_floor_touch < .18 and can_jump == true: # time_since_floor_touch is how many seconds the player can falling and still be able to jump	
			velocity.y = -450
			playerState = states.jumping
			
		if velocity.y > 0:
			playerState = states.falling
				
		if Input.is_action_just_pressed("dash") and dashCooldown <= 0 and canDash == true and airDashCount < Global.maxAirDashes:
			airDashCount += 1
			dashDirectionX = Input.get_axis("move_left", "move_right")
			dashDirectionY = Input.get_axis("move_up", "move_down")
			playerState = states.dashing
			
		if Input.is_action_just_pressed("attack") and attack1cooldown <= 0:
			playerState = states.basicAttack



	elif playerState == states.jumping:
		if not Input.is_action_pressed("jump"):
			if jumpTime < .3:
				velocity.y =-450
			jumpTime = 128 # random big number so you cant continue jumping if you let go of the jump button
		elif jumpTime < .15:
			velocity.y = -50000 * delta
			
		var direction := Input.get_axis("move_left", "move_right")
		if direction:
			Global.playerDirection = direction
			velocity.x = move_toward(velocity.x, direction * SPEED, SPEED/(1*Global.groundSlipperyness))
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED/(1*Global.groundSlipperyness))
			
		jumpTime += delta
		if velocity.y >= 0:
			playerState = states.falling
			
		if Input.is_action_just_pressed("dash") and dashCooldown <= 0 and canDash == true and airDashCount < Global.maxAirDashes:
			airDashCount += 1
			dashDirectionX = Input.get_axis("move_left", "move_right")
			dashDirectionY = Input.get_axis("move_up", "move_down")
			playerState = states.dashing
			
		if Input.is_action_just_pressed("attack") and attack1cooldown <= 0:
			playerState = states.basicAttack
				
		attemptTurnaround()



	elif playerState == states.walking:
		attemptTurnaround()
		
		var direction := Input.get_axis("move_left", "move_right")
		if direction:
			Global.playerDirection = direction
			velocity.x = move_toward(velocity.x, direction * SPEED, SPEED/(1*Global.groundSlipperyness))
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED/(1*Global.groundSlipperyness))
		if velocity.x == 0:
			playerState = states.idle
			
		if Input.is_action_just_pressed("jump") and time_since_floor_touch < .18 and can_jump == true: # time_since_floor_touch is how many seconds the player can falling and still be able to jump
			velocity.y = -450
			playerState = states.jumping
				
			if velocity.y > 0:
				playerState = states.falling
				
		if velocity.y > 0:
			playerState = states.falling
			
		if Input.is_action_just_pressed("dash") and dashCooldown <= 0 and canDash == true and airDashCount < Global.maxAirDashes:
			airDashCount += 1
			dashDirectionX = Input.get_axis("move_left", "move_right")
			dashDirectionY = Input.get_axis("move_up", "move_down")
			playerState = states.dashing
			
		if Input.is_action_just_pressed("attack") and attack1cooldown <= 0:
			playerState = states.basicAttack
		
	elif playerState == states.dashing:
		
		dashCooldown = 0.05
		dashTime += delta
		if dashTime < .05:
			velocity.x = 0
			velocity.y = 0
		elif dashTime < 0.23:
			print(str(dashDirectionX) + ", " + str(dashDirectionY) )
			if dashDirectionX != 0 and dashDirectionY != 0: # both directions pressed
				velocity.x = dashDirectionX*1500*0.71
				velocity.y = dashDirectionY*1500*0.71
			elif dashDirectionX != 0 or dashDirectionY != 0: #only one direction pressed
				velocity.x = dashDirectionX*1500
				velocity.y = dashDirectionY*1500
			else: #if no direction is pressed dash is pressed just dash forwards
				velocity.x = Global.playerDirection * 1500
				velocity.y = 0
		else:  # when dash ends
			dashTime = 0
			velocity.x = 0
			velocity.y = 0
			playerState = states.idle



	elif playerState == states.falling:
		attemptTurnaround()
		
		var direction := Input.get_axis("move_left", "move_right")
		if direction:
			Global.playerDirection = direction
			velocity.x = move_toward(velocity.x, direction * SPEED, SPEED/(1*Global.groundSlipperyness))
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED/(1*Global.groundSlipperyness))
		
		if Input.is_action_just_pressed("dash") and dashCooldown <= 0 and canDash == true and airDashCount < Global.maxAirDashes:
			airDashCount += 1
			dashDirectionX = Input.get_axis("move_left", "move_right")
			dashDirectionY = Input.get_axis("move_up", "move_down")
			playerState = states.dashing
			
		if is_on_floor():
			playerState = states.idle
		if Input.is_action_just_pressed("attack") and attack1cooldown <= 0:
			playerState = states.basicAttack



	elif playerState == states.hurt:
		pass



	elif playerState == states.basicAttack:
		#print('attack')
		#playerState = states.basicAttack
		$Attack1Area.look_at(get_global_mouse_position())
		$AttackAnimationPlayer.play("Attack1")
		attack1cooldown = 0.3
		playerState = states.idle
		#set playerstate back to idle after animation is over



	elif playerState == states.rangedAttack:
		pass




	
	#bunch of stuff for wind boxes
	if XexternalForce != 0 and playerState != states.dashing:
		velocity.x += XexternalForce # used for stuff like wind

	if YexternalForce < 0 and playerState != states.dashing:
		velocity.y = move_toward(velocity.y, YexternalForce, YexternalForce/-5)
	if YexternalForce > 0 and playerState != states.dashing:
		velocity.y += YexternalForce
		
	$CurrentStateLabel.text = states.find_key(playerState)
	
		#decrease all cooldown stuff
	attack1cooldown -= delta
	dashCooldown -= delta

	move_and_slide()
	

func _on_attack_1_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.get("isEnemy")==true:
		body.incomingDamage = baseDamage
		#print(body.health)
		
func attemptTurnaround() -> void:
	if Global.playerDirection != $CollisionShape2D.scale.x:
		$CollisionShape2D.scale.x = Global.playerDirection
		if ($PlayerAnimationPlayer.is_playing() == false or $PlayerAnimationPlayer.current_animation == "Sketch_turnaround") :
			$PlayerAnimationPlayer.stop(true)
			$PlayerAnimationPlayer.play("Sketch_turnaround")
	
