extends Node

# Менеджер боссов - управляет появлением и поведением Фенрира

var fenrir_scene = preload("res://scenes/bosses/fenrir.tscn")
var current_fenrir = null
var is_fenrir_active = false
var spawn_distance = 50.0
var min_spawn_interval = 30.0  # Минимальный интервал между появлениями
var last_spawn_time = 0.0

@onready var train = get_tree().get_first_node_in_group("train")

func _ready():
	print("Менеджер боссов инициализирован")

func _process(_delta):
	# Проверяем, нужно ли вызвать Фенрира
	check_fenrir_spawn()

func check_fenrir_spawn():
	# Фенрир появляется только когда поезд в движении
	if not train or not train.is_moving:
		return
	
	# Проверяем интервал между появлениями
	var current_time = Time.get_time_dict_from_system()
	var time_since_last_spawn = current_time.second - last_spawn_time
	
	if time_since_last_spawn < min_spawn_interval:
		return
	
	# Проверяем, нет ли уже активного Фенрира
	if is_fenrir_active:
		return
	
	# Случайный шанс появления (10% каждую секунду)
	if randf() < 0.1:
		spawn_fenrir()

func spawn_fenrir():
	if is_fenrir_active:
		return
	
	# Создаем Фенрира
	current_fenrir = fenrir_scene.instantiate()
	
	# Позиционируем рядом с поездом
	if train:
		var spawn_pos = train.global_position + Vector3(
			randf_range(-spawn_distance, spawn_distance),
			0,
			randf_range(-spawn_distance, spawn_distance)
		)
		current_fenrir.global_position = spawn_pos
	else:
		current_fenrir.global_position = Vector3(0, 0, 0)
	
	# Добавляем в мир
	get_tree().current_scene.add_child(current_fenrir)
	
	# Подключаем сигнал уничтожения
	current_fenrir.tree_exiting.connect(_on_fenrir_destroyed)
	
	is_fenrir_active = true
	last_spawn_time = Time.get_time_dict_from_system().second
	
	print("Фенрир появился!")

func _on_fenrir_destroyed():
	is_fenrir_active = false
	current_fenrir = null
	print("Фенрир исчез")

func force_spawn_fenrir():
	# Принудительное появление Фенрира (для тестирования)
	spawn_fenrir()

func get_fenrir_status() -> Dictionary:
	return {
		"is_active": is_fenrir_active,
		"health": current_fenrir.current_health if current_fenrir else 0,
		"max_health": current_fenrir.max_health if current_fenrir else 0,
		"phase": current_fenrir.current_phase if current_fenrir else 0
	}
