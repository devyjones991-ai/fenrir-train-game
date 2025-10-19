extends RigidBody3D

# Копьё - викингское оружие для дальнего боя и метания

@export var damage = 30
@export var stamina_cost = 20
@export var attack_range = 3.5
@export var throw_force = 15.0

var is_equipped = false
var is_attacking = false
var is_thrown = false

@onready var mesh_instance = $MeshInstance3D
@onready var thrust_animation = $ThrustAnimation

func _ready():
	setup_spear_mesh()
	setup_animations()
	# Отключаем физику когда экипирован
	set_physics_process(false)

func setup_spear_mesh():
	# Создаем модель копья
	var spear_mesh = create_spear_mesh()
	mesh_instance.mesh = spear_mesh
	
	# Создаем материал для копья
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.4, 0.2)  # Коричневый цвет дерева
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func create_spear_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Древко копья
	vertices.append_array([
		Vector3(-0.02, 0, -1),
		Vector3(0.02, 0, -1),
		Vector3(0.02, 0, 1),
		Vector3(-0.02, 0, 1),
		Vector3(-0.02, 0.04, -1),
		Vector3(0.02, 0.04, -1),
		Vector3(0.02, 0.04, 1),
		Vector3(-0.02, 0.04, 1)
	])
	
	# Наконечник копья
	vertices.append_array([
		Vector3(-0.05, 0, 0.8),
		Vector3(0.05, 0, 0.8),
		Vector3(0, 0, 1.2),
		Vector3(-0.05, 0.04, 0.8),
		Vector3(0.05, 0.04, 0.8),
		Vector3(0, 0.04, 1.2)
	])
	
	# Индексы для древка
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для наконечника
	indices.append_array([8,9,11, 8,11,10, 12,15,14, 12,14,13, 8,12,13, 8,13,9, 9,13,14, 9,14,11, 11,14,15, 11,15,10, 10,15,12, 10,12,8])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_animations():
	# Создаем анимацию укола
	var animation = Animation.new()
	var track_index = animation.add_track(Animation.TYPE_POSITION_3D)
	animation.track_set_path(track_index, NodePath("."))
	
	# Ключевые кадры анимации
	animation.track_insert_key(track_index, 0.0, Vector3.ZERO)
	animation.track_insert_key(track_index, 0.2, Vector3(0, 0, -0.5))
	animation.track_insert_key(track_index, 0.4, Vector3.ZERO)
	
	thrust_animation.add_animation("thrust", animation)

func equip():
	is_equipped = true
	# Отключаем физику
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	print("Копьё экипировано")

func unequip():
	is_equipped = false
	# Включаем физику
	set_physics_process(true)
	collision_layer = 1
	collision_mask = 1
	print("Копьё снято")

func attack():
	if is_attacking:
		return false
	
	is_attacking = true
	
	# Запускаем анимацию
	thrust_animation.play("thrust")
	
	# Создаем область атаки
	create_attack_area()
	
	# Завершаем атаку через время анимации
	await get_tree().create_timer(0.4).timeout
	is_attacking = false
	
	return true

func throw():
	if is_thrown:
		return false
	
	is_thrown = true
	is_equipped = false
	
	# Включаем физику для метания
	set_physics_process(true)
	collision_layer = 1
	collision_mask = 1
	
	# Применяем силу для метания
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var direction = -player.transform.basis.z
		apply_central_impulse(direction * throw_force)
	
	print("Копьё брошено")
	return true

func create_attack_area():
	var attack_area = Area3D.new()
	var collision_shape = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(0.5, 0.5, attack_range)
	collision_shape.shape = box_shape
	attack_area.add_child(collision_shape)
	
	# Позиционируем перед игроком
	attack_area.position = Vector3(0, 0, -attack_range/2)
	add_child(attack_area)
	
	# Проверяем попадания
	await get_tree().create_timer(0.1).timeout
	var bodies = attack_area.get_overlapping_bodies()
	for body in bodies:
		if body.is_in_group("enemy"):
			deal_damage_to_enemy(body)
	
	attack_area.queue_free()

func deal_damage_to_enemy(enemy: Node):
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage)
		print("Копьё нанесло урон: ", damage)

