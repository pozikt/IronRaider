extends Node2D

@onready var money_label: Label = $UI/HUD/MoneyLabel

func _ready() -> void:
	# При загрузке сцены сразу обновляем текст денег
	update_money_ui()

func update_money_ui() -> void:
	money_label.text = "Денег в банке: " + str(GameState.total_money)

# Эта функция вызовется, когда игрок нажмет кнопку "В РЕЙД"
func _on_raid_button_pressed() -> void:
	GameState.go_to_raid()
