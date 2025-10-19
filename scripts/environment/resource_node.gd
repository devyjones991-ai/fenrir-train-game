extends StaticBody3D

# Узел ресурса - интерактивный объект для сбора материалов
# Дерево, металлолом, электроника

@export var resource_type: String = "wood"
@export var amount: int = 1
@export var respawn_time: float = 30.0  # Время до респавна в секундах

@onready var highlight = $Highlight
@onready var interaction_area = $InteractionArea

var is_highlighted = false
var can_collect = true

func _ready():
	# Настраиваем внешний вид в зависимости от типа ресурса
	setup_appearance()
	
	# Подключаем сигналы для подсветки
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

func setup_appearance():
	# Настраиваем цвет и форму в зависимости от типа ресурса
	var mesh_instance = $MeshInstance3D
	var material = StandardMaterial3D.new()
	
	match resource_type:
		"wood":
			# Дерево - коричневый цилиндр
			material.albedo_color = Color(0.6, 0.4, 0.2)
			mesh_instance.mesh = CylinderMesh.new()
		"metal":
			# Металл - серый куб
			material.albedo_color = Color(0.5, 0.5, 0.5)
			mesh_instance.mesh = BoxMesh.new()
		"stone":
			# Камень - серый валун
			material.albedo_color = Color(0.4, 0.4, 0.4)
			mesh_instance.mesh = create_boulder_mesh()
		"electronics":
			# Электроника - синий куб
			material.albedo_color = Color(0.2, 0.4, 0.8)
			mesh_instance.mesh = BoxMesh.new()
		"wolf_leather":
			# Кожа волка - коричневая шкура
			material.albedo_color = Color(0.4, 0.3, 0.2)
			mesh_instance.mesh = create_skin_mesh()
		"feathers":
			# Перья - белые перья
			material.albedo_color = Color(0.9, 0.9, 0.9)
			mesh_instance.mesh = create_feather_mesh()
		"string":
			# Верёвка - коричневая верёвка
			material.albedo_color = Color(0.5, 0.4, 0.3)
			mesh_instance.mesh = create_string_mesh()
	
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func create_boulder_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Простой валун
	vertices.append_array([
		Vector3(-0.3, 0, -0.3),
		Vector3(0.3, 0, -0.3),
		Vector3(0.3, 0, 0.3),
		Vector3(-0.3, 0, 0.3),
		Vector3(-0.2, 0.6, -0.2),
		Vector3(0.2, 0.6, -0.2),
		Vector3(0.2, 0.6, 0.2),
		Vector3(-0.2, 0.6, 0.2)
	])
	
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_skin_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Шкура волка - плоская форма
	vertices.append_array([
		Vector3(-0.4, 0, -0.2),
		Vector3(0.4, 0, -0.2),
		Vector3(0.4, 0, 0.2),
		Vector3(-0.4, 0, 0.2),
		Vector3(-0.3, 0.1, -0.1),
		Vector3(0.3, 0.1, -0.1),
		Vector3(0.3, 0.1, 0.1),
		Vector3(-0.3, 0.1, 0.1)
	])
	
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_feather_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Перья - треугольная форма
	vertices.append_array([
		Vector3(0, 0, 0),        # Основание
		Vector3(-0.1, 0, 0.1),
		Vector3(0.1, 0, 0.1),
		Vector3(0, 0.8, 0)       # Верхушка
	])
	
	indices.append_array([0,1,2, 0,2,3, 0,3,1])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func create_string_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Верёвка - цилиндрическая форма
	vertices.append_array([
		Vector3(-0.1, 0, -0.1),
		Vector3(0.1, 0, -0.1),
		Vector3(0.1, 0, 0.1),
		Vector3(-0.1, 0, 0.1),
		Vector3(-0.1, 0.3, -0.1),
		Vector3(0.1, 0.3, -0.1),
		Vector3(0.1, 0.3, 0.1),
		Vector3(-0.1, 0.3, 0.1)
	])
	
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func _on_body_entered(body):
	if body.name == "Player":
		highlight_resource()

func _on_body_exited(body):
	if body.name == "Player":
		unhighlight_resource()

func highlight_resource():
	if not is_highlighted:
		is_highlighted = true
		highlight.visible = true
		print("Ресурс подсвечен: ", resource_type)

func unhighlight_resource():
	if is_highlighted:
		is_highlighted = false
		highlight.visible = false

func collect_resource():
	if can_collect:
		can_collect = false
		visible = false
		collision_layer = 0  # Отключаем коллизию
		
		# Добавляем ресурс в инвентарь
		var world = get_tree().get_first_node_in_group("world")
		if world and world.has_method("add_resource"):
			world.add_resource(resource_type, amount)
		
		print("Собран ресурс: ", amount, " ", resource_type)
		
		# Запускаем таймер респавна
		await get_tree().create_timer(respawn_time).timeout
		respawn()

func respawn():
	visible = true
	collision_layer = 2
	can_collect = true
	print("Ресурс респавнился: ", resource_type)
