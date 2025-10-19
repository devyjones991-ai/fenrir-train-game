extends SceneTree

# Тест системы ресурсов
func _init():
	print("=== ТЕСТ СИСТЕМЫ РЕСУРСОВ ===")
	
	var test_results = []
	
	# Тест 1: Создание системы ресурсов
	test_results.append(test_resource_creation())
	
	# Тест 2: Добавление ресурсов
	test_results.append(test_resource_addition())
	
	# Тест 3: Потребление ресурсов
	test_results.append(test_resource_consumption())
	
	# Тест 4: Валидация ресурсов
	test_results.append(test_resource_validation())
	
	# Выводим результаты
	print_test_results(test_results)
	quit(0)

func test_resource_creation() -> Dictionary:
	var test_name = "Resource Creation"
	var passed = true
	var message = ""
	
	# Создаем world_manager
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Проверяем что ресурсы инициализированы
	if not world_manager.resources.has("wood"):
		passed = false
		message += "Отсутствует ресурс 'wood' "
	if not world_manager.resources.has("metal"):
		passed = false
		message += "Отсутствует ресурс 'metal' "
	if not world_manager.resources.has("stone"):
		passed = false
		message += "Отсутствует ресурс 'stone' "
	if world_manager.resources["wood"] != 0:
		passed = false
		message += "Начальное количество дерева не 0 "
	
	world_manager.queue_free()
	return {"name": test_name, "passed": passed, "message": message}

func test_resource_addition() -> Dictionary:
	var test_name = "Resource Addition"
	var passed = true
	var message = ""
	
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Добавляем ресурсы
	world_manager.add_resource("wood", 10)
	world_manager.add_resource("metal", 5)
	
	if world_manager.resources["wood"] != 10:
		passed = false
		message += "Дерево не 10 "
	if world_manager.resources["metal"] != 5:
		passed = false
		message += "Металл не 5 "
	
	# Добавляем еще
	world_manager.add_resource("wood", 5)
	if world_manager.resources["wood"] != 15:
		passed = false
		message += "Дерево не 15 после добавления "
	
	world_manager.queue_free()
	return {"name": test_name, "passed": passed, "message": message}

func test_resource_consumption() -> Dictionary:
	var test_name = "Resource Consumption"
	var passed = true
	var message = ""
	
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Устанавливаем начальные ресурсы
	world_manager.resources["wood"] = 20
	world_manager.resources["metal"] = 10
	
	# Потребляем ресурсы
	var can_consume = world_manager.consume_resources({"wood": 10, "metal": 5})
	if not can_consume:
		passed = false
		message += "Не удалось потреблять ресурсы "
	if world_manager.resources["wood"] != 10:
		passed = false
		message += "Дерево не 10 после потребления "
	if world_manager.resources["metal"] != 5:
		passed = false
		message += "Металл не 5 после потребления "
	
	# Пытаемся потреблять больше чем есть
	can_consume = world_manager.consume_resources({"wood": 20, "metal": 10})
	if can_consume:
		passed = false
		message += "Удалось потреблять недостающие ресурсы "
	
	world_manager.queue_free()
	return {"name": test_name, "passed": passed, "message": message}

func test_resource_validation() -> Dictionary:
	var test_name = "Resource Validation"
	var passed = true
	var message = ""
	
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	
	# Проверяем валидные ресурсы
	if not world_manager.has_resources({"wood": 0}):
		passed = false
		message += "Недостаточно дерева (0) "
	
	# Устанавливаем ресурсы
	world_manager.resources["wood"] = 10
	world_manager.resources["metal"] = 5
	
	# Проверяем достаточность
	if not world_manager.has_resources({"wood": 5}):
		passed = false
		message += "Недостаточно дерева (5) "
	if not world_manager.has_resources({"wood": 10, "metal": 5}):
		passed = false
		message += "Недостаточно всех ресурсов "
	if world_manager.has_resources({"wood": 15}):
		passed = false
		message += "Достаточно дерева (15) "
	
	world_manager.queue_free()
	return {"name": test_name, "passed": passed, "message": message}

func print_test_results(results: Array):
	var passed_count = 0
	var total_count = results.size()
	
	print("")
	print("=== РЕЗУЛЬТАТЫ ТЕСТОВ ===")
	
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
		print("⚠️  Некоторые тесты провалились.")
