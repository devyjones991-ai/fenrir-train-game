extends Node

# Автоматический запуск тестов при запуске проекта
# Добавить этот скрипт в автозагрузку (Project Settings -> AutoLoad)

func _ready():
	# Запускаем тесты только в режиме отладки
	if OS.is_debug_build():
		print("=== АВТОМАТИЧЕСКИЙ ЗАПУСК ТЕСТОВ ===")
		run_quick_tests()

func run_quick_tests():
	# Быстрые тесты для проверки основных систем
	var test_results = []
	
	# Тест 1: Проверка загрузки основных скриптов
	test_results.append(test_script_loading())
	
	# Тест 2: Проверка инициализации ресурсов
	test_results.append(test_resource_initialization())
	
	# Тест 3: Проверка создания основных объектов
	test_results.append(test_object_creation())
	
	# Выводим результаты
	print_test_results(test_results)

func test_script_loading() -> Dictionary:
	var test_name = "Script Loading"
	var passed = true
	var message = ""
	
	# Список критически важных скриптов
	var critical_scripts = [
		"res://scripts/managers/world_manager.gd",
		"res://scripts/player/player_controller.gd",
		"res://scripts/train/train_movement.gd",
		"res://scripts/combat/weapon_manager.gd",
		"res://scripts/crafting/crafting_manager.gd"
	]
	
	for script_path in critical_scripts:
		if not FileAccess.file_exists(script_path):
			passed = false
			message += "Отсутствует: " + script_path + " "
		else:
			var script = load(script_path)
			if not script:
				passed = false
				message += "Ошибка загрузки: " + script_path + " "
	
	return {"name": test_name, "passed": passed, "message": message}

func test_resource_initialization() -> Dictionary:
	var test_name = "Resource Initialization"
	var passed = true
	var message = ""
	
	# Создаем временный world_manager для теста
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Проверяем что ресурсы инициализированы
	if world_manager.resources.size() == 0:
		passed = false
		message += "Ресурсы не инициализированы "
	
	# Проверяем наличие ключевых ресурсов
	var required_resources = ["wood", "metal", "stone"]
	for resource in required_resources:
		if not world_manager.resources.has(resource):
			passed = false
			message += "Отсутствует ресурс: " + resource + " "
	
	world_manager.queue_free()
	return {"name": test_name, "passed": passed, "message": message}

func test_object_creation() -> Dictionary:
	var test_name = "Object Creation"
	var passed = true
	var message = ""
	
	# Тестируем создание основных объектов
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	if not weapon_manager:
		passed = false
		message += "Не удалось создать WeaponManager "
	
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	if not crafting_manager:
		passed = false
		message += "Не удалось создать CraftingManager "
	
	# Очищаем
	weapon_manager.queue_free()
	crafting_manager.queue_free()
	
	return {"name": test_name, "passed": passed, "message": message}

func print_test_results(results: Array):
	var passed_count = 0
	var total_count = results.size()
	
	print("")
	print("=== РЕЗУЛЬТАТЫ БЫСТРЫХ ТЕСТОВ ===")
	
	for result in results:
		if result.passed:
			passed_count += 1
			print("✅ " + result.name)
		else:
			print("❌ " + result.name + ": " + result.message)
	
	print("")
	print("Прошло: " + str(passed_count) + "/" + str(total_count))
	
	if passed_count == total_count:
		print("🎉 Все тесты прошли успешно!")
	else:
		print("⚠️  Некоторые тесты провалились. Проверьте ошибки выше.")
	
	print("")
