extends Node

var total_money: int = 0 # Банк (в Ангаре)
var raid_money: int = 0  # Карман (в Рейде)

## Вызывается при сборе лута
func add_money(amount: int) -> void:
	raid_money += amount
	print("Лут собран. В кармане: ", raid_money)

## Вызывается при УСПЕШНОЙ эвакуации
func extract() -> void:
	total_money += raid_money # Перекладываем из кармана в банк
	print("УСПЕШНАЯ ЭВАКУАЦИЯ. Вынесено: ", raid_money, ". Всего в банке: ", total_money)
	raid_money = 0 # Очищаем карман
	go_to_hub()

## Вызывается при СМЕРТИ
func die_and_lose_loot() -> void:
	print("МЕХ УНИЧТОЖЕН. Потеряно денег: ", raid_money)
	raid_money = 0 # Карман сгорает, банк не трогаем
	go_to_hub()

func go_to_hub() -> void:
	get_tree().paused = false 
	get_tree().change_scene_to_file("res://Scenes/hub.tscn")

func go_to_raid() -> void:
	get_tree().paused = false
	raid_money = 0 # На всякий случай обнуляем карман перед новым рейдом
	get_tree().change_scene_to_file("res://Scenes/level_01.tscn")
