extends StaticBody3D

# Частокол - крепкая защита от волков

@export var max_health = 150.0
var current_health = 150.0
var is_destroyed = false

@onready var health_bar = $HealthBar

func _ready():
	current_health = max_health
	setup_palisade_mesh()

func setup_palisade_mesh():
	# Создаем модель частокола
	var mesh_instance = $MeshInstance3D
	var palisade_mesh = BoxMesh.new()
	palisade_mesh.size = Vector3(1, 3, 0.3)
	mesh_instance.mesh = palisade_mesh
	
	# Создаем материал для частокола
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.5, 0.3, 0.1)  # Темно-коричневый цвет
	material.roughness = 0.9
	material.metallic = 0.0
	mesh_instance.material_override = material

func take_damage(damage: float):
	if is_destroyed:
		return
	
	current_health -= damage
	update_health_display()
	
	if current_health <= 0:
		destroy_palisade()

func update_health_display():
	health_bar.value = (current_health / max_health) * 100
	health_bar.visible = current_health < max_health

func destroy_palisade():
	is_destroyed = true
	visible = false
	collision_layer = 0
	print("Частокол разрушен")

func repair_palisade(repair_amount: float):
	if is_destroyed:
		return
	
	current_health = min(current_health + repair_amount, max_health)
	update_health_display()
	
	if current_health >= max_health:
		health_bar.visible = false

