extends RigidBody3D

# Движение поезда по рельсам
# Поезд движется по прямой линии с заданной скоростью

@export var train_speed = 10.0
@export var max_distance = 200.0  # Максимальное расстояние, которое проедет поезд
@export var max_health = 300.0

var start_position: Vector3
var is_moving = false
var direction = Vector3.FORWARD
var current_health = 300.0
var is_destroyed = false

func _ready():
	start_position = global_position
	setup_train_mesh()
	add_to_group("train")
	# Начинаем движение через 2 секунды после загрузки
	await get_tree().create_timer(2.0).timeout
	start_movement()

func setup_train_mesh():
	# Создаем стимпанк-модель поезда
	var mesh_instance = $MeshInstance3D
	var train_mesh = create_steampunk_train_mesh()
	mesh_instance.mesh = train_mesh
	
	# Создаем материал для поезда
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.2, 0.1)  # Ржавый металл
	material.metallic = 0.7
	material.roughness = 0.6
	mesh_instance.material_override = material
	
	# Настраиваем колеса и детали
	setup_wheels()
	setup_train_details()

func create_steampunk_train_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Основной корпус паровоза
	vertices.append_array([
		Vector3(-1, 0, -4),
		Vector3(1, 0, -4),
		Vector3(1, 0, 4),
		Vector3(-1, 0, 4),
		Vector3(-1, 2, -4),
		Vector3(1, 2, -4),
		Vector3(1, 2, 4),
		Vector3(-1, 2, 4)
	])
	
	# Труба паровоза
	vertices.append_array([
		Vector3(-0.3, 2, -3),
		Vector3(0.3, 2, -3),
		Vector3(0.3, 2, -2),
		Vector3(-0.3, 2, -2),
		Vector3(-0.2, 3.5, -2.5),
		Vector3(0.2, 3.5, -2.5),
		Vector3(0.2, 3.5, -2.5),
		Vector3(-0.2, 3.5, -2.5)
	])
	
	# Кабина машиниста
	vertices.append_array([
		Vector3(-0.8, 2, 2),
		Vector3(0.8, 2, 2),
		Vector3(0.8, 2, 4),
		Vector3(-0.8, 2, 4),
		Vector3(-0.8, 3, 2),
		Vector3(0.8, 3, 2),
		Vector3(0.8, 3, 4),
		Vector3(-0.8, 3, 4)
	])
	
	# Индексы для корпуса
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для трубы
	indices.append_array([8,9,10, 8,10,11, 12,15,14, 12,14,13, 8,12,13, 8,13,9, 9,13,14, 9,14,10, 10,14,15, 10,15,11, 11,15,12, 11,12,8])
	
	# Индексы для кабины
	indices.append_array([16,17,18, 16,18,19, 20,23,22, 20,22,21, 16,20,21, 16,21,17, 17,21,22, 17,22,18, 18,22,23, 18,23,19, 19,23,20, 19,20,16])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_wheels():
	# Создаем стимпанк колеса
	var wheel_material = StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.2, 0.2, 0.2)
	wheel_material.metallic = 0.9
	wheel_material.roughness = 0.3
	
	for wheel in $Wheels.get_children():
		var wheel_mesh = CylinderMesh.new()
		wheel_mesh.height = 0.3
		wheel_mesh.top_radius = 0.4
		wheel_mesh.bottom_radius = 0.4
		wheel.mesh = wheel_mesh
		wheel.material_override = wheel_material

func setup_train_details():
	# Добавляем дым из трубы
	var smoke_particles = GPUParticles3D.new()
	smoke_particles.position = Vector3(0, 3.5, -2.5)
	smoke_particles.amount = 50
	smoke_particles.lifetime = 4.0
	smoke_particles.emitting = true
	# Настраиваем правильные свойства для частиц
	smoke_particles.process_material = create_smoke_material()
	add_child(smoke_particles)
	
	# Добавляем искры от колес
	var spark_particles = GPUParticles3D.new()
	spark_particles.position = Vector3(0, 0, 0)
	spark_particles.amount = 20
	spark_particles.lifetime = 1.0
	spark_particles.emitting = true
	# Настраиваем правильные свойства для частиц
	spark_particles.process_material = create_spark_material()
	add_child(spark_particles)

func create_smoke_material() -> ParticleProcessMaterial:
	var material = ParticleProcessMaterial.new()
	material.direction = Vector3(0, 1, 0)
	material.initial_velocity_min = 2.0
	material.initial_velocity_max = 4.0
	material.gravity = Vector3(0, -1, 0)
	return material

func create_spark_material() -> ParticleProcessMaterial:
	var material = ParticleProcessMaterial.new()
	material.direction = Vector3(0, 1, 0)
	material.initial_velocity_min = 1.0
	material.initial_velocity_max = 3.0
	material.gravity = Vector3(0, -2, 0)
	return material

func start_movement():
	is_moving = true
	print("Поезд начинает движение!")
	# Здесь можно добавить звук поезда

func _physics_process(delta):
	if is_destroyed:
		return
		
	if is_moving:
		# Движение по прямой линии
		var movement = direction * train_speed * delta
		global_position += movement
		
		# Проверяем, не уехал ли поезд слишком далеко
		var distance_traveled = global_position.distance_to(start_position)
		if distance_traveled > max_distance:
			# Поезд уехал за пределы карты - перезапускаем
			reset_position()
	
	# Обновляем здоровье поезда
	update_health_display()

func reset_position():
	global_position = start_position
	# Останавливаемся на 5 секунд перед следующим рейсом
	is_moving = false
	print("Поезд вернулся на станцию")
	await get_tree().create_timer(5.0).timeout
	start_movement()

func stop_train():
	# Остановка поезда (например, при атаке)
	is_moving = false
	print("Поезд остановлен!")

func resume_train():
	# Возобновление движения
	is_moving = true
	print("Поезд возобновил движение!")

func get_train_speed() -> float:
	return train_speed if is_moving else 0.0

func take_damage(damage: float):
	if is_destroyed:
		return
	
	current_health -= damage
	print("Поезд получил урон: ", damage, " HP: ", current_health)
	
	if current_health <= 0:
		destroy_train()

func destroy_train():
	is_destroyed = true
	is_moving = false
	visible = false
	collision_layer = 0
	collision_mask = 0
	
	print("Поезд уничтожен! Game Over!")
	
	# Здесь можно добавить экран Game Over

func repair_train(repair_amount: float):
	if is_destroyed:
		return
	
	current_health = min(current_health + repair_amount, max_health)
	print("Поезд отремонтирован на ", repair_amount, " HP: ", current_health)

func update_health_display():
	# Обновляем визуальное состояние поезда в зависимости от здоровья
	var health_percentage = current_health / max_health
	
	# Изменяем цвет материала в зависимости от повреждений
	var mesh_instance = $MeshInstance3D
	if mesh_instance and mesh_instance.material_override:
		var material = mesh_instance.material_override
		if health_percentage > 0.7:
			material.albedo_color = Color(0.3, 0.2, 0.1)  # Нормальный цвет
		elif health_percentage > 0.3:
			material.albedo_color = Color(0.4, 0.2, 0.1)  # Поврежден
		else:
			material.albedo_color = Color(0.5, 0.1, 0.1)  # Критически поврежден

func get_health_percentage() -> float:
	return current_health / max_health
