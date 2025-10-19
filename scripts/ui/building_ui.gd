extends Control

# UI для строительства в стиле Valheim
# Минималистичный интерфейс для выбора построек

var building_manager: Node
var selected_building = ""

@onready var building_list = $BuildingPanel/BuildingList
@onready var build_button = $BuildingPanel/BuildButton
@onready var cancel_button = $BuildingPanel/CancelButton

func _ready():
	# Подключаем сигналы
	building_list.item_selected.connect(_on_building_selected)
	build_button.pressed.connect(_on_build_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	
	# Получаем менеджер строительства
	building_manager = get_tree().get_first_node_in_group("building_manager")
	if not building_manager:
		# Создаем менеджер строительства если его нет
		building_manager = preload("res://scripts/building/building_manager.gd").new()
		building_manager.name = "BuildingManager"
		get_tree().root.add_child(building_manager)
	
	# Заполняем список построек
	setup_building_list()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		hide_building_ui()

func show_building_ui():
	visible = true
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func hide_building_ui():
	visible = false
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func setup_building_list():
	building_list.clear()
	
	# Добавляем постройки в список
	var buildings = [
		{"id": "wooden_wall", "name": "Деревянная стена", "cost": "8 дерево, 2 металл"},
		{"id": "palisade", "name": "Частокол", "cost": "12 дерево, 3 металл"},
		{"id": "watchtower", "name": "Сторожевая башня", "cost": "20 дерево, 8 металл, 10 камень"},
		{"id": "campfire", "name": "Костёр", "cost": "5 дерево, 3 камень"},
		{"id": "spike_trap", "name": "Ловушка-шипы", "cost": "6 дерево, 4 металл"}
	]
	
	for building in buildings:
		var item_text = building.name + " (" + building.cost + ")"
		building_list.add_item(item_text)
		building_list.set_item_metadata(building_list.get_item_count() - 1, building.id)

func _on_building_selected(index: int):
	if index < 0:
		return
	
	selected_building = building_list.get_item_metadata(index)
	build_button.disabled = false
	print("Выбрана постройка: ", selected_building)

func _on_build_pressed():
	if selected_building == "":
		return
	
	# Проверяем, хватает ли ресурсов
	var world = get_tree().get_first_node_in_group("world")
	if world and world.has_method("get_resources"):
		var player_resources = world.get_resources()
		if not building_manager.can_afford_building(selected_building, player_resources):
			print("Недостаточно ресурсов для постройки")
			return
	
	# Начинаем строительство
	building_manager.start_building(selected_building)
	hide_building_ui()
	
	# Списываем ресурсы
	if world and world.has_method("get_resources"):
		var player_resources = world.get_resources()
		building_manager.consume_building_materials(selected_building, player_resources)
		world.update_resource_ui()

func _on_cancel_pressed():
	hide_building_ui()

