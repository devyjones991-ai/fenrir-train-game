extends RigidBody3D

# Стрела - снаряд для лука

@export var damage = 20
@export var speed = 25.0
@export var lifetime = 5.0

var direction = Vector3.FORWARD
var velocity = Vector3.ZERO
var has_hit = false

@onready var mesh_instance = $MeshInstance3D
@onready var lifetime_timer = $LifetimeTimer

func _ready():
	setup_arrow_mesh()
	setup_arrow_physics()
	
	# Запускаем таймер жизни
	lifetime_timer.timeout.connect(_on_lifetime_timeout)
	lifetime_timer.start()

func setup_arrow_mesh():
	# Создаем модель стрелы
	var arrow_mesh = create_arrow_mesh()
	mesh_instance.mesh = arrow_mesh
	
	# Создаем материал для стрелы
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.4, 0.2)  # Коричневый цвет дерева
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func create_arrow_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Древко стрелы
	vertices.append_array([
		Vector3(-0.01, 0, -0.4),
		Vector3(0.01, 0, -0.4),
		Vector3(0.01, 0, 0.4),
		Vector3(-0.01, 0, 0.4),
		Vector3(-0.01, 0.02, -0.4),
		Vector3(0.01, 0.02, -0.4),
		Vector3(0.01, 0.02, 0.4),
		Vector3(-0.01, 0.02, 0.4)
	])
	
	# Наконечник стрелы
	vertices.append_array([
		Vector3(-0.02, 0, 0.3),
		Vector3(0.02, 0, 0.3),
		Vector3(0, 0, 0.5),
		Vector3(-0.02, 0.02, 0.3),
		Vector3(0.02, 0.02, 0.3),
		Vector3(0, 0.02, 0.5)
	])
	
	# Перья стрелы
	vertices.append_array([
		Vector3(-0.03, 0, -0.3),
		Vector3(0.03, 0, -0.3),
		Vector3(0, 0, -0.5),
		Vector3(-0.03, 0.02, -0.3),
		Vector3(0.03, 0.02, -0.3),
		Vector3(0, 0.02, -0.5)
	])
	
	# Индексы для древка
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для наконечника
	indices.append_array([8,9,11, 8,11,10, 12,15,14, 12,14,13, 8,12,13, 8,13,9, 9,13,14, 9,14,11, 11,14,15, 11,15,10, 10,15,12, 10,12,8])
	
	# Индексы для перьев
	indices.append_array([16,17,19, 16,19,18, 20,23,22, 20,22,21, 16,20,21, 16,21,17, 17,21,22, 17,22,19, 19,22,23, 19,23,18, 18,23,20, 18,20,16])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_arrow_physics():
	# Настраиваем физику стрелы
	gravity_scale = 0.5  # Меньшая гравитация для лучшего полета
	linear_damping = 0.1
	angular_damping = 0.1

func setup_arrow(direction: Vector3, speed: float, damage: float):
	self.direction = direction.normalized()
	self.speed = speed
	self.damage = damage
	
	# Применяем начальную скорость
	velocity = direction * speed
	apply_central_impulse(velocity)
	
	# Поворачиваем стрелу в направлении полета
	look_at(global_position + direction, Vector3.UP)

func _physics_process(delta):
	if has_hit:
		return
	
	# Обновляем поворот стрелы в направлении движения
	if linear_velocity.length() > 0.1:
		look_at(global_position + linear_velocity.normalized(), Vector3.UP)

func _on_body_entered(body):
	if has_hit:
		return
	
	has_hit = true
	
	# Останавливаем стрелу
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	
	# Наносим урон если попали во врага
	if body.is_in_group("enemy"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
			print("Стрела попала во врага! Урон: ", damage)
	
	# Прикрепляем стрелу к объекту
	if body.has_method("add_child"):
		body.add_child(self)
		global_position = body.global_position
	
	# Удаляем стрелу через время
	await get_tree().create_timer(2.0).timeout
	queue_free()

func _on_lifetime_timeout():
	# Удаляем стрелу по истечении времени жизни
	queue_free()

