# Базовый класс для всех тестов
extends RefCounted

var test_runner: Node

# Переопределить в наследниках
func run_tests():
	assert(false, "Метод run_tests() должен быть переопределен")

# Вспомогательные методы для тестов
func assert_true(condition: bool, message: String = ""):
	if test_runner:
		test_runner.add_test_result(get_test_name(), condition, message)
	else:
		assert(condition, message)

func assert_false(condition: bool, message: String = ""):
	assert_true(not condition, message)

func assert_equals(expected, actual, message: String = ""):
	var passed = expected == actual
	var error_msg = message
	if not passed:
		error_msg += " (ожидалось: " + str(expected) + ", получено: " + str(actual) + ")"
	assert_true(passed, error_msg)

func assert_not_null(value, message: String = ""):
	assert_true(value != null, message)

func assert_null(value, message: String = ""):
	assert_true(value == null, message)

func get_test_name() -> String:
	return "Unknown Test"
