extends CanvasLayer

@onready var Main: Node3D = $".."

@onready var player: CharacterBody3D = $"../Player"

@onready var start_button: Button = $StartButton
@onready var game_timer: Label = $GameTimer
@onready var GTtimer: Timer = $"../Stuff/Timers/GameTimer"
@onready var scoreLabel: Label = $Score

@onready var total_R: Label = $RewardVis/Total
@onready var reward_R: Label = $RewardVis/Reward
@onready var punishment_R: Label = $RewardVis/Punishment

@onready var generation: Label = $Generation

var firstStart = false


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	if Main.gameStarted:
		game_timer.text = str(floor(GTtimer.time_left * 10)/10)
		#displayReward()
	
	

func _on_start_button_button_up() -> void:
	if !Main.firstStart:
		Main.Start()
		Main.firstStart = true
	else:
		Main.reStart()
	start_button.hide()




func _on_game_over() -> void:
	
	game_timer.text = "Game Over"

#func displayReward() -> void:
	#total_R.text = str(player.total)
	#reward_R.text = "+" + str(player.reward)
	#punishment_R.text = "-" + str(player.punishment)
	
