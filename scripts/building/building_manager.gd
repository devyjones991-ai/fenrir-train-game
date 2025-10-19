extends Node3D

# Менеджер строительства - управляет размещением построек в мире
# В стиле Valheim с викингской тематикой

var placed_buildings = []
var building_previews = []
var is_building_mode = false
var current_building_type = ""
var preview_building: MeshInstance3D

@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	print("Система строительства инициализирована")

func start_building(building_type: String):
	if is_building_mode:
		stop_building()
	
	current_building_type = building_type
	is_building_mode = true
	create_preview_building()
	print("Начато строительство: ", building_type)

func stop_building():
	is_building_mode = false
	current_building_type = ""
	if preview_building:
		preview_building.queue_free()
		preview_building = null
	print("Режим строительства отключен")

func create_preview_building():
	if preview_building:
		preview_building.queue_free()
	
	preview_building = MeshInstance3D.new()
	preview_building.name = "BuildingPreview"
	
	# Создаем модель в зависимости от типа
	match current_building_type:
		"wooden_wall":
			create_wall_preview()
		"palisade":
			create_palisade_preview()
		"watchtower":
			create_tower_preview()
		"campfire":
			create_campfire_preview()
		"spike_trap":
			create_trap_preview()
	
	add_child(preview_building)

func create_wall_preview():
	var wall_mesh = BoxMesh.new()
	wall_mesh.size = Vector3(2, 2, 0.2)
	preview_building.mesh = wall_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.4, 0.2, 0.7)  # Полупрозрачный коричневый
	material.flags_transparent = true
	material.flags_unshaded = true
	preview_building.material_override = material

func create_palisade_preview():
	var palisade_mesh = BoxMesh.new()
	palisade_mesh.size = Vector3(1, 3, 0.3)
	preview_building.mesh = palisade_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.5, 0.3, 0.1, 0.7)  # Полупрозрачный темно-коричневый
	material.flags_transparent = true
	material.flags_unshaded = true
	preview_building.material_override = material

func create_tower_preview():
	var tower_mesh = CylinderMesh.new()
	tower_mesh.height = 6
	tower_mesh.top_radius = 1.5
	tower_mesh.bottom_radius = 2
	preview_building.mesh = tower_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.4, 0.3, 0.2, 0.7)  # Полупрозрачный коричневый
	material.flags_transparent = true
	material.flags_unshaded = true
	preview_building.material_override = material

func create_campfire_preview():
	var fire_mesh = CylinderMesh.new()
	fire_mesh.height = 0.3
	fire_mesh.top_radius = 0.8
	fire_mesh.bottom_radius = 0.8
	preview_building.mesh = fire_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.8, 0.4, 0.1, 0.7)  # Полупрозрачный оранжевый
	material.flags_transparent = true
	material.flags_unshaded = true
	preview_building.material_override = material

func create_trap_preview():
	var trap_mesh = BoxMesh.new()
	trap_mesh.size = Vector3(1, 0.1, 1)
	preview_building.mesh = trap_mesh
	
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.2, 0.1, 0.7)  # Полупрозрачный темно-коричневый
	material.flags_transparent = true
	material.flags_unshaded = true
	preview_building.material_override = material

func _process(_delta):
	if is_building_mode and preview_building and player:
		# Обновляем позицию превью относительно игрока
		var player_pos = player.global_position
		var player_forward = -player.transform.basis.z
		var preview_pos = player_pos + player_forward * 3.0
		preview_pos.y = 0  # Ставим на землю
		preview_building.global_position = preview_pos
		
		# Поворачиваем превью к игроку
		preview_building.look_at(player_pos, Vector3.UP)

func place_building():
	if not is_building_mode or not preview_building:
		return
	
	# Проверяем, можно ли разместить постройку здесь
	if not can_place_building():
		print("Нельзя разместить постройку здесь")
		return
	
	# Создаем реальную постройку
	var building = create_building(current_building_type, preview_building.global_position)
	if building:
		placed_buildings.append(building)
		print("Постройка размещена: ", current_building_type)
		
		# Останавливаем режим строительства
		stop_building()

func can_place_building() -> bool:
	if not preview_building:
		return false
	
	# Проверяем, не слишком ли близко к другим постройкам
	var min_distance = 2.0
	for building in placed_buildings:
		if preview_building.global_position.distance_to(building.global_position) < min_distance:
			return false
	
	# Проверяем, не слишком ли близко к рельсам
	if abs(preview_building.global_position.z) < 3.0:
		return false
	
	return true

func create_building(building_type: String, pos: Vector3) -> Node3D:
	var building_scene = get_building_scene(building_type)
	if not building_scene:
		return null
	
	var building = building_scene.instantiate()
	building.global_position = pos
	add_child(building)
	
	return building

func get_building_scene(building_type: String) -> PackedScene:
	match building_type:
		"wooden_wall":
			return preload("res://scenes/buildings/wooden_wall.tscn")
		"palisade":
			return preload("res://scenes/buildings/palisade.tscn")
		"watchtower":
			return preload("res://scenes/buildings/watchtower.tscn")
		"campfire":
			# return preload("res://scenes/buildings/campfire.tscn")
			return null  # Временно отключено
		"spike_trap":
			return preload("res://scenes/buildings/spike_trap.tscn")
		_:
			return null

func get_building_cost(building_type: String) -> Dictionary:
	match building_type:
		"wooden_wall":
			return {"wood": 8, "metal": 2}
		"palisade":
			return {"wood": 12, "metal": 3}
		"watchtower":
			return {"wood": 20, "metal": 8, "stone": 10}
		"campfire":
			return {"wood": 5, "stone": 3}
		"spike_trap":
			return {"wood": 6, "metal": 4}
		_:
			return {}

func can_afford_building(building_type: String, player_resources: Dictionary) -> bool:
	var cost = get_building_cost(building_type)
	for material in cost:
		if player_resources.get(material, 0) < cost[material]:
			return false
	return true

func consume_building_materials(building_type: String, player_resources: Dictionary):
	var cost = get_building_cost(building_type)
	for material in cost:
		player_resources[material] -= cost[material]
