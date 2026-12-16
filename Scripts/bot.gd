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
var HLamt := 2
var outAMT := 3

var inputs : Array[float] = [] # 5 inps
var inputs_W : Array[Array] = []

var hidden_layers = [] # 6 HLs
var hidden_layers_B = []
var hidden_layers_W = []

var outputs = [] # 3 outs
var outputs_B = []

var alive = true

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
		#hidden_layers_B.append(randf())
		hidden_layers_B.append(0.01)
	
	#HL Weights
	for i in outAMT: 
		hidden_layers_W.append([])
		for j in HLamt:
			hidden_layers_W[i].append(randf())
	
	#Out Bias
	
	for i in outAMT:
		#outputs_B.append(randf())
		outputs_B.append(0.01)
	
	
	#print("inp: " + str(inputs))
	##print("inp_W: " + str(inputs_W))
	#print("hl: " + str(hidden_layers))
	#print("hlB: " + str(hidden_layers_B))
	#print("hlW: " + str(hidden_layers_W))
	#print("out: " + str(outputs))
	#print("outB: " + str(outputs_B))


func reset( m : float): #M for mutation!!!
	reward = 0
	punishment = 0
	total = 0
	score = 0
	
	var randomBot
	
	#Inp Weights
	for i in HLamt: 
		inputs_W.append([])
		for j in inpAmt:
			randomBot = Main.top5.pick_random()
			var sign = -1 if randf() < .5 else 1
			inputs_W[i][j] = randomBot.inputs_W[i][j] + (m * sign) 
	
	#HL Bias
	for i in HLamt:
		randomBot = Main.top5.pick_random()
		var sign = -1 if randf() < .5 else 1
		hidden_layers_B[i] = randomBot.hidden_layers_B[i] + (m * sign)
	
	#HL Weights
	for i in outAMT: 
		for j in HLamt:
			randomBot = Main.top5.pick_random()
			var sign = -1 if randf() < .5 else 1
			hidden_layers_W[i][j] = randomBot.hidden_layers_W[i][j] + (m * sign)
	
	#Out Bias
	for i in outAMT:
		randomBot = Main.top5.pick_random()
		var sign = -1 if randf() < .5 else 1
		outputs_B[i] = randomBot.outputs_B[i] + (m * sign)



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
		useBrain()
		
		#print(inputs)
		if Main.goalArray.size() > 0:
			if Main.goalArray[score] != null:
				dir = (Main.goalArray[score].position - position).normalized()
				#toGoal = (Main.goalArray[score].position - position)
		
		if not is_on_floor():
			velocity += get_gravity() * delta
		
		var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		var move_SPEED = 0
		
		input_dir.x = outputs[0]
		input_dir.y = outputs[1]
		move_SPEED = (outputs[2] + 1) * 5
		
		direction = (Vector3(input_dir.x, 0, input_dir.y)).normalized()
		
		
		
		#direction = dir
		
		
		velocity.x = move_toward(velocity.x, direction.x * 10, delta * SPEED)
		velocity.z = move_toward(velocity.z, direction.z * 10, delta * SPEED)
		
		
		var dot = dir.dot(flatten(velocity).normalized())
		
		if dot > .3 and velocity.length() >= 5:
			award(70) 
		elif dot > 0:
			#award(dot * 4)
			#award((dot * 2) + velocity.length()/2) # dot + Speed 
			#print((dot * 4) + velocity.length())
			award(-10)
			pass
		elif dot < 0 or velocity.length() < 5:
			award((-60)) #dot is negative, so it's negative
			
			pass
		if velocity.length() < 3:
			award(-400)
			print("a")
		
		if abs(position.x) > 13 or abs(position.z) > 13:
			award(-800) 
		
		
		if position.y <= -4:
			alive = false
			Main.amtAlive -= 1
			award(-2000)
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
		award(20000)



func award(amt : int):
	if amt >= 0:
		reward += amt
		T_reward.text = "+" + str(reward)
	else:
		punishment -= amt
		T_punishment.text = str(punishment)
		
	total += amt
	T_total_reward.text = str(total)

func AddScore():
	score += 1
	T_score.text = str(score)
	
	Main.spawnGoal(score)


func updateInputs() -> void: #Pos X, Pos Z, Speed, toGoalVector X, toGoalVector Z
	inputs[0] = (position.x) / 25 #if needed above 0, add 25 to pos
	inputs[1] = (position.z) / 25 #if needed above 0, add 25 to pos
	inputs[2] = velocity.length() / 10.0
	inputs[3] = dir.x
	inputs[4] = dir.z
	
	
func useBrain() -> void:
	#Calculate HL
	for i in HLamt:
		
		hidden_layers[i] = tanh( linearMath(inputs, inputs_W[i], hidden_layers_B[i]))
	
	for i in outAMT:
		outputs[i] = tanh(linearMath(hidden_layers, hidden_layers_W[i], outputs_B[i]))
	
	#print()
	#print(outputs)


func linearMath(inputtedArray : Array, weights : Array, b : float) -> float:
	
	var y : float = 0
	
	for i in inputtedArray.size():
		y += inputtedArray[i] * weights[i]
	#print(max(0, y))
	#print(max(0, y + b))
	#print()
	return(y + b)
