extends Node3D

var gameStarted = false
var Score = 0
@onready var player: CharacterBody3D = $Player
@onready var UI: CanvasLayer = $UI

@onready var goals: Node3D = $Stuff/Goals

const GOAL = preload("uid://b10wtqa1gbtki")

var currentGoal : Area3D = null
var goalPos : Vector3 = Vector3.INF

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func AddScore():
	Score += 1
	UI.scoreLabel.text = str(Score)
	spawnGoal()

	
func spawnGoal():
	currentGoal = GOAL.instantiate()
	goalPos = Vector3(randi_range(-11,11), 1, randi_range(-11,11))
	currentGoal.position = goalPos
	
	goals.add_child(currentGoal)
	currentGoal.name = "Goal"
	

func Start():
	spawnGoal()
