extends CharacterBody3D

var speed = 15

@onready var Main: Node3D = $".."

var active = false


const GOAL = preload("uid://b10wtqa1gbtki")

@onready var goals: Node3D = $"../Stuff/Goals"

var dir : Vector3 = Vector3.INF

var reward := 0
var punishment := 0
var total := 0

var direction : Vector3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	

func flatten(v : Vector3) -> Vector3:
	v.y = 0
	return v

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	
	if active:
		if Main.currentGoal != null:
			dir = (Main.goalPos - position).normalized()
			
		
		if not is_on_floor():
			velocity += get_gravity() * delta
		
		var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		direction = (Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		#linear_velocity = direction * 15
		velocity.x = move_toward(velocity.x, direction.x * 10, delta * speed)
		velocity.z = move_toward(velocity.z, direction.z * 10, delta * speed)
		
		
		var dot = dir.dot(direction.normalized())
		print(dot)
		if dot > 0:
			#award(dot * 4)
			award((dot * 4) + velocity.length()) # dot + Speed 
			print((dot * 4) + velocity.length())
		elif dot < 0:
			award((dot * 8) - velocity.length()/2) #dot is negative, so it's negative
			pass
			
		
		#print(velocity)
		
		move_and_slide()

func activate():
	active = true
func deactivate():
	active = false


func _on_hitbox_area_entered(area: Area3D) -> void:
	print(area.name)
	if area.name.begins_with("Goal"):
		Main.AddScore()
		area.queue_free()
		award(1000)
		
		

func award(amt : int):
	if amt >= 0:
		reward += amt
	else:
		punishment -= amt
		
	total += amt
