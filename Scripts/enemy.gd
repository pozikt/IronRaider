extends CharacterBody2D

var health: int = 30
var is_dead: bool = false

# --- НАСТРОЙКИ СТРЕЛЬБЫ ---
const BULLET_SCENE := preload("res://scenes/bullet.tscn")
const SHOOT_RADIUS := 300.0
const SHOOT_COOLDOWN := 1.2

@onready var shoot_timer: Timer = Timer.new()

func _ready() -> void:
	add_to_group("enemy")
	
	# Настраиваем и запускаем таймер стрельбы
	shoot_timer.wait_time = SHOOT_COOLDOWN
	shoot_timer.autostart = true
	shoot_timer.timeout.connect(_on_shoot_timer_timeout)
	add_child(shoot_timer)

func _physics_process(_delta: float) -> void:
	if is_dead: return
	
	# Враг медленно поворачивается в сторону меха (чтобы стрелять красиво)
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var dir = (player.global_position - global_position).normalized()
		rotation = lerp_angle(rotation, dir.angle(), 0.05)

func _on_shoot_timer_timeout() -> void:
	print("Таймер врага сработал!")
	if is_dead: return
	
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	# Проверяем дистанцию
	if global_position.distance_to(player.global_position) > SHOOT_RADIUS:
		return
		
	# Проверяем, нет ли стены (луч от врага к игроку, маска 2 = walls)
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, player.global_position, 2)
	var result = space_state.intersect_ray(query)
	
	if result:
		return # Есть стена, не стреляем
		
	# Стреляем!
	var b = BULLET_SCENE.instantiate()
	b.direction = (player.global_position - global_position).normalized()
	b.global_position = global_position
	b.is_enemy_bullet = true # ВАЖНО: помечаем пулю как вражескую
	
	get_tree().current_scene.add_child.call_deferred(b)

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	print("Enemy HP: ", health)
	if health <= 0:
		die()

func die() -> void:
	is_dead = true
	remove_from_group("enemy")
	add_to_group("corpses")
	$Sprite.modulate = Color(0.5, 0.5, 0.5) # Серый цвет
	print("Enemy dead")
	
	shoot_timer.stop() # Останавливаем стрельбу
	_spawn_loot()
	
	# Опционально: через 5 секунд удаляем труп
	# get_tree().create_timer(5.0).timeout.connect(queue_free)

func _spawn_loot() -> void:
	var loot_scene = preload("res://scenes/loot_pickup.tscn")
	var loot_count = randi_range(2, 3)
	
	for i in loot_count:
		var loot = loot_scene.instantiate()
		var random_offset = Vector2(randf_range(-40, 40), randf_range(-40, 40))
		loot.global_position = global_position + random_offset
		get_tree().current_scene.add_child.call_deferred(loot)
