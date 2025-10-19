@echo off
echo ========================================
echo    ПОЛНАЯ НАСТРОЙКА GITHUB
echo ========================================
echo.

echo 1. Инициализация Git...
git init

echo.
echo 2. Добавление файлов...
git add .

echo.
echo 3. Первый коммит...
git commit -m "Initial commit: Fenrir Train Game v0.1.0-alpha"

echo.
echo 4. Настройка ветки main...
git branch -M main

echo.
echo ========================================
echo    ЛОКАЛЬНЫЙ GIT НАСТРОЕН!
echo ========================================
echo.
echo Теперь нужно:
echo.
echo 1. Создать репозиторий на GitHub.com:
echo    - Название: fenrir-train-game
echo    - Описание: Викингская survival-игра в стиле Valheim
echo    - Публичный или приватный
echo.
echo 2. После создания репозитория выполните:
echo    git remote add origin https://github.com/YOUR_USERNAME/fenrir-train-game.git
echo    git push -u origin main
echo.
echo 3. Замените YOUR_USERNAME на свой GitHub username
echo.
echo Подробная инструкция в файле GITHUB_SETUP.md
echo.
echo Нажмите любую клавишу для открытия GitHub...
pause
start https://github.com/new
