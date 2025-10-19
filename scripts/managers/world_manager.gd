extends Node3D

# Менеджер мира - управляет общим состоянием игры
# Здесь будут храниться глобальные переменные и функции

var resources = {
	"wood": 0,
	"metal": 0,
	"electronics": 0,
	"stone": 0,
	"wolf_leather": 0,
	"feathers": 0,
	"string": 0
}

var train_spawned = false
var player_spawned = false

func _ready():
	print("Мир загружен - Поезд Фенрира")
	create_ground_mesh()
	setup_forest()
	setup_railway()
	setup_building_manager()
	setup_boss_manager()
	setup_crafting_manager()
	spawn_player()
	spawn_train()
	spawn_resources()
	spawn_enemies()
	
	# Запускаем обновление UI
	update_status_ui_timer()

func update_status_ui_timer():
	# Обновляем UI каждую секунду
	while true:
		update_status_ui()
		await get_tree().create_timer(1.0).timeout

func create_ground_mesh():
	# Создаем простую землю с текстурой
	var ground = $Environment/Ground/MeshInstance3D
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(200, 200)
	ground.mesh = plane_mesh
	
	# Создаем простой материал для земли в стиле Valheim
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.25, 0.4, 0.15)  # Темно-зеленый цвет земли
	material.roughness = 0.9
	material.metallic = 0.0
	ground.material_override = material

func setup_forest():
	# Добавляем генератор леса
	var forest_script = preload("res://scripts/managers/forest_generator.gd")
	$ForestGenerator.set_script(forest_script)

func setup_railway():
	# Добавляем менеджер железной дороги
	var railway_script = preload("res://scripts/managers/railway_manager.gd")
	$Railway.set_script(railway_script)

func setup_building_manager():
	# Добавляем менеджер строительства
	var building_script = preload("res://scripts/building/building_manager.gd")
	$BuildingManager.set_script(building_script)
	$BuildingManager.add_to_group("building_manager")

func setup_boss_manager():
	# Добавляем менеджер боссов
	var boss_script = preload("res://scripts/fenrir/boss_manager.gd")
	$BossManager.set_script(boss_script)

func setup_crafting_manager():
	# Добавляем менеджер крафта
	var crafting_script = preload("res://scripts/crafting/crafting_manager.gd")
	$CraftingManager.set_script(crafting_script)
	$CraftingManager.add_to_group("crafting_manager")

func spawn_player():
	if not player_spawned:
		var player_scene = preload("res://scenes/player/player.tscn")
		var player = player_scene.instantiate()
		player.position = $PlayerSpawn.position
		add_child(player)
		player_spawned = true
		print("Игрок заспавнен")

func spawn_train():
	if not train_spawned:
		var train_scene = preload("res://scenes/train/train.tscn")
		var train = train_scene.instantiate()
		train.position = $TrainSpawn.position
		add_child(train)
		train_spawned = true
		print("Поезд заспавнен")

func add_resource(resource_type: String, amount: int):
	if resource_type in resources:
		resources[resource_type] += amount
		update_resource_ui()
		print("Добавлено ", amount, " ", resource_type)

func spawn_resources():
	# Спавним ресурсы по карте
	var resource_scene = preload("res://scenes/environment/resource_node.tscn")
	
	# Дерево
	for i in range(15):
		var resource = resource_scene.instantiate()
		resource.resource_type = "wood"
		resource.amount = 3
		resource.position = Vector3(randf_range(-40, 40), 0, randf_range(-60, 60))
		$Resources.add_child(resource)
	
	# Металл
	for i in range(10):
		var resource = resource_scene.instantiate()
		resource.resource_type = "metal"
		resource.amount = 2
		resource.position = Vector3(randf_range(-40, 40), 0, randf_range(-60, 60))
		$Resources.add_child(resource)
	
	# Камень
	for i in range(12):
		var resource = resource_scene.instantiate()
		resource.resource_type = "stone"
		resource.amount = 2
		resource.position = Vector3(randf_range(-40, 40), 0, randf_range(-60, 60))
		$Resources.add_child(resource)
	
	# Электроника
	for i in range(6):
		var resource = resource_scene.instantiate()
		resource.resource_type = "electronics"
		resource.amount = 1
		resource.position = Vector3(randf_range(-40, 40), 0, randf_range(-60, 60))
		$Resources.add_child(resource)
	
	# Перья (редкий ресурс)
	for i in range(4):
		var resource = resource_scene.instantiate()
		resource.resource_type = "feathers"
		resource.amount = 1
		resource.position = Vector3(randf_range(-40, 40), 0, randf_range(-60, 60))
		$Resources.add_child(resource)
	
	# Верёвка (редкий ресурс)
	for i in range(3):
		var resource = resource_scene.instantiate()
		resource.resource_type = "string"
		resource.amount = 1
		resource.position = Vector3(randf_range(-40, 40), 0, randf_range(-60, 60))
		$Resources.add_child(resource)
	
	# Спавним верстак
	spawn_workbench()
	
	print("Ресурсы заспавнены")

func spawn_workbench():
	var workbench_scene = preload("res://scenes/buildings/workbench.tscn")
	var workbench = workbench_scene.instantiate()
	workbench.position = Vector3(0, 0, 0)  # Рядом с рельсами
	add_child(workbench)
	print("Верстак заспавнен")

func get_resources() -> Dictionary:
	return resources

func spawn_enemies():
	# Спавним волков
	var wolf_scene = preload("res://scenes/enemies/wolf.tscn")
	
	for i in range(3):
		var wolf = wolf_scene.instantiate()
		wolf.position = Vector3(randf_range(-20, 20), 0, randf_range(-40, 40))
		$Enemies.add_child(wolf)
	
	print("Враги заспавнены")

func update_resource_ui():
	var ui = $UI/ResourceUI/ResourcesLabel
	ui.text = "Дерево: " + str(resources.wood) + "\nМеталл: " + str(resources.metal) + "\nКамень: " + str(resources.stone) + "\nЭлектроника: " + str(resources.electronics) + "\nКожа волка: " + str(resources.wolf_leather) + "\nПерья: " + str(resources.feathers) + "\nВерёвка: " + str(resources.string)

func update_status_ui():
	# Обновляем здоровье поезда
	var train = get_tree().get_first_node_in_group("train")
	if train and train.has_method("get_health_percentage"):
		var train_health = train.get_health_percentage()
		var train_health_ui = $UI/StatusUI/TrainHealthLabel
		var train_health_bar = $UI/StatusUI/TrainHealthBar
		
		train_health_ui.text = "Здоровье поезда: " + str(int(train_health * 100)) + "%"
		train_health_bar.value = train_health * 100
		
		# Меняем цвет в зависимости от здоровья
		if train_health > 0.7:
			train_health_bar.modulate = Color.GREEN
		elif train_health > 0.3:
			train_health_bar.modulate = Color.YELLOW
		else:
			train_health_bar.modulate = Color.RED
	
	# Обновляем выносливость игрока
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("get_stamina_percentage"):
		var stamina = player.get_stamina_percentage()
		var stamina_ui = $UI/StatusUI/StaminaLabel
		var stamina_bar = $UI/StatusUI/StaminaBar
		
		stamina_ui.text = "Выносливость: " + str(int(stamina * 100)) + "%"
		stamina_bar.value = stamina * 100
		
		# Меняем цвет в зависимости от выносливости
		if stamina > 0.5:
			stamina_bar.modulate = Color.CYAN
		elif stamina > 0.2:
			stamina_bar.modulate = Color.YELLOW
		else:
			stamina_bar.modulate = Color.RED