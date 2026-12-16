extends Node3D

const GameTime = 2
const botCount = 1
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


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnBotAmt(botCount)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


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

func reStart():
	
	clearBots()
	spawnBotAmt(botCount)
	clearSpawns()
	Start()

func _on_game_timer_timeout() -> void:
	for b : CharacterBody3D in botArray:
		b.deactivate()
	gameStarted = false
	$UI/GameTimer.text = "Game Over"
	$UI.start_button.show()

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
