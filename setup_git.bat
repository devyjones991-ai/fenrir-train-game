@echo off
echo ========================================
echo    НАСТРОЙКА GIT ДЛЯ ПРОЕКТА
echo ========================================
echo.

echo Инициализация Git репозитория...
git init

echo.
echo Добавление файлов в индекс...
git add .

echo.
echo Создание первого коммита...
git commit -m "Initial commit: Fenrir Train Game v0.1.0-alpha"

echo.
echo ========================================
echo    GIT НАСТРОЕН УСПЕШНО!
echo ========================================
echo.
echo Следующие шаги:
echo 1. Создайте репозиторий на GitHub.com
echo 2. Выполните команды:
echo    git remote add origin https://github.com/YOUR_USERNAME/fenrir-train-game.git
echo    git branch -M main
echo    git push -u origin main
echo.
echo Подробная инструкция в файле GITHUB_SETUP.md
echo.
pause
