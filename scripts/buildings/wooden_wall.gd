extends StaticBody3D

# Деревянная стена - базовая защита от волков

@export var max_health = 100.0
var current_health = 100.0
var is_destroyed = false

@onready var health_bar = $HealthBar

func _ready():
	current_health = max_health
	setup_wall_mesh()

func setup_wall_mesh():
	# Создаем модель стены
	var mesh_instance = $MeshInstance3D
	var wall_mesh = BoxMesh.new()
	wall_mesh.size = Vector3(2, 2, 0.2)
	mesh_instance.mesh = wall_mesh
	
	# Создаем материал для стены
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.6, 0.4, 0.2)  # Коричневый цвет дерева
	material.roughness = 0.8
	material.metallic = 0.0
	mesh_instance.material_override = material

func take_damage(damage: float):
	if is_destroyed:
		return
	
	current_health -= damage
	update_health_display()
	
	if current_health <= 0:
		destroy_wall()

func update_health_display():
	health_bar.value = (current_health / max_health) * 100
	health_bar.visible = current_health < max_health

func destroy_wall():
	is_destroyed = true
	visible = false
	collision_layer = 0
	print("Деревянная стена разрушена")

func repair_wall(repair_amount: float):
	if is_destroyed:
		return
	
	current_health = min(current_health + repair_amount, max_health)
	update_health_display()
	
	if current_health >= max_health:
		health_bar.visible = false

