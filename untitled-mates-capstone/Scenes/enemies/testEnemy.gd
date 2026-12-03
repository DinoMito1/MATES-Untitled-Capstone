extends CharacterBody2D

@export var maxHealth : int = 100
@export var detectionRange : int = 750
@export var loseSightRange : int = 1150
@export var knockbackMultiplier : float = 1 # affects damage knockback
@export var isEnemy : bool = true
@export var incomingDamage : int = 0

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var health : int = 100
var IFrameTime : float = 0
var frictionMult : float = .85

enum states {
	idle,
	noticitedPlayer,
	walking,
	falling,
	hurt,
	attacking
}

var enemyState : states

func _ready() -> void:
	enemyState = states.idle
	health = maxHealth
	#signal variable_changed(newValue)
#
	#var my_variable:
	   #get: 
		  #return my_variable   
	   #set (value): 
		  #if value != my_variable:
			 #variable_changed.emit()
		  #my_variable = value

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if incomingDamage != 0 and isEnemy == true and IFrameTime <= 0:
		takeDamage()
		#print($"../Player/CharacterBody2D/Attack1Area".rotation)
		
	

		
	if get_node("../Player") and global_position.distance_to($"../Player".get_child(1).global_position) > loseSightRange and enemyState != states.hurt and enemyState != states.attacking:
		enemyState = states.idle
		
	#State stuff
	if enemyState == states.idle:
		#look for player
		if get_node("../Player") and global_position.distance_to($"../Player".get_child(1).global_position) < detectionRange:
			enemyState = states.noticitedPlayer
			
		velocity.x *= frictionMult # friction
		#maybe make wander a bit?
		
	if enemyState == states.noticitedPlayer:
		velocity.x *= frictionMult
		if get_node("../Player") and global_position.distance_to($"../Player".get_child(1).global_position) > loseSightRange:
			enemyState = states.idle
		
	if enemyState == states.walking:
		if get_node("../Player") and global_position.distance_to($"../Player".get_child(1).global_position) > loseSightRange:
			enemyState = states.idle
		
	if enemyState == states.falling:
		velocity.x *= frictionMult
		if get_node("../Player") and global_position.distance_to($"../Player".get_child(1).global_position) > loseSightRange:
			enemyState = states.idle
		
	if enemyState == states.hurt:
		if IFrameTime <= 0:
			enemyState = states.idle
		
		if health <= 0:
			#play death anim
			#do any other pre death stuff
			queue_free() # deletes the enemy
			
		velocity.x *= frictionMult
		
	if enemyState == states.attacking:
		pass
	
	IFrameTime -= delta
	$CurrentStateLabel.text = states.find_key(enemyState)
	move_and_slide()
	
	# Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#var direction := Input.get_axis("ui_left", "ui_right")
	#if direction:
		#velocity.x = direction * SPEED
	#else:
		#velocity.x = move_toward(velocity.x, 0, SPEED)
	

	
func takeDamage():
	#weapon knockback
	if get_node("../Player/CharacterBody2D/Attack1Area"):								#400will be replaced with attack knockback strength
			velocity.x = cos(get_node("../Player/CharacterBody2D/Attack1Area").rotation) * 500 * 1.6 * knockbackMultiplier
			velocity.y = sin(get_node("../Player/CharacterBody2D/Attack1Area").rotation) * 500 * knockbackMultiplier
	
	#dealing damage
	enemyState = states.hurt
	health -= incomingDamage
	incomingDamage = 0
	IFrameTime = 0.25
	
	#animation stuff
	$AnimationPlayer.play("ouchy")
	get_tree().create_tween().tween_property($CollisionShape2D/Sprite2D/ColorRect, "color", Color(1.0, 1.0, 1.0, 1.0), 0.05)
	await get_tree().create_timer(.07).timeout
	get_tree().create_tween().tween_property($CollisionShape2D/Sprite2D/ColorRect, "color", Color(1.0, 1.0, 1.0, 0.0), 0.2)
	
