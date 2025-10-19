extends CharacterBody3D

# Фенрир - главный босс игры
# Огромный волк с тремя фазами боя

@export var max_health = 500.0
var current_health = 500.0
var is_destroyed = false

# Фазы боя
enum Phase { PHASE_1, PHASE_2, PHASE_3 }
var current_phase = Phase.PHASE_1

# Статистики по фазам
var phase_stats = {
	Phase.PHASE_1: {"speed": 3.0, "damage": 30, "attack_cooldown": 3.0},
	Phase.PHASE_2: {"speed": 4.0, "damage": 40, "attack_cooldown": 2.5},
	Phase.PHASE_3: {"speed": 5.0, "damage": 50, "attack_cooldown": 2.0}
}

# Состояние
var target = null
var is_attacking = false
var is_roaring = false
var fear_radius = 15.0
var detection_range = 25.0

@onready var detection_area = $DetectionArea
@onready var fear_zone = $FearZone
@onready var attack_timer = $AttackTimer
@onready var phase_timer = $PhaseTimer
@onready var particles = $Particles
@onready var roar_sound = $RoarSound

func _ready():
	current_health = max_health
	setup_fenrir_mesh()
	setup_ai()
	setup_particles()
	
	# Добавляем в группу врагов
	add_to_group("enemy")
	add_to_group("boss")

func setup_fenrir_mesh():
	# Создаем модель Фенрира
	var mesh_instance = $MeshInstance3D
	var fenrir_mesh = create_fenrir_mesh()
	mesh_instance.mesh = fenrir_mesh
	
	# Создаем материал для Фенрира
	var material = StandardMaterial3D.new()
	material.albedo_color = Color(0.1, 0.1, 0.1)  # Очень темный цвет
	material.roughness = 0.9
	material.metallic = 0.0
	# Добавляем свечение рун
	material.emission = Color(0.8, 0.2, 0.2, 0.3)
	material.emission_enabled = true
	mesh_instance.material_override = material

func create_fenrir_mesh() -> ArrayMesh:
	var mesh = ArrayMesh.new()
	var vertices = PackedVector3Array()
	var indices = PackedInt32Array()
	
	# Тело Фенрира (большой волк)
	vertices.append_array([
		Vector3(-2, 0, -3),
		Vector3(2, 0, -3),
		Vector3(2, 0, 3),
		Vector3(-2, 0, 3),
		Vector3(-2, 4, -3),
		Vector3(2, 4, -3),
		Vector3(2, 4, 3),
		Vector3(-2, 4, 3)
	])
	
	# Голова
	vertices.append_array([
		Vector3(-1, 4, -3),
		Vector3(1, 4, -3),
		Vector3(1, 4, -5),
		Vector3(-1, 4, -5),
		Vector3(-1, 6, -3),
		Vector3(1, 6, -3),
		Vector3(1, 6, -5),
		Vector3(-1, 6, -5)
	])
	
	# Лапы
	vertices.append_array([
		Vector3(-1.5, 0, -2),
		Vector3(-0.5, 0, -2),
		Vector3(-0.5, 0, -1),
		Vector3(-1.5, 0, -1),
		Vector3(-1.5, 2, -2),
		Vector3(-0.5, 2, -2),
		Vector3(-0.5, 2, -1),
		Vector3(-1.5, 2, -1)
	])
	
	# Индексы для тела
	indices.append_array([0,1,2, 0,2,3, 4,7,6, 4,6,5, 0,4,5, 0,5,1, 1,5,6, 1,6,2, 2,6,7, 2,7,3, 3,7,4, 3,4,0])
	
	# Индексы для головы
	indices.append_array([8,9,10, 8,10,11, 12,15,14, 12,14,13, 8,12,13, 8,13,9, 9,13,14, 9,14,10, 10,14,15, 10,15,11, 11,15,12, 11,12,8])
	
	# Индексы для лап
	indices.append_array([16,17,18, 16,18,19, 20,23,22, 20,22,21, 16,20,21, 16,21,17, 17,21,22, 17,22,18, 18,22,23, 18,23,19, 19,23,20, 19,20,16])
	
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	
	return mesh

func setup_ai():
	# Настраиваем зоны обнаружения
	detection_area.body_entered.connect(_on_target_detected)
	detection_area.body_exited.connect(_on_target_lost)
	fear_zone.body_entered.connect(_on_fear_zone_entered)
	fear_zone.body_exited.connect(_on_fear_zone_exited)
	
	# Подключаем таймеры
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	phase_timer.timeout.connect(_on_phase_timer_timeout)
	
	# Начинаем первую фазу
	start_phase(Phase.PHASE_1)

