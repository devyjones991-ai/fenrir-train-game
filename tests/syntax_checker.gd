extends Node

# Проверка синтаксиса всех скриптов проекта
class_name SyntaxChecker

func check_all_scripts() -> Array:
	var results = []
	var script_files = find_all_scripts()
	
	print("=== ПРОВЕРКА СИНТАКСИСА ===")
	print("Найдено скриптов: " + str(script_files.size()))
	print("")
	
	for script_path in script_files:
		var result = check_script_syntax(script_path)
		results.append(result)
		
		if result.passed:
			print("✅ " + script_path)
		else:
			print("❌ " + script_path + ": " + result.message)
	
	return results

func find_all_scripts() -> Array:
	var script_files = []
	var dir = DirAccess.open("res://")
	scan_directory(dir, script_files)
	return script_files

func scan_directory(dir: DirAccess, script_files: Array):
	if not dir:
		return
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	
	while file_name != "":
		if dir.current_is_dir() and not file_name.begins_with("."):
			var sub_dir = DirAccess.open(dir.get_current_dir() + "/" + file_name)
			scan_directory(sub_dir, script_files)
		elif file_name.ends_with(".gd"):
			script_files.append(dir.get_current_dir() + "/" + file_name)
		
		file_name = dir.get_next()
	
	dir.list_dir_end()

func check_script_syntax(script_path: String) -> Dictionary:
	var result = {"path": script_path, "passed": true, "message": ""}
	
	# Проверяем существование файла
	if not FileAccess.file_exists(script_path):
		result.passed = false
		result.message = "Файл не найден"
		return result
	
	# Загружаем скрипт
	var script = load(script_path)
	if not script:
		result.passed = false
		result.message = "Ошибка загрузки скрипта"
		return result
	
	# Проверяем что это GDScript
	if not script is GDScript:
		result.passed = false
		result.message = "Не является GDScript"
		return result
	
	# Проверяем синтаксис
	var gdscript = script as GDScript
	if gdscript.get_source_code().is_empty():
		result.passed = false
		result.message = "Пустой файл"
		return result
	
	# Дополнительные проверки
	var source_code = gdscript.get_source_code()
	var syntax_issues = check_common_issues(source_code)
	
	if syntax_issues.size() > 0:
		result.passed = false
		result.message = "Проблемы: " + ", ".join(syntax_issues)
	
	return result

func check_common_issues(source_code: String) -> Array:
	var issues = []
	
	# Проверяем на незакрытые скобки
	var open_parens = source_code.count("(")
	var close_parens = source_code.count(")")
	if open_parens != close_parens:
		issues.append("Несбалансированные скобки")
	
	var open_braces = source_code.count("{")
	var close_braces = source_code.count("}")
	if open_braces != close_braces:
		issues.append("Несбалансированные фигурные скобки")
	
	# Проверяем на незакрытые строки
	var lines = source_code.split("\n")
	for i in range(lines.size()):
		var line = lines[i]
		if line.count('"') % 2 != 0 and not line.strip_edges().ends_with('\\'):
			issues.append("Незакрытая строка в строке " + str(i + 1))
	
	# Проверяем на пустые функции
	var function_pattern = RegEx.new()
	function_pattern.compile(r'func\s+\w+\s*\([^)]*\)\s*:\s*$')
	for i in range(lines.size()):
		var line = lines[i]
		if function_pattern.search(line) and i + 1 < lines.size():
			var next_line = lines[i + 1].strip_edges()
			if next_line == "pass" or next_line == "":
				issues.append("Пустая функция в строке " + str(i + 1))
	
	return issues

func print_summary(results: Array):
	var passed = 0
	var failed = 0
	
	for result in results:
		if result.passed:
			passed += 1
		else:
			failed += 1
	
	print("")
	print("=== ИТОГИ ПРОВЕРКИ СИНТАКСИСА ===")
	print("✅ Прошло: " + str(passed))
	print("❌ Провалено: " + str(failed))
	print("Всего: " + str(results.size()))
	
	if failed > 0:
		print("")
		print("ПРОВАЛЕННЫЕ СКРИПТЫ:")
		for result in results:
			if not result.passed:
				print("  - " + result.path + ": " + result.message)
