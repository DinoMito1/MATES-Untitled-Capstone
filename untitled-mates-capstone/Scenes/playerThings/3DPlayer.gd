extends CharacterBody3D


const SPEED = 14.0
const JUMP_VELOCITY = 30

var mousePos
var mouseCenter
var mouseDifference

func _ready() -> void:
	
	$Marker3D.rotation_degrees.x = 0
	$Marker3D.rotation_degrees.y = 0
	
func _process(delta: float) -> void:
	if Global.gamePaused == false:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN # hides the mouse if game is not paused
		mouseCenter = Vector2(get_window().size.x/2,get_window().size.y/2)
		mousePos = get_window().get_mouse_position()
		#print(mouseCenter)
		#print(mousePos)
		mouseDifference = mousePos - mouseCenter
		get_window().warp_mouse(mouseCenter)
		if mouseDifference.x != 0:
			$Marker3D.rotation.y -= mouseDifference.x/ (200/Global.mouseSensitivity)
			
		if mouseDifference.y != 0:
			$Marker3D.rotation.x -= mouseDifference.y/ (200/Global.mouseSensitivity)
		
		if $Marker3D.rotation_degrees.x > 60:
			$Marker3D.rotation_degrees.x = 60
		elif $Marker3D.rotation_degrees.x < -75:
			$Marker3D.rotation_degrees.x = -75
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE # shows the mouse while game is paused
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	#$"../cameraPivot".position = self.position

	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		#velocity = $Marker3D/Camera3D.basis * direction
		#$Marker3D/Camera3D.basis
		#print(direction)
		var camDirection = direction.rotated(Vector3.UP, $Marker3D.rotation.y)
		#print(camDirection)
		velocity.x = camDirection.x * SPEED
		velocity.z = camDirection.z * SPEED
		#velocity.x = direction.x * SPEED # move local to camera
		#velocity.z = direction.z * SPEED
		
		#rotate character to face towards direction
		$PlayerModel.rotation.y = lerp_angle($PlayerModel.rotation.y, Vector2(camDirection.z, camDirection.x).angle()+PI, 10*delta)
		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
	
	
