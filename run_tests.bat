@echo off
echo ========================================
echo    ТЕСТИРОВАНИЕ "ПОЕЗД ФЕНРИРА"
echo ========================================
echo.

echo Запуск проверки проекта...
godot --headless --script check_project.gd

echo.
echo ========================================
echo    ЗАПУСК ПОЛНЫХ ТЕСТОВ
echo ========================================
echo.

echo Запуск всех тестов...
godot --headless --script tests/test_runner.gd

echo.
echo ========================================
echo    ПРОВЕРКА СИНТАКСИСА
echo ========================================
echo.

echo Проверка синтаксиса всех скриптов...
godot --headless --script tests/syntax_checker.gd

echo.
echo Тестирование завершено!
pause
