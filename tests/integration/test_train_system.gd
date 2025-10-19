extends BaseTest

func get_test_name() -> String:
	return "Train System Integration Tests"

func run_tests():
	print("  Тестирование интеграции системы поезда...")
	
	test_train_creation()
	test_train_movement()
	test_train_health()
	test_train_damage()

func test_train_creation():
	# Тест создания поезда
	var train_script = preload("res://scripts/train/train_movement.gd")
	var train = RigidBody3D.new()
	train.set_script(train_script)
	
	# Проверяем начальные значения
	assert_equals(300.0, train.max_health, "Максимальное здоровье поезда должно быть 300")
	assert_equals(300.0, train.current_health, "Текущее здоровье поезда должно быть 300")
	assert_false(train.is_destroyed, "Поезд не должен быть уничтожен")
	
	train.queue_free()

func test_train_movement():
	# Тест движения поезда
	var train_script = preload("res://scripts/train/train_movement.gd")
	var train = RigidBody3D.new()
	train.set_script(train_script)
	
	# Устанавливаем начальную позицию
	train.start_position = Vector3(0, 0, 0)
	train.global_position = Vector3(0, 0, 0)
	
	# Запускаем движение
	train.start_movement()
	
	# Проверяем что поезд движется
	assert_true(train.is_moving, "Поезд должен двигаться")
	
	# Ждем немного и проверяем что позиция изменилась
	await get_tree().create_timer(1.0).timeout
	var new_position = train.global_position
	assert_true(new_position != Vector3(0, 0, 0), "Позиция поезда должна измениться")
	
	train.queue_free()

func test_train_health():
	# Тест здоровья поезда
	var train_script = preload("res://scripts/train/train_movement.gd")
	var train = RigidBody3D.new()
	train.set_script(train_script)
	
	# Проверяем начальное здоровье
	assert_equals(1.0, train.get_health_percentage(), "Процент здоровья должен быть 100%")
	
	# Наносим урон
	train.take_damage(100.0)
	assert_equals(200.0, train.current_health, "Здоровье должно быть 200")
	assert_equals(0.67, train.get_health_percentage(), "Процент здоровья должен быть ~67%")
	
	train.queue_free()

func test_train_damage():
	# Тест уничтожения поезда
	var train_script = preload("res://scripts/train/train_movement.gd")
	var train = RigidBody3D.new()
	train.set_script(train_script)
	
	# Наносим критический урон
	train.take_damage(300.0)
	
	# Проверяем что поезд уничтожен
	assert_true(train.is_destroyed, "Поезд должен быть уничтожен")
	assert_equals(0.0, train.current_health, "Здоровье должно быть 0")
	
	train.queue_free()
