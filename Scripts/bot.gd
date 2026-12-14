extends CharacterBody3D

#const SPEED = 15
var SPEED = randi_range(8,15)

@onready var Main: Node3D = $"../.."
@onready var goals: Node3D = $"../../Stuff/Goals"

@onready var T_score: Label3D = $Text/Score
@onready var T_reward: Label3D = $Text/Reward
@onready var T_punishment: Label3D = $Text/Punishment
@onready var T_total_reward: Label3D = $Text/TotalReward

const GOAL = preload("uid://b10wtqa1gbtki")

var dir : Vector3 = Vector3.INF
var direction : Vector3

var active = false
var reward := 0
var punishment := 0
var total := 0
var score := 0

var inpAmt := 5
var HLamt := 6
var outAMT := 3

var inputs : Array[float] = [] # 5 inps
var inputs_W : Array[Array] = []

var hidden_layers = [] # 6 HLs
var hidden_layers_B = []
var hidden_layers_W = []

var outputs = [] # 3 outs
var outputs_B = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#SETUPPPPP NN!!!! 
	inputs.resize(inpAmt)
	hidden_layers.resize(HLamt)
	outputs.resize(outAMT)
	
	#Inp Weights
	for i in HLamt: 
		inputs_W.append([])
		for j in inpAmt:
			inputs_W[i].append(randf())
	
	#HL Bias
	for i in HLamt:
		hidden_layers_B.append(randf())
	
	#HL Weights
	for i in outAMT: 
		hidden_layers_W.append([])
		for j in HLamt:
			hidden_layers_W[i].append(randf())
	
	#Out Bias
	
	for i in outAMT:
		outputs_B.append(randf())
	

	print("inp: " + str(inputs))
	#print("inp_W: " + str(inputs_W))
	print("hl: " + str(hidden_layers))
	print("hlB: " + str(hidden_layers_B))
	print("hlW: " + str(hidden_layers_W))
	print("out: " + str(outputs))
	print("outB: " + str(outputs_B))
	

func flatten(v : Vector3) -> Vector3:
	v.y = 0
	return v

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if not active:
		velocity = Vector3.ZERO
		return
	
	if active:
		updateInputs() 
		print(inputs)
		if Main.goalArray[score] != null:
			dir = (Main.goalArray[score].position - position).normalized()
			
		
		if not is_on_floor():
			velocity += get_gravity() * delta
		
		var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		direction = (Vector3(input_dir.x, 0, input_dir.y)).normalized()
		#direction = Vector3(randf_range(-1,1), 0, randf_range(-1,1)).normalized()
		direction = dir
		#print(velocity)
		#linear_velocity = direction * 15
		velocity.x = move_toward(velocity.x, direction.x * 10, delta * SPEED)
		velocity.z = move_toward(velocity.z, direction.z * 10, delta * SPEED)
		
		
		var dot = dir.dot(direction.normalized())
		#print(dot)
		if dot > 0:
			#award(dot * 4)
			award((dot * 4) + velocity.length()) # dot + Speed 
			#print((dot * 4) + velocity.length())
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
	#print(area.name)
	if area.name.begins_with("Goal"):
		#Main.AddScore()
		AddScore()
		#area.queue_free()
		area.hit()
		award(1000)



func award(amt : int):
	if amt >= 0:
		reward += amt
		T_reward.text = "+" + str(reward)
	else:
		punishment -= amt
		T_punishment.text = str(punishment)
		
	total += amt
	T_total_reward.text = str(amt)

func AddScore():
	score += 1
	T_score.text = str(score)
	
	Main.spawnGoal(score)


func updateInputs() -> void: #Pos X, Pos Z, Speed, toGoalVector X, toGoalVector Z
	inputs[0] = (position.x) / 25 #if needed above 0, add 25 to pos
	inputs[1] = (position.z) / 25 #if needed above 0, add 25 to pos
	inputs[2] = velocity.length() / 10.0
	inputs[3] = dir.x / 43.0
	inputs[4] = dir.z / 43.0

#func useBrain(weights : float) -> float:
	#Calculate HL
	


func linearMath(array : Array[float], weights : Array[float], b : float) -> float:
	
	var y : float = 0
	
	for i in array.size():
		y += array[i] * weights[i]
	return(tanh(y + b))
