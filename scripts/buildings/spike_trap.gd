extends StaticBody3D

# Ловушка-шипы - наносит урон врагам

@export var max_health = 30.0
var current_health = 30.0
var is_destroyed = false
var is_triggered = false
var damage = 25.0
var trigger_cooldown = 3.0
var last_trigger_time = 0.0

@onready var spikes = $Spikes
@onready var trigger_area = $TriggerArea

func _ready():
	current_health = max_health
	setup_trap_mesh()
	setup_trigger()

func setup_trap_mesh():
	# Создаем модель ловушки
	var mesh_instance = $MeshInstance3D
	var trap_mesh = BoxMesh.new()
	trap_mesh.size = Vector3(1, 0.1, 1)
	mesh_instance.mesh = trap_mesh
	
	# Создаем материал для ловушки
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.2, 0.1)  # Темно-коричневый
	material.roughness = 0.9
	material.metallic = 0.0
	mesh_instance.material_override = material
	
	# Создаем шипы
	setup_spikes()

func setup_spikes():
	# Создаем модель шипов
	var spike_mesh = create_spike_mesh()
	spikes.mesh = spike_mesh
	
	var spike_material = StandardMaterial3D.new()
	spike_material.albedo_color = Color(0.2, 0.2, 0.2)  # Серый металл
	spike_material.metallic = 0.8
	spike_material.roughness = 0.3
	spikes.material_override = spike_material

func create_spike_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Создаем несколько шипов
	for i in range(9):  # 3x3 сетка шипов
		var x = (i % 3 - 1) * 0.3
		var z = (i / 3.0 - 1) * 0.3
		
		# Основание шипа
		vertices.append_array([
			Vector3(x - 0.05, 0, z - 0.05),
			Vector3(x + 0.05, 0, z - 0.05),
			Vector3(x + 0.05, 0, z + 0.05),
			Vector3(x - 0.05, 0, z + 0.05)
		])
		
		# Верхушка шипа
		vertices.append(Vector3(x, 0.4, z))
		
		# Индексы для шипа
		var base_index = i * 4
		var top_index = i * 4 + 4
		indices.append_array([
			base_index, base_index + 1, top_index,
			base_index + 1, base_index + 2, top_index,
			base_index + 2, base_index + 3, top_index,
			base_index + 3, base_index, top_index
		])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_trigger():
	# Настраиваем зону срабатывания
	trigger_area.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("enemy") and not is_triggered:
		trigger_trap(body)

func trigger_trap(target):
	var current_time = Time.get_time_dict_from_system()
	var time_since_last_trigger = current_time.second - last_trigger_time
	
	if time_since_last_trigger < trigger_cooldown:
		return
	
	is_triggered = true
	last_trigger_time = current_time.second
	
	# Наносим урон цели
	if target.has_method("take_damage"):
		target.take_damage(damage)
		print("Ловушка сработала! Урон: ", damage)
	
	# Анимация срабатывания (пока просто поднимаем шипы)
	spikes.position.y = 0.1
	
	# Возвращаем шипы в исходное положение через 0.5 секунды
	await get_tree().create_timer(0.5).timeout
	spikes.position.y = 0.3
	is_triggered = false

func take_damage(dmg: float):
	if is_destroyed:
		return
	
	current_health -= dmg
	if current_health <= 0:
		destroy_trap()

func destroy_trap():
	is_destroyed = true
	visible = false
	collision_layer = 0
	print("Ловушка-шипы разрушена")
