@echo off
chcp 65001 >nul
echo ========================================
echo    ЗАГРУЗКА НА GITHUB
echo ========================================
echo.

echo 1. Инициализация Git...
git init

echo.
echo 2. Добавление всех файлов...
git add .

echo.
echo 3. Первый коммит...
git commit -m "Initial commit: Fenrir Train Game v0.1.0-alpha"

echo.
echo 4. Настройка ветки main...
git branch -M main

echo.
echo 5. Подключение к GitHub...
git remote add origin https://github.com/devyjones991-ai/fenrir-train-game.git

echo.
echo 6. Отправка на GitHub...
git push -u origin main

echo.
echo ========================================
echo    ГОТОВО! ПРОЕКТ ЗАГРУЖЕН НА GITHUB!
echo ========================================
echo.
echo Ссылка: https://github.com/devyjones991-ai/fenrir-train-game
echo.
pause
