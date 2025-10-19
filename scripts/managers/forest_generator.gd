extends Node3D

# Генератор леса в стиле Valheim
# Создает процедурно расположенные деревья, камни и руны

@export var forest_size = 200.0
@export var tree_density = 0.3
@export var stone_density = 0.1
@export var rune_tree_chance = 0.05

var noise: FastNoiseLite
var tree_scenes = []
var stone_scenes = []

func _ready():
	setup_noise()
	load_tree_scenes()
	load_stone_scenes()
	generate_forest()

func setup_noise():
	# Настраиваем шум для естественного расположения объектов
	noise = FastNoiseLite.new()
	noise.seed = randi()
	noise.frequency = 0.01
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

func load_tree_scenes():
	# Загружаем сцены деревьев (пока создаем простые меши)
	tree_scenes = [
		"pine_tree",
		"oak_tree", 
		"ancient_tree"
	]

func load_stone_scenes():
	# Загружаем сцены камней
	stone_scenes = [
		"boulder",
		"rune_stone"
	]

func generate_forest():
	print("Генерируем лес...")
	
	# Очищаем существующие объекты
	for child in get_children():
		if child.name.begins_with("Tree_") or child.name.begins_with("Stone_"):
			child.queue_free()
	
	# Генерируем деревья
	generate_trees()
	
	# Генерируем камни
	generate_stones()
	
	print("Лес сгенерирован!")

func generate_trees():
	var tree_count = int(forest_size * forest_size * tree_density / 100)
	
	for i in range(tree_count):
		var pos = get_random_forest_position()
		
		# Проверяем, не слишком ли близко к рельсам
		if abs(pos.z) < 5.0:
			continue
		
		# Выбираем тип дерева
		var tree_type = choose_tree_type(pos)
		create_tree(pos, tree_type)

func generate_stones():
	var stone_count = int(forest_size * forest_size * stone_density / 100)
	
	for i in range(stone_count):
		var pos = get_random_forest_position()
		
		# Проверяем, не слишком ли близко к рельсам
		if abs(pos.z) < 3.0:
			continue
		
		# Выбираем тип камня
		var stone_type = choose_stone_type(pos)
		create_stone(pos, stone_type)

func get_random_forest_position() -> Vector3:
	var x = randf_range(-forest_size/2, forest_size/2)
	var z = randf_range(-forest_size/2, forest_size/2)
	return Vector3(x, 0, z)

func choose_tree_type(pos: Vector3) -> String:
	var noise_value = noise.get_noise_2d(pos.x, pos.z)
	
	# Древние деревья с рунами в особых местах
	if randf() < rune_tree_chance:
		return "ancient_tree"
	
	# Обычные деревья
	if noise_value > 0.2:
		return "pine_tree"
	else:
		return "oak_tree"

func choose_stone_type(_pos: Vector3) -> String:
	# 20% шанс на рунический камень
	if randf() < 0.2:
		return "rune_stone"
	else:
		return "boulder"

func create_tree(pos: Vector3, tree_type: String):
	var tree = create_tree_mesh(tree_type)
	tree.position = pos
	tree.name = "Tree_" + str(get_child_count())
	add_child(tree)

func create_stone(pos: Vector3, stone_type: String):
	var stone = create_stone_mesh(stone_type)
	stone.position = pos
	stone.name = "Stone_" + str(get_child_count())
	add_child(stone)

func create_tree_mesh(tree_type: String) -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	var material = StandardMaterial3D.new()
	
	match tree_type:
		"pine_tree":
			mesh_instance.mesh = create_pine_mesh()
			material.albedo_color = Color(0.2, 0.4, 0.2)  # Темно-зеленый
		"oak_tree":
			mesh_instance.mesh = create_oak_mesh()
			material.albedo_color = Color(0.3, 0.5, 0.2)  # Зеленый
		"ancient_tree":
			mesh_instance.mesh = create_ancient_mesh()
			material.albedo_color = Color(0.1, 0.2, 0.1)  # Очень темный
			# Добавляем свечение для рун
			material.emission = Color(0.1, 0.3, 0.5, 0.3)
			material.emission_enabled = true
	
	material.roughness = 0.9
	material.metallic = 0.0
	mesh_instance.material_override = material
	
	return mesh_instance

func create_stone_mesh(stone_type: String) -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	var material = StandardMaterial3D.new()
	
	match stone_type:
		"boulder":
			mesh_instance.mesh = create_boulder_mesh()
			material.albedo_color = Color(0.4, 0.4, 0.4)  # Серый
		"rune_stone":
			mesh_instance.mesh = create_rune_stone_mesh()
			material.albedo_color = Color(0.3, 0.3, 0.3)  # Темно-серый
			# Добавляем свечение рун
			material.emission = Color(0.8, 0.6, 0.2, 0.5)
			material.emission_enabled = true
	
	material.roughness = 0.8
	material.metallic = 0.1
	mesh_instance.material_override = material
	
	return mesh_instance

