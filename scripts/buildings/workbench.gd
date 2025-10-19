extends StaticBody3D

# Верстак для крафта
# Интерактивный объект, открывающий UI крафта

@onready var highlight = $Highlight
@onready var interaction_area = $InteractionArea

var is_highlighted = false
var crafting_ui_scene = preload("res://scenes/ui/crafting_ui.tscn")
var crafting_ui: Control

func _ready():
	setup_workbench_mesh()
	
	# Подключаем сигналы
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

func setup_workbench_mesh():
	# Создаем модель верстака
	var mesh_instance = $MeshInstance3D
	var workbench_mesh = BoxMesh.new()
	workbench_mesh.size = Vector3(2, 0.8, 1)
	mesh_instance.mesh = workbench_mesh
	
	# Создаем материал для верстака
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.4, 0.3, 0.2)  # Коричневый цвет дерева
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material
	
	# Настраиваем подсветку
	highlight.mesh = workbench_mesh
	var highlight_material = StandardMaterial3D.new()
	highlight_material.albedo_color = Color(0.8, 0.6, 0.2, 0.3)
	highlight_material.flags_transparent = true
	highlight_material.flags_unshaded = true
	highlight.material_override = highlight_material

func _on_body_entered(body):
	if body.name == "Player":
		highlight_workbench()

func _on_body_exited(body):
	if body.name == "Player":
		unhighlight_workbench()

func highlight_workbench():
	if not is_highlighted:
		is_highlighted = true
		highlight.visible = true
		print("Верстак подсвечен - нажмите E для крафта")

func unhighlight_workbench():
	if is_highlighted:
		is_highlighted = false
		highlight.visible = false

func interact():
	# Открываем UI крафта
	if not crafting_ui:
		crafting_ui = crafting_ui_scene.instantiate()
		get_tree().root.add_child(crafting_ui)
	
	crafting_ui.show_crafting_ui()
	print("Открыт верстак для крафта")

