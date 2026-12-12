extends Area2D

## Скорость пули в пикселях в секунду.
const SPEED := 600.0

## Направление полёта. Устанавливается снаружи (из mech.gd) перед add_child.
## По умолчанию — вправо, чтобы пуля не «зависла» без направления.
var direction: Vector2 = Vector2.RIGHT

func _ready() -> void:
	# Поворачиваем всю пулю по направлению полёта.
	# Sprite уже повёрнут на -PI/2 в сцене, поэтому визуально «нос» смотрит вперёд.
	rotation = direction.angle()

	# Подключаем сигналы.
	body_entered.connect(_on_body_entered)
	$Timer.timeout.connect(_on_timer_timeout)

func _physics_process(delta: float) -> void:
	# Двигаем вручную (Area2D не имеет move_and_slide).
	global_position += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		body.take_damage(10)
		queue_free()
	elif body.is_in_group("walls") or body is TileMapLayer:
		queue_free()

func _on_timer_timeout() -> void:
	queue_free()
