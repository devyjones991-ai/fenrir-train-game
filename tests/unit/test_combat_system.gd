extends BaseTest

func get_test_name() -> String:
	return "Combat System Tests"

func run_tests():
	print("  Тестирование боевой системы...")
	
	test_weapon_creation()
	test_stamina_system()
	test_attack_system()
	test_damage_calculation()

func test_weapon_creation():
	# Тест создания оружия
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	
	# Проверяем начальные значения
	assert_equals(100.0, weapon_manager.max_stamina, "Максимальная выносливость должна быть 100")
	assert_equals(100.0, weapon_manager.current_stamina, "Текущая выносливость должна быть 100")
	assert_null(weapon_manager.current_weapon, "Изначально оружие должно быть null")
	
	# Создаем оружие
	weapon_manager.equip_weapon("axe")
	assert_not_null(weapon_manager.current_weapon, "Оружие должно быть экипировано")
	
	weapon_manager.queue_free()

func test_stamina_system():
	# Тест системы выносливости
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	
	# Проверяем начальную выносливость
	assert_equals(100.0, weapon_manager.get_stamina_percentage(), "Выносливость должна быть 100%")
	
	# Тратим выносливость
	weapon_manager.consume_stamina(30.0)
	assert_equals(70.0, weapon_manager.current_stamina, "Выносливость должна быть 70")
	assert_equals(0.7, weapon_manager.get_stamina_percentage(), "Процент выносливости должен быть 0.7")
	
	# Восстанавливаем выносливость
	weapon_manager.restore_stamina(20.0)
	assert_equals(90.0, weapon_manager.current_stamina, "Выносливость должна быть 90")
	
	# Проверяем что нельзя превысить максимум
	weapon_manager.restore_stamina(50.0)
	assert_equals(100.0, weapon_manager.current_stamina, "Выносливость не должна превышать максимум")
	
	weapon_manager.queue_free()

func test_attack_system():
	# Тест системы атак
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	
	# Экипируем оружие
	weapon_manager.equip_weapon("axe")
	
	# Проверяем что можно атаковать
	assert_true(weapon_manager.can_attack(), "Должна быть возможность атаковать")
	
	# Атакуем
	var attack_result = weapon_manager.perform_attack()
	assert_true(attack_result.success, "Атака должна быть успешной")
	assert_equals(95.0, weapon_manager.current_stamina, "Выносливость должна уменьшиться на 5")
	
	# Тратим всю выносливость
	weapon_manager.current_stamina = 0
	assert_false(weapon_manager.can_attack(), "Не должно быть возможности атаковать без выносливости")
	
	weapon_manager.queue_free()

func test_damage_calculation():
	# Тест расчета урона
	var weapon_manager = preload("res://scripts/combat/weapon_manager.gd").new()
	
	# Экипируем разные виды оружия
	weapon_manager.equip_weapon("axe")
	var axe_damage = weapon_manager.get_weapon_damage()
	assert_true(axe_damage > 0, "Урон топора должен быть больше 0")
	
	weapon_manager.equip_weapon("spear")
	var spear_damage = weapon_manager.get_weapon_damage()
	assert_true(spear_damage > 0, "Урон копья должен быть больше 0")
	
	# Проверяем что урон разный для разного оружия
	assert_true(axe_damage != spear_damage, "Урон разного оружия должен отличаться")
	
	weapon_manager.queue_free()
