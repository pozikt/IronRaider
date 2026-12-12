extends Node

var money: int = 0

func _ready() -> void:
	print("GameState ready")   # ← временная строка

func add_money(amount: int) -> void:
	money += amount
	print("Деньги: ", money)

func extract() -> void:
	print("УСПЕШНАЯ ЭВАКУАЦИЯ. Деньги: ", money)
