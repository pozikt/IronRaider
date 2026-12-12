extends Area2D

const SPEED := 600.0
var direction: Vector2 = Vector2.RIGHT

## Флаг: если true, пуля летит от врага и бьет игрока.
## Если false, пуля летит от игрока и бьет врага.
var is_enemy_bullet: bool = false 

func _ready() -> void:
	# Поворачиваем пулю по направлению полёта
	rotation = direction.angle()
	
	# Подключаем сигналы
	body_entered.connect(_on_body_entered)
	$Timer.timeout.connect(_on_timer_timeout)
	
	# Визуально отличаем пули (желтые - наши, красные - врагов)
	if is_enemy_bullet:
		$Sprite.modulate = Color.RED
	else:
		$Sprite.modulate = Color.YELLOW

func _physics_process(delta: float) -> void:
	global_position += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if is_enemy_bullet:
		# Вражеская пуля бьет игрока
		if body.is_in_group("player"):
			if body.has_method("take_damage"):
				body.take_damage(10)
			queue_free()
		elif body.is_in_group("walls") or body is TileMapLayer:
			queue_free()
	else:
		# Пуля игрока бьет врагов
		if body.is_in_group("enemy"):
			if body.has_method("take_damage"):
				body.take_damage(10)
			queue_free()
		elif body.is_in_group("walls") or body is TileMapLayer:
			queue_free()

func _on_timer_timeout() -> void:
	queue_free()