func setup_particles():
	# Настраиваем частицы магической энергии
	particles.emitting = true
	particles.amount = 100
	particles.lifetime = 3.0

func start_phase(phase: Phase):
	current_phase = phase
	var stats = phase_stats[phase]
	
	print("Фенрир переходит в фазу ", phase + 1)
	
	# Обновляем таймер атак
	attack_timer.wait_time = stats.attack_cooldown
	
	# Специальные эффекты для каждой фазы
	match phase:
		Phase.PHASE_1:
			# Обычное поведение
			pass
		Phase.PHASE_2:
			# Призываем стаю волков
			spawn_wolf_pack()
		Phase.PHASE_3:
			# Берсерк режим - увеличиваем частицы
			particles.amount = 200
			particles.lifetime = 2.0

func spawn_wolf_pack():
	# Спавним стаю волков вокруг Фенрира
	var wolf_scene = preload("res://scenes/enemies/wolf.tscn")
	
	for i in range(3):
		var wolf = wolf_scene.instantiate()
		var angle = i * 2 * PI / 3
		var offset = Vector3(cos(angle) * 5, 0, sin(angle) * 5)
		wolf.position = global_position + offset
		get_tree().current_scene.add_child(wolf)
	
	print("Фенрир призвал стаю волков!")

func _physics_process(delta):
	if is_destroyed:
		return
	
	# Обновляем поведение в зависимости от фазы
	update_behavior(delta)

func update_behavior(_delta: float):
	if not target:
		return
	
	var stats = phase_stats[current_phase]
	var direction = (target.global_position - global_position).normalized()
	
	# Движение к цели
	velocity.x = direction.x * stats.speed
	velocity.z = direction.z * stats.speed
	
	# Поворачиваем к цели
	if direction.length() > 0.1:
		look_at(global_position + direction, Vector3.UP)
	
	move_and_slide()
	
	# Проверяем атаку
	if global_position.distance_to(target.global_position) < 4.0 and not is_attacking:
		perform_attack()

func perform_attack():
	if is_attacking:
		return
	
	is_attacking = true
	attack_timer.start()
	
	var stats = phase_stats[current_phase]
	
	# Рычим перед атакой
	roar()
	
	# Наносим урон цели
	if target and target.has_method("take_damage"):
		target.take_damage(stats.damage)
		print("Фенрир атакует! Урон: ", stats.damage)

func roar():
	if is_roaring:
		return
	
	is_roaring = true
	print("Фенрир рычит!")
	
	# Запускаем звук рыка
	if roar_sound:
		roar_sound.play()
	
	# Завершаем рык через время
	await get_tree().create_timer(2.0).timeout
	is_roaring = false

func take_damage(damage: float):
	if is_destroyed:
		return
	
	current_health -= damage
	print("Фенрир получил урон: ", damage, " HP: ", current_health)
	
	# Проверяем смену фазы
	check_phase_transition()
	
	if current_health <= 0:
		destroy_fenrir()

func check_phase_transition():
	var health_percentage = current_health / max_health
	
	if health_percentage <= 0.25 and current_phase != Phase.PHASE_3:
		start_phase(Phase.PHASE_3)
	elif health_percentage <= 0.5 and current_phase == Phase.PHASE_1:
		start_phase(Phase.PHASE_2)

func destroy_fenrir():
	is_destroyed = true
	visible = false
	collision_layer = 0
	collision_mask = 0
	
	# Отключаем частицы
	particles.emitting = false
	
	print("Фенрир побежден!")
	
	# Здесь можно добавить финальную сцену или награды

func _on_target_detected(body):
	if body.is_in_group("player") or body.is_in_group("train"):
		target = body
		print("Фенрир заметил цель: ", body.name)

func _on_target_lost(body):
	if body == target:
		target = null
		print("Фенрир потерял цель")

func _on_fear_zone_entered(body):
	if body.is_in_group("player"):
		# Применяем эффект страха к игроку
		print("Игрок в зоне страха Фенрира!")

func _on_fear_zone_exited(body):
	if body.is_in_group("player"):
		print("Игрок покинул зону страха")

func _on_attack_timer_timeout():
	is_attacking = false

func _on_phase_timer_timeout():
	# Переходим к следующей фазе если здоровье позволяет
	if current_phase < Phase.PHASE_3:
		var next_phase = current_phase + 1
		start_phase(next_phase)
