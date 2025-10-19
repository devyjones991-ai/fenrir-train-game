# Конфигурация для тестов
class_name TestConfig

# Настройки тестирования
const ENABLE_AUTO_TESTS = true
const ENABLE_VERBOSE_OUTPUT = true
const TEST_TIMEOUT = 30.0  # секунд

# Пути к тестовым файлам
const UNIT_TEST_DIR = "tests/unit/"
const INTEGRATION_TEST_DIR = "tests/integration/"
const SCENE_TEST_DIR = "tests/scenes/"

# Список критически важных скриптов для проверки
const CRITICAL_SCRIPTS = [
	"res://scripts/managers/world_manager.gd",
	"res://scripts/player/player_controller.gd", 
	"res://scripts/train/train_movement.gd",
	"res://scripts/combat/weapon_manager.gd",
	"res://scripts/crafting/crafting_manager.gd",
	"res://scripts/building/building_manager.gd",
	"res://scripts/enemies/wolf_ai.gd",
	"res://scripts/fenrir/fenrir_boss.gd"
]

# Список обязательных ресурсов
const REQUIRED_RESOURCES = [
	"wood", "metal", "stone", "electronics", 
	"wolf_leather", "feathers", "string"
]

# Настройки для тестовых сцен
const TEST_SCENE_SETTINGS = {
	"world_size": 200,
	"resource_count": 50,
	"enemy_count": 10
}

# Цвета для вывода тестов
const COLORS = {
	"success": "✅",
	"error": "❌", 
	"warning": "⚠️",
	"info": "ℹ️",
	"debug": "🐛"
}
