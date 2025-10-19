extends StaticBody3D

# Костёр - освещение и отпугивание врагов

@export var max_health = 50.0
var current_health = 50.0
var is_destroyed = false
var fuel_amount = 100.0
var max_fuel = 100.0
var burn_rate = 1.0  # Топливо сгорает за 100 секунд

@onready var light_3d = $Light3D
@onready var particles = $Particles

func _ready():
	current_health = max_health
	setup_campfire_mesh()
	setup_particles()

func setup_campfire_mesh():
	# Создаем модель костра
	var mesh_instance = $MeshInstance3D
	var fire_mesh = CylinderMesh.new()
	fire_mesh.height = 0.3
	fire_mesh.top_radius = 0.8
	fire_mesh.bottom_radius = 0.8
	mesh_instance.mesh = fire_mesh
	
	# Создаем материал для костра
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.3, 0.2, 0.1)  # Темно-коричневый
	material.roughness = 0.9
	material.metallic = 0.0
	mesh_instance.material_override = material

func setup_particles():
	# Настраиваем частицы огня
	particles.emitting = true
	particles.amount = 50
	particles.lifetime = 2.0

func _process(delta):
	# Топливо постепенно сгорает
	if fuel_amount > 0:
		fuel_amount -= burn_rate * delta
		fuel_amount = max(0, fuel_amount)
		
		# Обновляем интенсивность света и частиц
		var intensity = fuel_amount / max_fuel
		light_3d.light_energy = intensity
		particles.amount = int(50 * intensity)
		
		if fuel_amount <= 0:
			extinguish_fire()

func extinguish_fire():
	light_3d.light_energy = 0
	particles.emitting = false
	print("Костёр погас")

func add_fuel(amount: float):
	fuel_amount = min(fuel_amount + amount, max_fuel)
	if not particles.emitting:
		particles.emitting = true
	print("Добавлено топливо: ", amount)

func take_damage(damage: float):
	if is_destroyed:
		return
	
	current_health -= damage
	if current_health <= 0:
		destroy_campfire()

func destroy_campfire():
	is_destroyed = true
	visible = false
	collision_layer = 0
	light_3d.light_energy = 0
	particles.emitting = false
	print("Костёр разрушен")

func is_burning() -> bool:
	return fuel_amount > 0 and not is_destroyed

func get_light_intensity() -> float:
	return fuel_amount / max_fuel

