extends Node

# Менеджер крафта - управляет рецептами и созданием предметов
# В стиле Valheim с викингской тематикой

var recipes = {}
var available_recipes = []

func _ready():
	setup_recipes()
	print("Система крафта инициализирована")

func setup_recipes():
	# Оружие
	add_recipe("simple_spear", {
		"name": "Простое копьё",
		"category": "weapon",
		"materials": {"wood": 5, "metal": 2},
		"description": "Базовое копьё для ближнего боя"
	})
	
	add_recipe("wooden_axe", {
		"name": "Деревянный топор",
		"category": "tool",
		"materials": {"wood": 8, "metal": 3},
		"description": "Топор для рубки деревьев и боя"
	})
	
	add_recipe("wooden_shield", {
		"name": "Деревянный щит",
		"category": "weapon",
		"materials": {"wood": 10, "wolf_leather": 5},
		"description": "Защитный щит из дерева и кожи"
	})
	
	add_recipe("bow", {
		"name": "Лук",
		"category": "weapon",
		"materials": {"wood": 6, "string": 3},
		"description": "Деревянный лук для дальнего боя"
	})
	
	add_recipe("arrows", {
		"name": "Стрелы",
		"category": "ammo",
		"materials": {"wood": 2, "feathers": 1, "stone": 1},
		"amount": 10,
		"description": "Стрелы для лука"
	})
	
	# Строительство
	add_recipe("wooden_wall", {
		"name": "Деревянная стена",
		"category": "building",
		"materials": {"wood": 8, "metal": 2},
		"description": "Защитная стена из дерева"
	})
	
	add_recipe("palisade", {
		"name": "Частокол",
		"category": "building",
		"materials": {"wood": 12, "metal": 3},
		"description": "Крепкий частокол для обороны"
	})
	
	add_recipe("watchtower", {
		"name": "Сторожевая башня",
		"category": "building",
		"materials": {"wood": 20, "metal": 8, "stone": 10},
		"description": "Высокая башня для обзора"
	})
	
	add_recipe("campfire", {
		"name": "Костёр",
		"category": "building",
		"materials": {"wood": 5, "stone": 3},
		"description": "Костёр для освещения и тепла"
	})
	
	add_recipe("spike_trap", {
		"name": "Ловушка-шипы",
		"category": "trap",
		"materials": {"wood": 6, "metal": 4},
		"description": "Ловушка с острыми шипами"
	})
	
	add_recipe("workbench", {
		"name": "Верстак",
		"category": "building",
		"materials": {"wood": 15, "metal": 5, "stone": 8},
		"description": "Верстак для крафта предметов"
	})

func add_recipe(recipe_id: String, recipe_data: Dictionary):
	recipes[recipe_id] = recipe_data
	available_recipes.append(recipe_id)

func can_craft(recipe_id: String, player_resources: Dictionary) -> bool:
	if not recipe_id in recipes:
		return false
	
	var recipe = recipes[recipe_id]
	var materials = recipe.get("materials", {})
	
	for material in materials:
		var required = materials[material]
		var available = player_resources.get(material, 0)
		if available < required:
			return false
	
	return true

func craft_item(recipe_id: String, player_resources: Dictionary) -> Dictionary:
	if not can_craft(recipe_id, player_resources):
		return {"success": false, "message": "Недостаточно ресурсов"}
	
	var recipe = recipes[recipe_id]
	var materials = recipe.get("materials", {})
	
	# Списываем ресурсы
	for material in materials:
		var required = materials[material]
		player_resources[material] -= required
	
	var result = {
		"success": true,
		"item_id": recipe_id,
		"item_name": recipe.get("name", "Неизвестный предмет"),
		"amount": recipe.get("amount", 1),
		"category": recipe.get("category", "misc")
	}
	
	print("Создан предмет: ", result.item_name)
	return result

func get_available_recipes() -> Array:
	return available_recipes

func get_recipe(recipe_id: String) -> Dictionary:
	return recipes.get(recipe_id, {})

func get_recipes_by_category(category: String) -> Array:
	var category_recipes = []
	for recipe_id in available_recipes:
		var recipe = recipes[recipe_id]
		if recipe.get("category", "") == category:
			category_recipes.append(recipe_id)
	return category_recipes

