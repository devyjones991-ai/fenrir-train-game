extends RigidBody3D

# Лук - викингское оружие для дистанционного боя

@export var damage = 20
@export var stamina_cost = 10
@export var attack_range = 15.0
@export var arrow_speed = 25.0

var is_equipped = false
var is_drawing = false
var draw_power = 0.0
var max_draw_power = 1.0

@onready var mesh_instance = $MeshInstance3D
@onready var draw_animation = $DrawAnimation
@onready var arrow_spawn = $ArrowSpawn

func _ready():
	setup_bow_mesh()
	setup_animations()
	# Отключаем физику когда экипирован
	set_physics_process(false)

func setup_bow_mesh():
	# Создаем модель лука
	var bow_mesh = create_bow_mesh()
	mesh_instance.mesh = bow_mesh
	
	# Создаем материал для лука
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.4, 0.2)  # Коричневый цвет дерева
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func create_bow_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Основание лука
	vertices.append_array([
		Vector3(-0.05, 0, -0.6),
		Vector3(0.05, 0, -0.6),
		Vector3(0.05, 0, 0.6),
		Vector3(-0.05, 0, 0.6),
		Vector3(-0.05, 0.1, -0.6),
		Vector3(0.05, 0.1, -0.6),
		Vector3(0.05, 0.1, 0.6),
		Vector3(-0.05, 0.1, 0.6)
	])
	
	# Изогнутые концы лука
	vertices.append_array([
		Vector3(-0.08, 0, -0.5),
		Vector3(0.08, 0, -0.5),
		Vector3(-0.1, 0, -0.3),
		Vector3(0.1, 0, -0.3),
		Vector3(-0.08, 0.1, -0.5),
		Vector3(0.08, 0.1, -0.5),
		Vector3(-0.1, 0.1, -0.3),
		Vector3(0.1, 0.1, -0.3)
	])
	
	# Индексы для основания
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для концов
	indices.append_array([8,9,10, 8,10,11, 12,15,14, 12,14,13, 8,12,13, 8,13,9, 9,13,14, 9,14,10, 10,14,15, 10,15,11, 11,15,12, 11,12,8])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_animations():
	# Создаем анимацию натяжения
	var animation = Animation.new()
	var track_index = animation.add_track(Animation.TYPE_ROTATION_3D)
	animation.track_set_path(track_index, NodePath("."))
	
	# Ключевые кадры анимации
	animation.track_insert_key(track_index, 0.0, Quaternion.IDENTITY)
	animation.track_insert_key(track_index, 0.5, Quaternion.from_euler(Vector3(0, 0, 0.3)))
	animation.track_insert_key(track_index, 1.0, Quaternion.IDENTITY)
	
	draw_animation.add_animation("draw", animation)

func equip():
	is_equipped = true
	# Отключаем физику
	set_physics_process(false)
	collision_layer = 0
	collision_mask = 0
	print("Лук экипирован")

func unequip():
	is_equipped = false
	# Включаем физику
	set_physics_process(true)
	collision_layer = 1
	collision_mask = 1
	print("Лук снят")

func start_draw():
	if is_drawing:
		return false
	
	is_drawing = true
	draw_power = 0.0
	
	# Запускаем анимацию натяжения
	draw_animation.play("draw")
	
	print("Натягивание лука начато")
	return true

func update_draw(delta: float):
	if not is_drawing:
		return
	
	# Увеличиваем силу натяжения
	draw_power += delta * 2.0
	draw_power = min(draw_power, max_draw_power)

func release_draw():
	if not is_drawing:
		return false
	
	is_drawing = false
	
	# Стреляем стрелой
	shoot_arrow()
	
	# Сбрасываем силу натяжения
	draw_power = 0.0
	
	print("Выстрел из лука")
	return true

func shoot_arrow():
	# Создаем стрелу
	var arrow_scene = preload("res://scenes/weapons/arrow.tscn")
	var arrow = arrow_scene.instantiate()
	
	# Позиционируем стрелу
	arrow.global_position = arrow_spawn.global_position
	
	# Направляем стрелу
	var player = get_tree().get_first_node_in_group("player")
	if player:
		var direction = -player.transform.basis.z
		arrow.setup_arrow(direction, arrow_speed * draw_power, damage)
	
	# Добавляем стрелу в мир
	get_tree().current_scene.add_child(arrow)

