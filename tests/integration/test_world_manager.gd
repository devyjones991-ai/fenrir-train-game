extends BaseTest

func get_test_name() -> String:
	return "World Manager Integration Tests"

func run_tests():
	print("  Тестирование интеграции World Manager...")
	
	test_world_initialization()
	test_resource_spawning()
	test_player_spawning()
	test_train_spawning()

func test_world_initialization():
	# Тест инициализации мира
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Проверяем что мир создается
	assert_not_null(world_manager, "World Manager должен быть создан")
	
	# Проверяем что ресурсы инициализированы
	assert_true(world_manager.resources.size() > 0, "Ресурсы должны быть инициализированы")
	
	# Проверяем что есть все необходимые ресурсы
	var required_resources = ["wood", "metal", "stone", "electronics", "wolf_leather", "feathers", "string"]
	for resource in required_resources:
		assert_true(world_manager.resources.has(resource), "Должен быть ресурс: " + resource)
	
	world_manager.queue_free()

func test_resource_spawning():
	# Тест спавна ресурсов
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Создаем тестовую сцену
	var test_scene = Node3D.new()
	test_scene.name = "Resources"
	world_manager.add_child(test_scene)
	
	# Спавним ресурсы
	world_manager.spawn_resources()
	
	# Проверяем что ресурсы созданы
	var resource_count = test_scene.get_child_count()
	assert_true(resource_count > 0, "Должны быть созданы ресурсы")
	
	# Проверяем что есть разные типы ресурсов
	var resource_types = []
	for child in test_scene.get_children():
		if child.has_method("get_resource_type"):
			resource_types.append(child.get_resource_type())
	
	assert_true(resource_types.size() > 1, "Должны быть разные типы ресурсов")
	
	world_manager.queue_free()

func test_player_spawning():
	# Тест спавна игрока
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Создаем тестовую сцену
	var test_scene = Node3D.new()
	test_scene.name = "PlayerSpawn"
	world_manager.add_child(test_scene)
	
	# Спавним игрока
	world_manager.spawn_player()
	
	# Проверяем что игрок создан
	assert_true(world_manager.player_spawned, "Игрок должен быть заспавнен")
	
	world_manager.queue_free()

func test_train_spawning():
	# Тест спавна поезда
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Создаем тестовую сцену
	var test_scene = Node3D.new()
	test_scene.name = "TrainSpawn"
	world_manager.add_child(test_scene)
	
	# Спавним поезд
	world_manager.spawn_train()
	
	# Проверяем что поезд создан
	assert_true(world_manager.train_spawned, "Поезд должен быть заспавнен")
	
	world_manager.queue_free()
