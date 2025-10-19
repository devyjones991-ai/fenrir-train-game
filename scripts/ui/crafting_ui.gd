extends Control

# UI для крафта в стиле Valheim
# Минималистичный интерфейс с викингской тематикой

var crafting_manager: Node
var current_category = "weapon"
var selected_recipe = ""
var player_resources = {}

@onready var recipe_list = $CraftingPanel/RecipeList
@onready var recipe_name = $CraftingPanel/RecipeInfo/RecipeName
@onready var recipe_description = $CraftingPanel/RecipeInfo/RecipeDescription
@onready var materials_list = $CraftingPanel/RecipeInfo/MaterialsList
@onready var craft_button = $CraftingPanel/RecipeInfo/CraftButton
@onready var close_button = $CraftingPanel/CloseButton
@onready var building_button = $CraftingPanel/BuildingButton

func _ready():
	# Подключаем сигналы
	recipe_list.item_selected.connect(_on_recipe_selected)
	craft_button.pressed.connect(_on_craft_pressed)
	close_button.pressed.connect(_on_close_pressed)
	building_button.pressed.connect(_on_building_pressed)
	
	# Подключаем табы категорий
	var tabs = $CraftingPanel/CategoryTabs
	for i in range(tabs.get_child_count()):
		var tab = tabs.get_child(i)
		tab.pressed.connect(_on_category_tab_pressed.bind(tab.text))
	
	# Получаем менеджер крафта
	crafting_manager = get_tree().get_first_node_in_group("crafting_manager")
	if not crafting_manager:
		# Создаем менеджер крафта если его нет
		crafting_manager = preload("res://scripts/crafting/crafting_manager.gd").new()
		crafting_manager.name = "CraftingManager"
		crafting_manager.add_to_group("crafting_manager")
		get_tree().root.add_child(crafting_manager)
	
	# Обновляем ресурсы игрока
	update_player_resources()
	
	# Показываем рецепты по умолчанию
	show_category("Оружие")

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		hide_crafting_ui()

func show_crafting_ui():
	visible = true
	update_player_resources()
	show_category(current_category)
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func hide_crafting_ui():
	visible = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func update_player_resources():
	# Получаем ресурсы игрока из глобального менеджера
	var world = get_tree().get_first_node_in_group("world")
	if world and world.has_method("get_resources"):
		player_resources = world.get_resources()
	else:
		# Заглушка для тестирования
		player_resources = {
			"wood": 50,
			"metal": 30,
			"stone": 20,
			"wolf_leather": 10,
			"feathers": 15,
			"string": 5
		}

func show_category(category_name: String):
	current_category = category_name.to_lower()
	recipe_list.clear()
	
	var category_recipes = crafting_manager.get_recipes_by_category(current_category)
	
	for recipe_id in category_recipes:
		var recipe = crafting_manager.get_recipe(recipe_id)
		var recipe_text = recipe.get("name", "Неизвестный предмет")
		
		# Проверяем, можем ли создать предмет
		var can_craft = crafting_manager.can_craft(recipe_id, player_resources)
		if not can_craft:
			recipe_text += " (недостаточно ресурсов)"
		
		recipe_list.add_item(recipe_text)
		recipe_list.set_item_metadata(recipe_list.get_item_count() - 1, recipe_id)

func _on_category_tab_pressed(category_text: String):
	show_category(category_text)

func _on_recipe_selected(index: int):
	if index < 0:
		return
	
	selected_recipe = recipe_list.get_item_metadata(index)
	var recipe = crafting_manager.get_recipe(selected_recipe)
	
	# Обновляем информацию о рецепте
	recipe_name.text = recipe.get("name", "Неизвестный предмет")
	recipe_description.text = recipe.get("description", "")
	
	# Показываем необходимые материалы
	update_materials_display(recipe)
	
	# Проверяем, можем ли создать предмет
	var can_craft = crafting_manager.can_craft(selected_recipe, player_resources)
	craft_button.disabled = not can_craft

func update_materials_display(recipe: Dictionary):
	# Очищаем список материалов
	for child in materials_list.get_children():
		child.queue_free()
	
	var materials = recipe.get("materials", {})
	
	if materials.is_empty():
		var label = Label.new()
		label.text = "Материалы не требуются"
		materials_list.add_child(label)
		return
	
	for mat in materials:
		var required = materials[mat]
		var available = player_resources.get(mat, 0)
		
		var material_label = Label.new()
		var material_name = get_material_display_name(mat)
		material_label.text = material_name + ": " + str(available) + "/" + str(required)
		
		# Красный цвет если недостаточно ресурсов
		if available < required:
			material_label.modulate = Color.RED
		else:
			material_label.modulate = Color.WHITE
		
		materials_list.add_child(material_label)

func get_material_display_name(material_id: String) -> String:
	match material_id:
		"wood": return "Дерево"
		"metal": return "Металл"
		"stone": return "Камень"
		"wolf_leather": return "Кожа волка"
		"feathers": return "Перья"
		"string": return "Верёвка"
		"electronics": return "Электроника"
		_: return material_id.capitalize()

func _on_craft_pressed():
	if selected_recipe == "":
		return
	
	var result = crafting_manager.craft_item(selected_recipe, player_resources)
	
	if result.success:
		print("Создан предмет: ", result.item_name)
		# Обновляем ресурсы игрока
		update_player_resources()
		# Обновляем отображение
		show_category(current_category)
		# Очищаем выбор
		selected_recipe = ""
		recipe_name.text = "Выберите рецепт"
		recipe_description.text = ""
		craft_button.disabled = true
		
		# Очищаем список материалов
		for child in materials_list.get_children():
			child.queue_free()
	else:
		print("Ошибка крафта: ", result.message)

func _on_close_pressed():
	hide_crafting_ui()

func _on_building_pressed():
	# Открываем UI строительства
	hide_crafting_ui()
	
	var building_ui_scene = preload("res://scenes/ui/building_ui.tscn")
	var building_ui = building_ui_scene.instantiate()
	get_tree().root.add_child(building_ui)
	building_ui.show_building_ui()
