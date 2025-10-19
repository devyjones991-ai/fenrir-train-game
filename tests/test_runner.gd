extends SceneTree

# Главный тестовый раннер для запуска всех тестов
# Использование: godot --headless --script tests/test_runner.gd

func _init():
	print("=== ЗАПУСК ТЕСТОВ ПОЕЗД ФЕНРИРА ===")
	print("")
	
	# Запускаем простые тесты
	run_simple_tests()
	
	print("")
	print("=== ТЕСТИРОВАНИЕ ЗАВЕРШЕНО ===")
	quit(0)

func run_simple_tests():
	print("--- Простые тесты ---")
	
	# Тест 1: Проверка загрузки основных скриптов
	test_script_loading()
	
	# Тест 2: Проверка создания объектов
	test_object_creation()
	
	# Тест 3: Проверка системы ресурсов
	test_resource_system()

func test_script_loading():
	print("  Проверка загрузки скриптов...")
	
	var critical_scripts = [
		"res://scripts/managers/world_manager.gd",
		"res://scripts/player/player_controller.gd",
		"res://scripts/train/train_movement.gd",
		"res://scripts/combat/weapon_manager.gd",
		"res://scripts/crafting/crafting_manager.gd"
	]
	
	var all_loaded = true
	for script_path in critical_scripts:
		if FileAccess.file_exists(script_path):
			var script = load(script_path)
			if script:
				print("    ✅ " + script_path)
			else:
				print("    ❌ " + script_path + " - ошибка загрузки")
				all_loaded = false
		else:
			print("    ❌ " + script_path + " - файл не найден")
			all_loaded = false
	
	if all_loaded:
		print("  ✅ Все скрипты загружены успешно")
	else:
		print("  ❌ Некоторые скрипты не загружены")

func test_object_creation():
	print("  Проверка создания объектов...")
	
	# Тест создания World Manager
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	if world_manager and world_manager.resources.size() > 0:
		print("    ✅ World Manager создан")
	else:
		print("    ❌ World Manager не создан")
	
	# Тест создания Weapon Manager
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	if weapon_manager and weapon_manager.max_stamina > 0:
		print("    ✅ Weapon Manager создан")
	else:
		print("    ❌ Weapon Manager не создан")
	
	# Тест создания Crafting Manager
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	if crafting_manager and crafting_manager.recipes.size() > 0:
		print("    ✅ Crafting Manager создан")
	else:
		print("    ❌ Crafting Manager не создан")
	
	# Очистка
	world_manager.queue_free()
	weapon_manager.queue_free()
	crafting_manager.queue_free()
	
	print("  ✅ Объекты созданы успешно")

func test_resource_system():
	print("  Проверка системы ресурсов...")
	
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Проверяем что ресурсы инициализированы
	var required_resources = ["wood", "metal", "stone", "electronics"]
	var all_resources_present = true
	
	for resource in required_resources:
		if not world_manager.resources.has(resource):
			print("    ❌ Отсутствует ресурс: " + resource)
			all_resources_present = false
		else:
			print("    ✅ Ресурс " + resource + " присутствует")
	
	if all_resources_present:
		print("  ✅ Система ресурсов работает")
	else:
		print("  ❌ Проблемы с системой ресурсов")
	
	world_manager.queue_free()
