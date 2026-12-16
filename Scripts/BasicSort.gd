extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func sort():
	var arr = [3, 6, 8, 2, 1, 5, 2]
	var new = []
	#new.append(arr[0])
	
	for i in arr.size():
		var foundPlace = false
		for j in new.size():
			if arr[i] > new[j]:
				new.insert(j, arr[i])
				foundPlace = true
				break
		if not foundPlace:
			new.append(arr[i])
	
	print(new)
