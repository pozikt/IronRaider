extends CharacterBody2D

## Сколько HP у врага. По ТЗ — 30.
var health: int = 30

## Флаг, чтобы не сработал die() дважды (например, две пули в одном кадре).
var is_dead: bool = false

func _ready() -> void:
	add_to_group("enemy")

## Вызывается пулей при попадании.
func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	print("Enemy HP: ", health)
	if health <= 0:
		die()

## Смерть: серый цвет, выход из группы enemy, вход в corpses, спавн лута.
func die() -> void:
	is_dead = true
	remove_from_group("enemy")
	add_to_group("corpses")
	$Sprite.modulate = Color(0.5, 0.5, 0.5)  # серый
	print("Enemy dead")
	_spawn_loot()
	# Опционально: через пару секунд удалить труп целиком.
	# get_tree().create_timer(5.0).timeout.connect(queue_free)

## Спавн лута вокруг трупа. Пока — заглушка, loot_pickup.tscn появится в шаге 3.3.
## Спавн лута вокруг трупа.
func _spawn_loot() -> void:
	var loot_scene = preload("res://scenes/loot_pickup.tscn")
	var loot_count = randi_range(2, 3) # Выпадет 2 или 3 куска лута
	
	for i in loot_count:
		var loot = loot_scene.instantiate()
		# Раскидываем лут в радиусе 40 пикселей вокруг трупа
		var random_offset = Vector2(randf_range(-40, 40), randf_range(-40, 40))
		loot.global_position = global_position + random_offset
		
		# ВАЖНО: используем call_deferred, так как мы спавним внутри физического процесса смерти
		get_tree().current_scene.add_child.call_deferred(loot)
