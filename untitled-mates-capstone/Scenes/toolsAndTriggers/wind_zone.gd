extends Node2D
@export var xWindSpeed : float = -1
@export var yWindSpeed : float = 0
@export var windParticles : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	#$foregroundParticles.amount = 2 * scale.x * scale.y
	#$foregroundParticles.direction.x = 1
	#$backgroundParticles.direction.x = 1
	$foregroundParticles.emitting = windParticles #toggles if wind is visible
	$backgroundParticles.emitting = windParticles
	$foregroundParticles.speed_scale = sqrt((xWindSpeed**2)+(yWindSpeed**2)) * 0.01
	$backgroundParticles.speed_scale = sqrt((xWindSpeed**2)+(yWindSpeed**2)) * 0.01
	
	#$foregroundParticles.lifetime = (56 / sqrt((xWindSpeed**2)+(yWindSpeed**2)) * scale.x) / .4
	#$foregroundParticles.initial_velocity_min = -.22 * sqrt((xWindSpeed**2)+(yWindSpeed**2))
	#$foregroundParticles.initial_velocity_max = $foregroundParticles.initial_velocity_min
	

	#$backgroundParticles.amount = 1 * scale.x * scale.y
	#
	#$backgroundParticles.lifetime = (56 / sqrt((xWindSpeed**2)+(yWindSpeed**2)) * scale.x) / .4
	#$backgroundParticles.initial_velocity_min = -.2 * sqrt((xWindSpeed**2)+(yWindSpeed**2))
	#$backgroundParticles.initial_velocity_max = $backgroundParticles.initial_velocity_min
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body.get_parent().get_child(0) is Camera2D: # makes sure body is the player
		#print('no more wind ):')
		body.XexternalForce -= xWindSpeed
		body.YexternalForce -= yWindSpeed


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.get_parent().get_child(0) is Camera2D:
		#print('oooh windy')
		body.XexternalForce += xWindSpeed
		body.YexternalForce += yWindSpeed
