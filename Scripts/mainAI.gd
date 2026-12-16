extends Node3D

const GameTime = 2
const botCount = 10
var gameStarted = false
var Score = 0
var botArray = []
var goalArray = []

@onready var player: CharacterBody3D = $Player
@onready var UI: CanvasLayer = $UI

@onready var goals: Node3D = $Stuff/Goals
@onready var bots: Node3D = $Bots

const GOAL = preload("uid://b10wtqa1gbtki")
const BOT = preload("uid://bb4cxe15whdum")


var currentGoal : Area3D = null
var goalPos : Vector3 = Vector3.INF

@onready var game_timer: Timer = $Stuff/Timers/GameTimer

var firstStart = false

var highestScore = -1

var sortedBots = []
var top5 = []

var gen = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Engine.time_scale = 8
	spawnBotAmt(botCount)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	if Input.is_action_just_pressed("Test"):
		sortBots()
		#print(sortBots())


#func AddScore():
	#Score += 1
	#UI.scoreLabel.text = str(Score)
	#spawnGoal()

	
func spawnGoal(botScore : int):
	if botScore > highestScore:
		highestScore = botScore
		
		currentGoal = GOAL.instantiate()
		goalArray.append(currentGoal)
		
		currentGoal.hitsLeft = botCount
		goalPos = Vector3(randi_range(-11,11), 1, randi_range(-11,11))
		currentGoal.position = goalPos
		
		goals.add_child(currentGoal)
		currentGoal.name = "Goal"
		


func spawnBot():
	var new = BOT.instantiate()
	new.position = Vector3(0,1,0)
	bots.add_child(new)
	botArray.append(new)
	$UI/BotCount.text = str(botArray.size())
	
func spawnBotAmt(amt : int):
	for i in amt:
		spawnBot()

func Start():
	spawnGoal(0)
	gameStarted = true
	for b : CharacterBody3D in botArray:
		b.activate()
	game_timer.start(GameTime)
	
	gen += 1
	UI.generation.text = "Gen " + str(gen)

func reStart():
	
	#clearBots()
	#spawnBotAmt(botCount)
	resetBots()
	clearSpawns()
	Start()

func _on_game_timer_timeout() -> void:
	for b : CharacterBody3D in botArray:
		b.deactivate()
	gameStarted = false
	sortBots()
	$UI/GameTimer.text = "Game Over"
	$UI.start_button.show()
	reStart()

func clearSpawns():
	goalArray.clear()
	Score = 0
	highestScore = -1
	
	for i in goals.get_children():
		i.queue_free()
	
func clearBots():
	
	for i in bots.get_children():
		i.queue_free()
	botArray.clear()

func resetBots():
	
	for i in bots.get_children():
		i.reset(.1)
		i.position = Vector3(0,1,0)
	#botArray.clear()



func sortBots():
	var arr = botArray
	var topScores = []
	var topBots = []
	
	for i in arr.size():
		var foundPlace = false
		for j in topScores.size():
			if arr[i].total > topScores[j]:
				topScores.insert(j, arr[i].total)
				topBots.insert(j, arr[i])
				
				foundPlace = true
				break
		if not foundPlace:
			topScores.append(arr[i].total)
			topBots.append(arr[i])
	sortedBots = topBots
	#print(topBots)
	#print(topScores)
	getTop5()
	return topBots
	
func getTop5():
	for i in min(sortedBots.size(), 5):
		top5.append(sortedBots[i])
	print()
	print(top5)
