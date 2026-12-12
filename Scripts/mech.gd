extends CharacterBody2D

const SPEED := 200.0
const TURN_SPEED := 0.2
const SHOOT_RADIUS := 400.0
const BULLET_DAMAGE := 10
const BULLET_SCENE := preload("res://scenes/bullet.tscn")

@onready var ray: RayCast2D = $RayCast
@onready var shoot_timer: Timer = $ShootTimer

func _ready() -> void:
	# На всякий случай — подключение сигнала, если не подключил в редакторе.
	# Если подключил через вкладку Node → Signals, эту строку можно убрать.
	if not shoot_timer.timeout.is_connected(_on_shoot_timer_timeout):
		shoot_timer.timeout.connect(_on_shoot_timer_timeout)

func _physics_process(_delta: float) -> void:
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * SPEED
	move_and_slide()
	if input_dir.length() > 0.1:
		rotation = lerp_angle(rotation, input_dir.angle(), TURN_SPEED)

func _on_shoot_timer_timeout() -> void:
	var target := _find_nearest_enemy()
	if target == null:
		return

	# Проверка стены между мехом и врагом.
	# ray.target_position — в ЛОКАЛЬНЫХ координатах RayCast2D.
	# Переводим глобальную позицию врага в локальную для луча.
	ray.target_position = ray.to_local(target.global_position)
	ray.force_raycast_update()  # пересчитать луч СЕЙЧАС, не ждать физического кадра
	if ray.is_colliding():
		return  # стена — не стреляем

	# Спавн пули.
	var bullet := BULLET_SCENE.instantiate()
	bullet.direction = (target.global_position - global_position).normalized()
	bullet.global_position = global_position
	# call_deferred — потому что таймер срабатывает во время физики/обработки,
	# и прямой add_child может дать ошибку "Parent node is busy setting up children".
	get_tree().current_scene.add_child.call_deferred(bullet)

## Возвращает ближайшего врага в радиусе SHOOT_RADIUS или null.
func _find_nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_dist := SHOOT_RADIUS
	for e in get_tree().get_nodes_in_group("enemy"):
		var d := global_position.distance_to(e.global_position)
		if d < best_dist:
			best_dist = d
			best = e
	return best
