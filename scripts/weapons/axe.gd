extends RigidBody3D

# Топор - викингское оружие для ближнего боя и рубки деревьев

@export var damage = 25
@export var stamina_cost = 15
@export var attack_range = 2.0
@export var chop_power = 50.0

var is_equipped = false
var is_attacking = false

@onready var mesh_instance = $MeshInstance3D
@onready var swing_animation = $SwingAnimation

func _ready():
	setup_axe_mesh()
	setup_animations()
	# Отключаем физику когда экипирован
	set_physics_process(false)

func setup_axe_mesh():
	# Создаем модель топора
	var axe_mesh = create_axe_mesh()
	mesh_instance.mesh = axe_mesh
	
	# Создаем материал для топора
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.4, 0.2)  # Коричневый цвет дерева
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func create_axe_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Рукоять топора
	vertices.append_array([
		Vector3(-0.05, 0, -0.4),
		Vector3(0.05, 0, -0.4),
		Vector3(0.05, 0, 0.4),
		Vector3(-0.05, 0, 0.4),
		Vector3(-0.05, 0.1, -0.4),
		Vector3(0.05, 0.1, -0.4),
		Vector3(0.05, 0.1, 0.4),
		Vector3(-0.05, 0.1, 0.4)
	])
	
	# Лезвие топора
	vertices.append_array([
		Vector3(-0.1, 0, 0.3),
		Vector3(0.1, 0, 0.3),
		Vector3(0.15, 0, 0.5),
		Vector3(-0.15, 0, 0.5),
		Vector3(-0.1, 0.1, 0.3),
		Vector3(0.1, 0.1, 0.3),
		Vector3(0.15, 0.1, 0.5),
		Vector3(-0.15, 0.1, 0.5)
	])
	
	# Индексы для рукояти
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для лезвия
	indices.append_array([8,9,10, 8,10,11, 12,15,14, 12,14,13, 8,12,13, 8,13,9, 9,13,14, 9,14,10, 10,14,15, 10,15,11, 11,15,12, 11,12,8])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_animations():
	# Создаем анимацию взмаха топором
	var animation = Animation.new()
	var track_index = animation.add_track(Animation.TYPE_ROTATION_3D)
	animation.track_set_path(track_index, NodePath("."))
	
	# Ключевые кадры анимации
	animation.track_insert_key(track_index, 0.0, Quaternion.IDENTITY)
	animation.track_insert_key(track_index, 0.2, Quaternion.from_euler(Vector3(0, 0, -1.5)))
	animation.track_insert_key(track_index, 0.4, Quaternion.IDENTITY)
	
	swing_animation.add_animation("swing", animation)

func equip():
	is_equipped = true
	# Отключаем физику
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	print("Топор экипирован")

func unequip():
	is_equipped = false
	# Включаем физику
	set_physics_process(true)
	collision_layer = 1
	collision_mask = 1
	print("Топор снят")

func attack():
	if is_attacking:
		return false
	
	is_attacking = true
	
	# Запускаем анимацию
	swing_animation.play("swing")
	
	# Создаем область атаки
	create_attack_area()
	
	# Завершаем атаку через время анимации
	await get_tree().create_timer(0.4).timeout
	is_attacking = false
	
	return true

func create_attack_area():
	var attack_area = Area3D.new()
	var collision_shape = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(1, 1, attack_range)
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
		elif body.is_in_group("tree"):
			chop_tree(body)
	
	attack_area.queue_free()

func deal_damage_to_enemy(enemy: Node):
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage)
		print("Топор нанес урон: ", damage)

func chop_tree(tree: Node):
	if tree.has_method("chop"):
		tree.chop()
		print("Топор срубил дерево")

