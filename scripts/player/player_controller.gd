extends CharacterBody3D

# Контроллер игрока - управление от первого лица
# WASD для движения, мышь для поворота камеры

@export var speed = 5.0
@export var jump_velocity = 4.5
@export var mouse_sensitivity = 0.002

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var camera = $Camera3D
@onready var interaction_ray = $Camera3D/InteractionRay

# Боевая система
var weapon_manager: Node
var current_weapon = null
var is_attacking = false
var is_blocking = false

func _ready():
	# Захватываем мышь для управления камерой
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Добавляем игрока в группу для поиска
	add_to_group("player")
	
	# Инициализируем боевую систему
	setup_combat_system()

func _input(event):
	# Обработка движения мыши
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clamp(camera.rotation.x, -PI/2, PI/2)
	
	# Выход из игры
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().quit()
	
	# Взаимодействие с объектами
	if Input.is_action_just_pressed("interact"):
		interact_with_object()
	
	# Боевая система
	if Input.is_action_just_pressed("attack"):
		handle_attack()
	
	if Input.is_action_pressed("block"):
		handle_block()
	else:
		stop_blocking()

func _unhandled_input(event):
	# Обработка нажатия Escape для выхода из захвата мыши
	if event.is_action_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	# Обработка клика мыши для размещения построек
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		handle_mouse_click()

func handle_mouse_click():
	# Проверяем, находимся ли мы в режиме строительства
	var building_manager = get_tree().get_first_node_in_group("building_manager")
	if building_manager and building_manager.is_building_mode:
		building_manager.place_building()

func _physics_process(delta):
	# Гравитация
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Прыжок
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	# Движение
	var input_dir = Vector2.ZERO
	if Input.is_action_pressed("move_forward"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_backward"):
		input_dir.y += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1

	if input_dir != Vector2.ZERO:
		var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

func interact_with_object():
	# Проверяем, на что смотрит игрок
	if interaction_ray.is_colliding():
		var collider = interaction_ray.get_collider()
		print("Взаимодействие с: ", collider.name)
		
		# Если это верстак, открываем крафт
		if collider.has_method("interact"):
			collider.interact()
		# Если это ресурс, собираем его
		elif collider.has_method("collect_resource"):
			collider.collect_resource()
		elif collider.is_in_group("resource"):
			# Универсальный сбор ресурсов
			var resource_type = collider.get("resource_type")
			var amount = collider.get("amount", 1)
			if resource_type:
				collect_resource(resource_type, amount)
				collider.queue_free()

func setup_combat_system():
	# Создаем менеджер оружия
	weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	weapon_manager.name = "WeaponManager"
	add_child(weapon_manager)

func handle_attack():
	if is_attacking or not weapon_manager:
		return
	
	is_attacking = true
	
	# Выполняем атаку
	var success = weapon_manager.attack()
	if success:
		print("Атака выполнена")
	
	# Завершаем атаку через время
	await get_tree().create_timer(0.5).timeout
	is_attacking = false

func handle_block():
	if not weapon_manager or is_blocking:
		return
	
	is_blocking = true
	weapon_manager.block()

func stop_blocking():
	if is_blocking:
		is_blocking = false
		print("Блокирование прекращено")

func get_stamina_percentage() -> float:
	if weapon_manager:
		return weapon_manager.get_stamina_percentage()
	return 1.0

func collect_resource(resource_type: String, amount: int):
	# Добавляем ресурс в глобальный менеджер
	var world = get_tree().get_first_node_in_group("world")
	if world and world.has_method("add_resource"):
		world.add_resource(resource_type, amount)
		print("Собран ресурс: ", amount, " ", resource_type)
