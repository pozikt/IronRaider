extends Control

## Максимальное расстояние, на которое можно отклонить кнопку (в пикселях).
@export var max_distance: float = 50.0

var is_pressed: bool = false
var base_center: Vector2
var knob_start_pos: Vector2

@onready var knob: Control = $Knob

func _ready() -> void:
	# Запоминаем центр базы и стартовую позицию кнопки
	base_center = size / 2
	knob_start_pos = knob.position

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		is_pressed = event.pressed
		if not is_pressed:
			_reset_joystick()

	elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and is_pressed:
		_update_joystick(event.position)

func _update_joystick(touch_pos: Vector2) -> void:
	# Вектор от центра базы до пальца
	var diff = touch_pos - base_center
	
	# Ограничиваем длину вектора (чтобы кнопка не улетала за пределы базы)
	if diff.length() > max_distance:
		diff = diff.normalized() * max_distance
		
	# Двигаем визуальную кнопку
	knob.position = knob_start_pos + diff
	
	# Эмулируем нажатия клавиш
	_emulate_input(diff)

func _emulate_input(diff: Vector2) -> void:
	# Порог срабатывания (10% от радиуса), чтобы не было дрожания
	var deadzone = max_distance * 0.1
	var dir = diff / max_distance # Нормализованный вектор от -1 до 1
	
	# Ось X
	if dir.x > 0.1:
		Input.action_press("ui_right")
		Input.action_release("ui_left")
	elif dir.x < -0.1:
		Input.action_press("ui_left")
		Input.action_release("ui_right")
	else:
		Input.action_release("ui_left")
		Input.action_release("ui_right")
		
	# Ось Y
	if dir.y > 0.1:
		Input.action_press("ui_down")
		Input.action_release("ui_up")
	elif dir.y < -0.1:
		Input.action_press("ui_up")
		Input.action_release("ui_down")
	else:
		Input.action_release("ui_up")
		Input.action_release("ui_down")

func _reset_joystick() -> void:
	# Возвращаем кнопку в центр
	knob.position = knob_start_pos
	# Отпускаем все клавиши
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	Input.action_release("ui_up")
	Input.action_release("ui_down")
