extends Node2D

func _on_extract_button_pressed() -> void:
	GameState.extract()
	
	# Возвращаемся в Ангар
	GameState.go_to_hub()
