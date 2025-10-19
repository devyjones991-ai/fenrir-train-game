extends SceneTree

# Быстрая проверка проекта "Поезд Фенрира"
# Запуск: godot --headless --script check_project.gd

func _init():
	print("=== ПРОВЕРКА ПРОЕКТА 'ПОЕЗД ФЕНРИРА' ===")
	print("")
	
	var all_passed = true
	
	# 1. Проверка синтаксиса
	print("1. Проверка синтаксиса скриптов...")
	var syntax_checker = preload("res://tests/syntax_checker.gd").new()
	var syntax_results = syntax_checker.check_all_scripts()
	syntax_checker.print_summary(syntax_results)
	
	for result in syntax_results:
		if not result.passed:
			all_passed = false
	
	print("")
	
	# 2. Проверка критических скриптов
	print("2. Проверка критических скриптов...")
	var critical_scripts = [
		"res://scripts/managers/world_manager.gd",
		"res://scripts/player/player_controller.gd",
		"res://scripts/train/train_movement.gd",
		"res://scripts/combat/weapon_manager.gd",
		"res://scripts/crafting/crafting_manager.gd",
		"res://scripts/building/building_manager.gd"
	]
	
	for script_path in critical_scripts:
		if FileAccess.file_exists(script_path):
			var script = load(script_path)
			if script:
				print("✅ " + script_path)
			else:
				print("❌ " + script_path + " - ошибка загрузки")
				all_passed = false
		else:
			print("❌ " + script_path + " - файл не найден")
			all_passed = false
	
	print("")
	
	# 3. Проверка сцен
	print("3. Проверка сцен...")
	var critical_scenes = [
		"res://scenes/main/world.tscn",
		"res://scenes/player/player.tscn",
		"res://scenes/train/train.tscn"
	]
	
	for scene_path in critical_scenes:
		if FileAccess.file_exists(scene_path):
			var scene = load(scene_path)
			if scene:
				print("✅ " + scene_path)
			else:
				print("❌ " + scene_path + " - ошибка загрузки")
				all_passed = false
		else:
			print("❌ " + scene_path + " - файл не найден")
			all_passed = false
	
	print("")
	
	# 4. Проверка ресурсов
	print("4. Проверка ресурсов...")
	var required_resources = [
		"res://icon.svg"
	]
	
	for resource_path in required_resources:
		if FileAccess.file_exists(resource_path):
			print("✅ " + resource_path)
		else:
			print("❌ " + resource_path + " - файл не найден")
			all_passed = false
	
	print("")
	
	# 5. Быстрые функциональные тесты
	print("5. Функциональные тесты...")
	run_quick_functional_tests()
	
	print("")
	print("=== ИТОГОВЫЙ РЕЗУЛЬТАТ ===")
	if all_passed:
		print("🎉 ПРОЕКТ ГОТОВ К ЗАПУСКУ!")
		print("Все проверки прошли успешно.")
	else:
		print("⚠️  ОБНАРУЖЕНЫ ПРОБЛЕМЫ!")
		print("Исправьте ошибки выше перед запуском игры.")
	
	print("")
	quit(0 if all_passed else 1)

func run_quick_functional_tests():
	# Тест создания World Manager
	var world_manager = preload("res://scripts/managers/world_manager.gd").new()
	if world_manager and world_manager.resources.size() > 0:
		print("✅ World Manager - OK")
	else:
		print("❌ World Manager - ошибка")
	
	# Тест создания Weapon Manager
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	if weapon_manager and weapon_manager.max_stamina > 0:
		print("✅ Weapon Manager - OK")
	else:
		print("❌ Weapon Manager - ошибка")
	
	# Тест создания Crafting Manager
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	if crafting_manager and crafting_manager.recipes.size() > 0:
		print("✅ Crafting Manager - OK")
	else:
		print("❌ Crafting Manager - ошибка")
	
	# Очистка
	world_manager.queue_free()
	weapon_manager.queue_free()
	crafting_manager.queue_free()
