extends Node3D

# Менеджер железной дороги
# Создает визуальные рельсы, шпалы и столбы контактной сети

@export var railway_length = 200.0
@export var rail_spacing = 1.435  # Стандартная ширина колеи
@export var sleeper_spacing = 0.6  # Расстояние между шпалами

var rail_material: StandardMaterial3D
var sleeper_material: StandardMaterial3D
var pole_material: StandardMaterial3D

func _ready():
	setup_materials()
	generate_railway()

func setup_materials():
	# Материал для рельс (темный металл)
	rail_material = StandardMaterial3D.new()
	rail_material.albedo_color = Color(0.1, 0.1, 0.1)
	rail_material.metallic = 0.9
	rail_material.roughness = 0.2
	
	# Материал для шпал (дерево)
	sleeper_material = StandardMaterial3D.new()
	sleeper_material.albedo_color = Color(0.4, 0.3, 0.2)
	sleeper_material.metallic = 0.0
	sleeper_material.roughness = 0.8
	
	# Материал для столбов (ржавый металл)
	pole_material = StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.3, 0.2, 0.1)
	pole_material.metallic = 0.7
	pole_material.roughness = 0.6

func generate_railway():
	print("Генерируем железную дорогу...")
	
	# Очищаем существующие объекты
	for child in get_children():
		if child.name.begins_with("Rail_") or child.name.begins_with("Sleeper_") or child.name.begins_with("Pole_"):
			child.queue_free()
	
	# Генерируем рельсы
	generate_rails()
	
	# Генерируем шпалы
	generate_sleepers()
	
	# Генерируем столбы контактной сети
	generate_poles()
	
	print("Железная дорога сгенерирована!")

func generate_rails():
	# Левый рельс
	var left_rail = create_rail_mesh()
	left_rail.position = Vector3(-rail_spacing/2, 0.1, 0)
	left_rail.name = "Rail_Left"
	left_rail.material_override = rail_material
	add_child(left_rail)
	
	# Правый рельс
	var right_rail = create_rail_mesh()
	right_rail.position = Vector3(rail_spacing/2, 0.1, 0)
	right_rail.name = "Rail_Right"
	right_rail.material_override = rail_material
	add_child(right_rail)

func generate_sleepers():
	var sleeper_count = int(railway_length / sleeper_spacing)
	
	for i in range(sleeper_count):
		var z_pos = -railway_length/2 + i * sleeper_spacing
		var sleeper = create_sleeper_mesh()
		sleeper.position = Vector3(0, 0, z_pos)
		sleeper.name = "Sleeper_" + str(i)
		sleeper.material_override = sleeper_material
		add_child(sleeper)

func generate_poles():
	var pole_count = int(railway_length / 20.0)  # Столб каждые 20 метров
	
	for i in range(pole_count):
		var z_pos = -railway_length/2 + i * 20.0
		var pole = create_pole_mesh()
		pole.position = Vector3(0, 0, z_pos)
		pole.name = "Pole_" + str(i)
		pole.material_override = pole_material
		add_child(pole)

func create_rail_mesh() -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	var rail_mesh = BoxMesh.new()
	rail_mesh.size = Vector3(0.1, 0.15, railway_length)
	mesh_instance.mesh = rail_mesh
	return mesh_instance

func create_sleeper_mesh() -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	var sleeper_mesh = BoxMesh.new()
	sleeper_mesh.size = Vector3(2.5, 0.2, 0.25)
	mesh_instance.mesh = sleeper_mesh
	return mesh_instance

func create_pole_mesh() -> MeshInstance3D:
	var mesh_instance = MeshInstance3D.new()
	var pole_mesh = CylinderMesh.new()
	pole_mesh.height = 6.0
	pole_mesh.top_radius = 0.1
	pole_mesh.bottom_radius = 0.15
	mesh_instance.mesh = pole_mesh
	mesh_instance.position.y = 3.0  # Поднимаем столб
	
	# Добавляем поперечную балку для контактной сети
	var crossbar = MeshInstance3D.new()
	var crossbar_mesh = BoxMesh.new()
	crossbar_mesh.size = Vector3(4.0, 0.1, 0.1)
	crossbar.mesh = crossbar_mesh
	crossbar.position = Vector3(0, 1, 0)
	mesh_instance.add_child(crossbar)
	
	return mesh_instance

func get_railway_damage_at_position(_z_pos: float) -> float:
	# Возвращает уровень повреждения рельс в данной позиции
	# 0.0 = нет повреждений, 1.0 = полностью разрушено
	# Пока возвращаем случайные значения для демонстрации
	return randf() * 0.3

func repair_railway_at_position(z_pos: float, repair_amount: float):
	# Восстанавливает рельсы в данной позиции
	print("Ремонтируем рельсы в позиции: ", z_pos, " на ", repair_amount)
	# Здесь будет логика восстановления визуального состояния
