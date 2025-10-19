# Настройка GitHub для проекта "Поезд Фенрира"

## 🚀 Пошаговая инструкция

### 1. Создание репозитория на GitHub

1. Зайдите на [GitHub.com](https://github.com)
2. Нажмите **"New repository"** (зеленая кнопка)
3. Заполните поля:
   - **Repository name:** `fenrir-train-game`
   - **Description:** `Викингская survival-игра в стиле Valheim с поездом и мистическим боссом`
   - **Visibility:** Public (или Private, если хотите)
   - **Initialize:** НЕ ставьте галочки (у нас уже есть файлы)

4. Нажмите **"Create repository"**

### 2. Инициализация Git в проекте

Откройте терминал в папке проекта и выполните:

```bash
# Инициализация Git
git init

# Добавление всех файлов
git add .

# Первый коммит
git commit -m "Initial commit: Fenrir Train Game v0.1.0-alpha"

# Добавление удаленного репозитория (замените YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/fenrir-train-game.git

# Переименование основной ветки в main
git branch -M main

# Отправка на GitHub
git push -u origin main
```

### 3. Настройка GitHub Actions

После первого push GitHub автоматически запустит тесты из файла `.github/workflows/test.yml`.

### 4. Обновление README

Не забудьте заменить `username` в README.md на свой GitHub username:

```markdown
[![Tests](https://github.com/YOUR_USERNAME/fenrir-train-game/workflows/Test%20Godot%20Project/badge.svg)](https://github.com/YOUR_USERNAME/fenrir-train-game/actions)
```

### 5. Дополнительные настройки

#### Включение Issues и Wiki:
1. Зайдите в Settings репозитория
2. В разделе "Features" включите:
   - ✅ Issues
   - ✅ Wiki
   - ✅ Discussions

#### Настройка веток:
1. В Settings → Branches
2. Установите `main` как default branch
3. Включите "Require pull request reviews"

### 6. Создание первого Issue

Создайте Issue с тегом "enhancement":
- **Title:** "Добавить 3D модели в Valheim-стиле"
- **Description:** "Нужны low-poly модели для деревьев, поезда, зданий и оружия"

### 7. Создание первого Release

1. Зайдите в Releases
2. Нажмите "Create a new release"
3. Заполните:
   - **Tag version:** `v0.1.0-alpha`
   - **Release title:** "Fenrir Train Game - Alpha Release"
   - **Description:** "Первая альфа-версия игры с базовой функциональностью"

## 🔧 Полезные команды Git

```bash
# Проверка статуса
git status

# Добавление изменений
git add .
git commit -m "Описание изменений"

# Отправка на GitHub
git push origin main

# Создание новой ветки
git checkout -b feature/new-feature

# Слияние веток
git checkout main
git merge feature/new-feature

# Просмотр истории
git log --oneline
```

## 📋 Чек-лист готовности

- [ ] Репозиторий создан на GitHub
- [ ] Git инициализирован локально
- [ ] Первый коммит отправлен
- [ ] GitHub Actions работают
- [ ] README обновлен с правильным username
- [ ] Issues включены
- [ ] Первый Issue создан
- [ ] Лицензия MIT добавлена

## 🎯 Следующие шаги

1. **Добавьте скриншоты** игры в README
2. **Создайте Issues** для планирования задач
3. **Настройте ветки** для разных фич
4. **Добавьте Contributors** если работаете в команде
5. **Создайте Wiki** с подробной документацией

## 🆘 Если что-то пошло не так

### Ошибка "remote origin already exists":
```bash
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/fenrir-train-game.git
```

### Ошибка "failed to push":
```bash
git pull origin main --allow-unrelated-histories
git push origin main
```

### Сброс к последнему коммиту:
```bash
git reset --hard HEAD
```

---

**Удачи с настройкой GitHub! 🚀**
