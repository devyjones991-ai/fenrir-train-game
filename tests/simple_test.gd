extends SceneTree

# Простой тест для проверки что система тестирования работает
func _init():
	print("=== ПРОСТОЙ ТЕСТ СИСТЕМЫ ===")
	
	# Тест 1: Проверка загрузки BaseTest
	var base_test = preload("res://tests/base_test.gd").new()
	if base_test:
		print("✅ BaseTest загружен успешно")
	else:
		print("❌ Ошибка загрузки BaseTest")
	
	# Тест 2: Проверка создания тестового класса
	var test_class = TestClass.new()
	test_class.test_runner = self
	test_class.run_tests()
	
	# Тест 3: Проверка загрузки основных скриптов
	var scripts = [
		"res://scripts/managers/world_manager.gd",
		"res://scripts/combat/weapon_manager.gd"
	]
	
	for script_path in scripts:
		if FileAccess.file_exists(script_path):
			var script = load(script_path)
			if script:
				print("✅ " + script_path)
			else:
				print("❌ " + script_path + " - ошибка загрузки")
		else:
			print("❌ " + script_path + " - файл не найден")
	
	print("")
	print("=== ТЕСТ ЗАВЕРШЕН ===")
	quit(0)

# Простой тестовый класс
class TestClass extends BaseTest:
	func get_test_name() -> String:
		return "Simple Test"
	
	func run_tests():
		print("  Запуск простого теста...")
		assert_true(true, "Базовый тест должен проходить")
		assert_equals(2 + 2, 4, "Математика должна работать")
		assert_not_null(self, "Объект должен существовать")
