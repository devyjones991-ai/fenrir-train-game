extends Node

# Менеджер оружия - управляет викингским оружием и боевой системой
# В стиле Valheim с системой выносливости

var current_weapon = null
var weapons = {}
var stamina = 100.0
var max_stamina = 100.0
var stamina_regen_rate = 20.0  # Восстановление в секунду
var stamina_drain_rate = 30.0  # Трата при атаке

@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	setup_weapons()
	print("Система оружия инициализирована")

func setup_weapons():
	# Регистрируем доступное оружие
	register_weapon("axe", {
		"name": "Топор",
		"damage": 25,
		"stamina_cost": 15,
		"attack_speed": 1.5,
		"range": 2.0,
		"can_chop_trees": true,
		"description": "Быстрая атака, может рубить деревья"
	})
	
	register_weapon("spear", {
		"name": "Копьё",
		"damage": 30,
		"stamina_cost": 20,
		"attack_speed": 1.2,
		"range": 3.5,
		"can_throw": true,
		"description": "Дальняя атака, можно метать"
	})
	
	register_weapon("bow", {
		"name": "Лук",
		"damage": 20,
		"stamina_cost": 10,
		"attack_speed": 2.0,
		"range": 15.0,
		"uses_arrows": true,
		"description": "Дистанционный бой"
	})
	
	register_weapon("shield", {
		"name": "Щит",
		"damage": 0,
		"stamina_cost": 5,
		"attack_speed": 1.0,
		"range": 1.0,
		"can_block": true,
		"description": "Защита от атак"
	})

func register_weapon(weapon_id: String, weapon_data: Dictionary):
	weapons[weapon_id] = weapon_data

func equip_weapon(weapon_id: String):
	if not weapon_id in weapons:
		print("Оружие не найдено: ", weapon_id)
		return false
	
	current_weapon = weapon_id
	print("Экипировано оружие: ", weapons[weapon_id].name)
	return true

func attack():
	if not current_weapon:
		print("Нет оружия в руках")
		return false
	
	var weapon_data = weapons[current_weapon]
	
	# Проверяем выносливость
	if stamina < weapon_data.stamina_cost:
		print("Недостаточно выносливости")
		return false
	
	# Тратим выносливость
	stamina -= weapon_data.stamina_cost
	
	# Выполняем атаку
	perform_attack(weapon_data)
	
	print("Атака ", weapon_data.name, "! Урон: ", weapon_data.damage)
	return true

func perform_attack(weapon_data: Dictionary):
	# Получаем игрока
	if not player:
		return
	
	# Создаем область атаки
	var attack_area = create_attack_area(weapon_data.range)
	player.add_child(attack_area)
	
	# Проверяем попадания
	var bodies = attack_area.get_overlapping_bodies()
	for body in bodies:
		if body.is_in_group("enemy"):
			deal_damage_to_enemy(body, weapon_data.damage)
		elif body.is_in_group("tree") and weapon_data.get("can_chop_trees", false):
			chop_tree(body)
	
	# Удаляем область атаки через короткое время
	await get_tree().create_timer(0.1).timeout
	attack_area.queue_free()

func create_attack_area(attack_range: float) -> Area3D:
	var area = Area3D.new()
	var collision_shape = CollisionShape3D.new()
	var sphere_shape = SphereShape3D.new()
	sphere_shape.radius = attack_range
	collision_shape.shape = sphere_shape
	area.add_child(collision_shape)
	
	# Позиционируем перед игроком
	area.position = Vector3(0, 0, -attack_range/2)
	
	return area

func deal_damage_to_enemy(enemy: Node, damage: float):
	if enemy.has_method("take_damage"):
		enemy.take_damage(damage)
		print("Нанесен урон врагу: ", damage)

func chop_tree(tree: Node):
	if tree.has_method("chop"):
		tree.chop()
		print("Дерево срублено")

func block():
	if not current_weapon or not weapons[current_weapon].get("can_block", false):
		return false
	
	# Тратим выносливость на блок
	if stamina < 5:
		return false
	
	stamina -= 5
	print("Блокирование атаки")
	return true

func _process(delta):
	# Восстанавливаем выносливость
	if stamina < max_stamina:
		stamina += stamina_regen_rate * delta
		stamina = min(stamina, max_stamina)

func get_stamina_percentage() -> float:
	return stamina / max_stamina

func get_current_weapon_data() -> Dictionary:
	if current_weapon and current_weapon in weapons:
		return weapons[current_weapon]
	return {}

func can_attack() -> bool:
	if not current_weapon:
		return false
	
	var weapon_data = weapons[current_weapon]
	return stamina >= weapon_data.stamina_cost