func create_pine_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Простая low-poly сосна
	# Ствол
	vertices.append_array([
		Vector3(-0.1, 0, -0.1),
		Vector3(0.1, 0, -0.1),
		Vector3(0.1, 0, 0.1),
		Vector3(-0.1, 0, 0.1),
		Vector3(-0.1, 2, -0.1),
		Vector3(0.1, 2, -0.1),
		Vector3(0.1, 2, 0.1),
		Vector3(-0.1, 2, 0.1)
	])
	
	# Крона (пирамида)
	vertices.append_array([
		Vector3(0, 3, 0),      # Верхушка
		Vector3(-0.8, 2, -0.8), # Основание
		Vector3(0.8, 2, -0.8),
		Vector3(0.8, 2, 0.8),
		Vector3(-0.8, 2, 0.8)
	])
	
	# Индексы для ствола
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для кроны
	indices.append_array([8,9,10, 8,10,11, 8,11,12, 8,12,13, 8,13,9])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_oak_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Простой дуб - более округлая крона
	# Ствол
	vertices.append_array([
		Vector3(-0.15, 0, -0.15),
		Vector3(0.15, 0, -0.15),
		Vector3(0.15, 0, 0.15),
		Vector3(-0.15, 0, 0.15),
		Vector3(-0.15, 1.5, -0.15),
		Vector3(0.15, 1.5, -0.15),
		Vector3(0.15, 1.5, 0.15),
		Vector3(-0.15, 1.5, 0.15)
	])
	
	# Крона (сфера)
	vertices.append_array([
		Vector3(0, 2.5, 0),      # Центр
		Vector3(-1, 1.5, -1),    # Основание
		Vector3(1, 1.5, -1),
		Vector3(1, 1.5, 1),
		Vector3(-1, 1.5, 1),
		Vector3(0, 3, 0)         # Верх
	])
	
	# Индексы для ствола
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для кроны
	indices.append_array([8,9,10, 8,10,11, 8,11,12, 8,12,13, 8,13,9, 9,13,14, 10,9,14, 11,10,14, 12,11,14, 13,12,14])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_ancient_mesh() -> ArrayMesh:
	# Древнее дерево с рунами - более сложная форма
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Большой ствол с рунами
	vertices.append_array([
		Vector3(-0.2, 0, -0.2),
		Vector3(0.2, 0, -0.2),
		Vector3(0.2, 0, 0.2),
		Vector3(-0.2, 0, 0.2),
		Vector3(-0.2, 3, -0.2),
		Vector3(0.2, 3, -0.2),
		Vector3(0.2, 3, 0.2),
		Vector3(-0.2, 3, 0.2)
	])
	
	# Массивная крона
	vertices.append_array([
		Vector3(0, 4, 0),        # Верхушка
		Vector3(-1.5, 3, -1.5),  # Основание
		Vector3(1.5, 3, -1.5),
		Vector3(1.5, 3, 1.5),
		Vector3(-1.5, 3, 1.5)
	])
	
	# Индексы для ствола
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для кроны
	indices.append_array([8,9,10, 8,10,11, 8,11,12, 8,12,13, 8,13,9])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_boulder_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Простой валун
	vertices.append_array([
		Vector3(-0.5, 0, -0.5),
		Vector3(0.5, 0, -0.5),
		Vector3(0.5, 0, 0.5),
		Vector3(-0.5, 0, 0.5),
		Vector3(-0.3, 0.8, -0.3),
		Vector3(0.3, 0.8, -0.3),
		Vector3(0.3, 0.8, 0.3),
		Vector3(-0.3, 0.8, 0.3)
	])
	
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_rune_stone_mesh() -> ArrayMesh:
	# Камень с рунами - более детализированный
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Основание камня
	vertices.append_array([
		Vector3(-0.6, 0, -0.6),
		Vector3(0.6, 0, -0.6),
		Vector3(0.6, 0, 0.6),
		Vector3(-0.6, 0, 0.6),
		Vector3(-0.4, 1.2, -0.4),
		Vector3(0.4, 1.2, -0.4),
		Vector3(0.4, 1.2, 0.4),
		Vector3(-0.4, 1.2, 0.4)
	])
	
	# Рунические выступы
	vertices.append_array([
		Vector3(0, 1.5, 0),      # Центральный выступ
		Vector3(-0.2, 1.3, 0),   # Руна слева
		Vector3(0.2, 1.3, 0)     # Руна справа
	])
	
	# Индексы для основания
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для рун
	indices.append_array([8,9,10, 8,10,11, 8,11,12, 8,12,13, 8,13,9])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh
