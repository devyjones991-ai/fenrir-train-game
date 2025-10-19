extends StaticBody3D

# Сторожевая башня - высокая позиция для обзора и стрельбы

@export var max_health = 200.0
var current_health = 200.0
var is_destroyed = false
var detection_range = 15.0

@onready var health_bar = $HealthBar
@onready var detection_area = $DetectionArea

func _ready():
	current_health = max_health
	setup_tower_mesh()
	setup_detection()

func setup_tower_mesh():
	# Создаем модель башни
	var mesh_instance = $MeshInstance3D
	var tower_mesh = CylinderMesh.new()
	tower_mesh.height = 6
	tower_mesh.top_radius = 1.5
	tower_mesh.bottom_radius = 2
	mesh_instance.mesh = tower_mesh
	
	# Создаем материал для башни
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.4, 0.3, 0.2)  # Коричневый цвет
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func setup_detection():
	# Настраиваем зону обнаружения врагов
	detection_area.body_entered.connect(_on_enemy_detected)
	detection_area.body_exited.connect(_on_enemy_lost)

func _on_enemy_detected(body):
	if body.is_in_group("enemy"):
		print("Башня обнаружила врага: ", body.name)

func _on_enemy_lost(body):
	if body.is_in_group("enemy"):
		print("Башня потеряла врага: ", body.name)

func take_damage(damage: float):
	if is_destroyed:
		return
	
	current_health -= damage
	update_health_display()
	
	if current_health <= 0:
		destroy_tower()

func update_health_display():
	health_bar.value = (current_health / max_health) * 100
	health_bar.visible = current_health < max_health

func destroy_tower():
	is_destroyed = true
	visible = false
	collision_layer = 0
	print("Сторожевая башня разрушена")

func repair_tower(repair_amount: float):
	if is_destroyed:
		return
	
	current_health = min(current_health + repair_amount, max_health)
	update_health_display()
	
	if current_health >= max_health:
		health_bar.visible = false

func get_tower_position() -> Vector3:
	return global_position + Vector3(0, 3, 0)  # Позиция на вершине башни

