extends BaseTest

func get_test_name() -> String:
	return "Building System Tests"

func run_tests():
	print("  Тестирование системы строительства...")
	
	test_building_creation()
	test_placement_validation()
	test_building_health()
	test_building_interaction()

func test_building_creation():
	# Тест создания зданий
	var building_manager = preload("res://scripts/building/building_manager.gd").new()
	
	# Проверяем начальное состояние
	assert_false(building_manager.is_building_mode, "Режим строительства должен быть выключен")
	assert_null(building_manager.preview_building, "Предварительный просмотр должен быть null")
	
	# Включаем режим строительства
	building_manager.start_building_mode("wall")
	assert_true(building_manager.is_building_mode, "Режим строительства должен быть включен")
	assert_not_null(building_manager.preview_building, "Должен появиться предварительный просмотр")
	
	building_manager.queue_free()

func test_placement_validation():
	# Тест валидации размещения
	var building_manager = preload("res://scripts/building/building_manager.gd").new()
	
	# Создаем тестовую позицию
	var valid_position = Vector3(0, 0, 0)
	var invalid_position = Vector3(0, -10, 0)  # Под землей
	
	# Проверяем валидные позиции
	assert_true(building_manager.can_place_building(valid_position), "Должна быть возможность разместить здание на валидной позиции")
	
	# Проверяем невалидные позиции
	assert_false(building_manager.can_place_building(invalid_position), "Не должно быть возможности разместить здание под землей")
	
	building_manager.queue_free()

func test_building_health():
	# Тест здоровья зданий
	var campfire_script = preload("res://scripts/buildings/campfire.gd")
	var campfire = Node3D.new()
	campfire.set_script(campfire_script)
	
	# Проверяем начальное здоровье
	assert_equals(50.0, campfire.max_health, "Максимальное здоровье костра должно быть 50")
	assert_equals(50.0, campfire.current_health, "Текущее здоровье костра должно быть 50")
	
	# Наносим урон
	campfire.take_damage(20.0)
	assert_equals(30.0, campfire.current_health, "Здоровье должно уменьшиться на 20")
	
	# Уничтожаем здание
	campfire.take_damage(30.0)
	assert_true(campfire.is_destroyed, "Здание должно быть уничтожено")
	
	campfire.queue_free()

func test_building_interaction():
	# Тест взаимодействия с зданиями
	var workbench_script = preload("res://scripts/buildings/workbench.gd")
	var workbench = Node3D.new()
	workbench.set_script(workbench_script)
	
	# Проверяем начальное состояние
	assert_false(workbench.is_interacting, "Взаимодействие должно быть выключено")
	
	# Начинаем взаимодействие
	workbench.interact()
	assert_true(workbench.is_interacting, "Взаимодействие должно быть включено")
	
	# Завершаем взаимодействие
	workbench.stop_interaction()
	assert_false(workbench.is_interacting, "Взаимодействие должно быть выключено")
	
	workbench.queue_free()
