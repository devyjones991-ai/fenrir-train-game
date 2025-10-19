extends CharacterBody3D

# AI волка - патрулирование и атака игрока/поезда
# Простой state machine: патруль -> преследование -> атака

@export var move_speed = 3.0
@export var detection_range = 8.0
@export var attack_damage = 10.0

enum State { PATROL, CHASE, ATTACK }
var current_state = State.PATROL

var target = null
var patrol_points = []
var current_patrol_index = 0
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var detection_area = $DetectionArea
@onready var attack_timer = $AttackTimer
@onready var patrol_timer = $PatrolTimer

func _ready():
	# Настраиваем внешний вид волка
	setup_wolf_mesh()
	
	# Настраиваем точки патрулирования вокруг рельс
	setup_patrol_points()
	
	# Подключаем сигналы
	detection_area.body_entered.connect(_on_detection_area_entered)
	detection_area.body_exited.connect(_on_detection_area_exited)
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	patrol_timer.timeout.connect(_on_patrol_timer_timeout)
	
	# Начинаем патрулирование
	start_patrol()

func setup_wolf_mesh():
	# Создаем простую модель волка
	var mesh_instance = $MeshInstance3D
	var capsule_mesh = CapsuleMesh.new()
	capsule_mesh.height = 1.0
	capsule_mesh.radius = 0.3
	mesh_instance.mesh = capsule_mesh
	
	# Создаем материал для волка
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.2, 0.1)  # Коричневый цвет
	material.roughness = 0.8
	mesh_instance.material_override = material

func setup_patrol_points():
	# Создаем точки патрулирования вдоль железной дороги
	var world = get_tree().get_first_node_in_group("world")
	if world:
		var railway = world.get_node("Railway")
		if railway:
			# Добавляем точки слева и справа от рельс
			for i in range(5):
				var point_left = Vector3(-10, 0, i * 20 - 40)
				var point_right = Vector3(10, 0, i * 20 - 40)
				patrol_points.append(point_left)
				patrol_points.append(point_right)

func _physics_process(delta):
	# Гравитация
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	match current_state:
		State.PATROL:
			patrol_behavior(delta)
		State.CHASE:
			chase_behavior(delta)
		State.ATTACK:
			attack_behavior(delta)
	
	move_and_slide()

func patrol_behavior(_delta):
	if patrol_points.is_empty():
		return
	
	var target_point = patrol_points[current_patrol_index]
	var direction = (target_point - global_position).normalized()
	
	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	
	# Поворачиваем к цели
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	
	# Проверяем, достигли ли точки патрулирования
	if global_position.distance_to(target_point) < 1.0:
		next_patrol_point()

func chase_behavior(_delta):
	if not target:
		current_state = State.PATROL
		return
	
	var direction = (target.global_position - global_position).normalized()
	velocity.x = direction.x * move_speed * 1.5  # Быстрее при преследовании
	velocity.z = direction.z * move_speed * 1.5
	
	# Поворачиваем к цели
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	
	# Если близко к цели, переходим в режим атаки
	if global_position.distance_to(target.global_position) < 2.0:
		current_state = State.ATTACK
		attack_timer.start()

func attack_behavior(_delta):
	# Останавливаемся для атаки
	velocity.x = 0
	velocity.z = 0

func start_patrol():
	current_state = State.PATROL
	patrol_timer.start()

func next_patrol_point():
	current_patrol_index = (current_patrol_index + 1) % patrol_points.size()
	patrol_timer.start()

func _on_detection_area_entered(body):
	if body.name == "Player" or body.name == "Train":
		target = body
		current_state = State.CHASE
		print("Волк заметил цель: ", body.name)

func _on_detection_area_exited(body):
	if body == target:
		target = null
		current_state = State.PATROL
		print("Волк потерял цель")

func _on_attack_timer_timeout():
	if target and global_position.distance_to(target.global_position) < 3.0:
		# Наносим урон цели
		if target.has_method("take_damage"):
			target.take_damage(attack_damage)
		print("Волк атакует!")
	
	# Возвращаемся к преследованию
	current_state = State.CHASE

func _on_patrol_timer_timeout():
	next_patrol_point()

func take_damage(dmg: int):
	# Волк получает урон
	print("Волк получил урон: ", dmg)
	# Здесь можно добавить анимацию смерти
	queue_free()
