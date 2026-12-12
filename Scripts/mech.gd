extends CharacterBody2D

const SPEED := 200.0
const TURN_SPEED := 0.2
const SHOOT_RADIUS := 400.0
const BULLET_DAMAGE := 10
const BULLET_SCENE := preload("res://scenes/bullet.tscn")

## Здоровье и смерть
var health: int = 100
var is_dead: bool = false
var invulnerable_time: float = 0.2
var time_since_hit: float = 0.0

@onready var ray: RayCast2D = $RayCast
@onready var shoot_timer: Timer = $ShootTimer

func _ready() -> void:
	if not shoot_timer.timeout.is_connected(_on_shoot_timer_timeout):
		shoot_timer.timeout.connect(_on_shoot_timer_timeout)

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Уменьшаем таймер неуязвимости
	time_since_hit += delta

	# Движение
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_dir * SPEED
	move_and_slide()
	
	if input_dir.length() > 0.1:
		rotation = lerp_angle(rotation, input_dir.angle(), TURN_SPEED)

func _on_shoot_timer_timeout() -> void:
	if is_dead: return
	
	var target := _find_nearest_enemy()
	if target == null:
		return

	# Проверка стены
	ray.target_position = ray.to_local(target.global_position)
	ray.force_raycast_update()
	if ray.is_colliding():
		return

	# Спавн пули
	var bullet := BULLET_SCENE.instantiate()
	bullet.direction = (target.global_position - global_position).normalized()
	bullet.global_position = global_position
	# is_enemy_bullet по умолчанию false (желтая пуля)
	get_tree().current_scene.add_child.call_deferred(bullet)

func _find_nearest_enemy() -> Node2D:
	var best: Node2D = null
	var best_dist := SHOOT_RADIUS
	for e in get_tree().get_nodes_in_group("enemy"):
		var d := global_position.distance_to(e.global_position)
		if d < best_dist:
			best_dist = d
			best = e
	return best

# --- ФУНКЦИИ УРОНА И СМЕРТИ ---

func take_damage(amount: int) -> void:
	if is_dead or time_since_hit < invulnerable_time:
		return
		
	health -= amount
	time_since_hit = 0.0
	print("Мех получил урон! HP: ", health)
	
	# Визуальный фидбек
	var tween = create_tween()
	$Sprite.modulate = Color.RED
	tween.tween_property($Sprite, "modulate", Color.WHITE, 0.1)
	
	if health <= 0:
		die()

func die() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	shoot_timer.stop()
	print("МЕХ УНИЧТОЖЕН. Возврат в Ангар.")
	
	# Задержка перед возвратом
	await get_tree().create_timer(1.5).timeout
	GameState.go_to_hub()
