extends Area2D

## Сколько секунд нужно стоять в зоне для эвакуации.
@export var extraction_time: float = 3.0

var player_in_zone: bool = false
var timer: float = 0.0
var is_extracting: bool = false

@onready var label: Label = Label.new() # Создаем текст прямо в коде

func _ready() -> void:
	# Настраиваем UI-метку, которая появится над зоной
	add_child(label)
	label.text = "ЗОНА ЭВАКУАЦИИ"
	label.position = Vector2(-70, -60)
	label.add_theme_color_override("font_color", Color.GREEN)
	label.hide() # Скрыта, пока игрок не заедет

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if not player_in_zone:
		return
		
	# Если игрок в зоне, но игра на паузе или он мертв - ничего не делаем
	var player = get_tree().get_first_node_in_group("player")
	if not player or player.is_dead:
		return

	timer += delta
	label.text = "ЭВАКУАЦИЯ: " + str(snapped(timer, 0.1)) + " / " + str(extraction_time)
	
	# Меняем цвет текста на желтый, когда почти всё
	if timer >= extraction_time - 1.0:
		label.add_theme_color_override("font_color", Color.YELLOW)

	if timer >= extraction_time and not is_extracting:
		is_extracting = true
		label.text = "ЭВАКУАЦИЯ УСПЕШНА!"
		label.add_theme_color_override("font_color", Color.CYAN)
		GameState.extract()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_zone = true
		timer = 0.0
		label.show()
		label.text = "ЭВАКУАЦИЯ: 0.0 / " + str(extraction_time)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") and not is_extracting:
		player_in_zone = false
		timer = 0.0
		label.hide()
		label.add_theme_color_override("font_color", Color.GREEN)
