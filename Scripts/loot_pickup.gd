extends Area2D

## Сколько денег дает этот кусок лута.
@export var money_value: int = 10

func _ready() -> void:
	# Подключаем сигнал столкновения с телом
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	# Если в лут врезался игрок (мех)
	if body.is_in_group("player"):
		GameState.add_money(money_value)
		queue_free() # Лут исчезает
