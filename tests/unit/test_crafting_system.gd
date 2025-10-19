extends BaseTest

func get_test_name() -> String:
	return "Crafting System Tests"

func run_tests():
	print("  Тестирование системы крафта...")
	
	test_recipe_creation()
	test_crafting_validation()
	test_crafting_execution()
	test_recipe_categories()

func test_recipe_creation():
	# Тест создания рецептов
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	
	# Проверяем что рецепты загружены
	assert_true(crafting_manager.recipes.size() > 0, "Должны быть загружены рецепты")
	
	# Проверяем конкретные рецепты
	assert_true(crafting_manager.recipes.has("wooden_axe"), "Должен быть рецепт топора")
	assert_true(crafting_manager.recipes.has("wooden_spear"), "Должен быть рецепт копья")
	
	# Проверяем структуру рецепта
	var axe_recipe = crafting_manager.recipes["wooden_axe"]
	assert_true(axe_recipe.has("materials"), "Рецепт должен содержать материалы")
	assert_true(axe_recipe.has("category"), "Рецепт должен содержать категорию")
	
	crafting_manager.queue_free()

func test_crafting_validation():
	# Тест валидации крафта
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	
	# Создаем тестовые ресурсы
	var test_resources = {
		"wood": 20,
		"metal": 10,
		"stone": 5
	}
	
	# Проверяем валидные рецепты
	assert_true(crafting_manager.can_craft("wooden_axe", test_resources), "Должно быть возможно создать топор")
	assert_true(crafting_manager.can_craft("wooden_spear", test_resources), "Должно быть возможно создать копье")
	
	# Проверяем невалидные рецепты
	var insufficient_resources = {
		"wood": 1,
		"metal": 1
	}
	assert_false(crafting_manager.can_craft("wooden_axe", insufficient_resources), "Не должно быть возможно создать топор с недостаточными ресурсами")
	
	crafting_manager.queue_free()

func test_crafting_execution():
	# Тест выполнения крафта
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	
	# Создаем тестовые ресурсы
	var test_resources = {
		"wood": 20,
		"metal": 10
	}
	
	# Выполняем крафт
	var result = crafting_manager.craft_item("wooden_axe", test_resources)
	assert_true(result.success, "Крафт должен быть успешным")
	assert_equals(15, result.resources["wood"], "Дерево должно уменьшиться на 5")
	assert_equals(8, result.resources["metal"], "Металл должен уменьшиться на 2")
	
	# Проверяем что предмет добавлен
	assert_true(result.item_added, "Предмет должен быть добавлен")
	
	crafting_manager.queue_free()

func test_recipe_categories():
	# Тест категорий рецептов
	var crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
	
	# Проверяем что есть разные категории
	var categories = crafting_manager.get_recipe_categories()
	assert_true(categories.size() > 0, "Должны быть категории рецептов")
	
	# Проверяем конкретные категории
	assert_true(categories.has("weapons"), "Должна быть категория оружия")
	assert_true(categories.has("tools"), "Должна быть категория инструментов")
	
	# Проверяем рецепты по категориям
	var weapon_recipes = crafting_manager.get_recipes_by_category("weapons")
	assert_true(weapon_recipes.size() > 0, "Должны быть рецепты оружия")
	
	crafting_manager.queue_free()
