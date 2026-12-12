extends Node2D

func _on_extract_button_pressed() -> void:
	GameState.extract()
	get_tree().paused = true
	$UI/HUD/ExtractButton.text = "ЭВАКУАЦИЯ УСПЕШНА"
	$UI/HUD/ExtractButton.disabled = true
