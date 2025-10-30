# 🚀 Инструкция по Деплою УДТакси

## GitHub Pages Deployment

### Предварительные Требования:
1. Аккаунт на GitHub
2. Git установлен на компьютере
3. Flutter SDK установлен

### Шаг 1: Создание Репозитория на GitHub

1. Зайдите на [GitHub.com](https://github.com)
2. Нажмите "New Repository" (Новый репозиторий)
3. Назовите репозиторий: `udtaxi`
4. Выберите "Public" (Публичный)
5. НЕ добавляйте README, .gitignore или лицензию (они уже есть)
6. Нажмите "Create Repository"

### Шаг 2: Связка Локального Проекта с GitHub

Откройте терминал в папке проекта и выполните:

```bash
# Инициализируем Git (если еще не сделано)
git init

# Добавляем все файлы
git add .

# Создаем первый коммит
git commit -m "Initial commit: УДТакси MVP"

# Добавляем удаленный репозиторий (замените YOUR_USERNAME на ваш логин)
git remote add origin https://github.com/YOUR_USERNAME/udtaxi.git

# Отправляем код на GitHub
git branch -M main
git push -u origin main
```

### Шаг 3: Сборка для Web

```bash
# Собираем оптимизированную веб-версию
flutter build web --release --base-href "/udtaxi/"

# Примечание: --base-href нужен для корректной работы на GitHub Pages
```

### Шаг 4: Настройка GitHub Actions (Автоматический Деплой)

Создайте файл `.github/workflows/deploy.yml`:

```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout
      uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.35.4'
        channel: 'stable'
    
    - name: Get dependencies
      run: flutter pub get
    
    - name: Build web
      run: flutter build web --release --base-href "/udtaxi/"
    
    - name: Deploy to GitHub Pages
      uses: peaceiris/actions-gh-pages@v3
      with:
        github_token: ${{ secrets.GITHUB_TOKEN }}
        publish_dir: ./build/web
```

Закоммитьте и запушьте этот файл:

```bash
git add .github/workflows/deploy.yml
git commit -m "Add GitHub Actions workflow"
git push origin main
```

### Шаг 5: Активация GitHub Pages

1. Зайдите в репозиторий на GitHub
2. Перейдите в **Settings** (Настройки)
3. В левом меню выберите **Pages**
4. В разделе "Source" выберите ветку `gh-pages`
5. Корневая папка: `/ (root)`
6. Нажмите **Save**

### Шаг 6: Проверка Деплоя

После пуша на GitHub, Actions автоматически:
1. Соберет Flutter проект
2. Создаст ветку `gh-pages`
3. Задеплоит приложение

Ваше приложение будет доступно по адресу:
```
https://YOUR_USERNAME.github.io/udtaxi/
```

**Время деплоя:** ~3-5 минут

## Альтернативные Платформы для Деплоя

### 1. Vercel (Рекомендуется для Production)

**Преимущества:**
- Бесплатный SSL
- Автоматический деплой при пуше
- Быстрый CDN
- Кастомные домены

**Инструкция:**
```bash
# Установка Vercel CLI
npm i -g vercel

# Логин
vercel login

# Деплой (из корневой папки проекта)
vercel --prod
```

Настройте `vercel.json`:
```json
{
  "buildCommand": "flutter build web --release",
  "outputDirectory": "build/web",
  "framework": null
}
```

### 2. Netlify

**Преимущества:**
- Drag & Drop деплой
- Формы и функции
- Аналитика

**Инструкция:**
1. Зарегистрируйтесь на [Netlify.com](https://netlify.com)
2. Нажмите "New site from Git"
3. Выберите ваш GitHub репозиторий
4. Build command: `flutter build web --release`
5. Publish directory: `build/web`
6. Deploy!

### 3. Firebase Hosting

**Преимущества:**
- Интеграция с Firebase
- Бесплатный SSL
- CDN Google

**Инструкция:**
```bash
# Установка Firebase CLI
npm install -g firebase-tools

# Логин
firebase login

# Инициализация
firebase init hosting

# Деплой
flutter build web --release
firebase deploy --only hosting
```

## Обновление Приложения

### Простое обновление через Git:

```bash
# 1. Внесите изменения в код

# 2. Соберите заново
flutter build web --release --base-href "/udtaxi/"

# 3. Закоммитьте изменения
git add .
git commit -m "Update: описание изменений"

# 4. Запушьте на GitHub
git push origin main

# GitHub Actions автоматически задеплоит новую версию
```

## Настройка Кастомного Домена

### Для GitHub Pages:

1. Купите домен (например, на reg.ru, nic.ru)
2. В настройках DNS добавьте записи:
   ```
   A     @     185.199.108.153
   A     @     185.199.109.153
   A     @     185.199.110.153
   A     @     185.199.111.153
   CNAME www   YOUR_USERNAME.github.io
   ```
3. В репозитории создайте файл `CNAME` в папке `web/`:
   ```
   udtaxi.ru
   ```
4. В настройках Pages на GitHub укажите ваш домен

### Для Vercel:

1. В дашборде Vercel зайдите в Settings → Domains
2. Добавьте ваш домен
3. Следуйте инструкциям для настройки DNS

## Мониторинг и Аналитика

### Google Analytics для Flutter Web:

1. Создайте аккаунт в [Google Analytics](https://analytics.google.com)
2. Получите Measurement ID
3. Добавьте в `web/index.html`:
   ```html
   <!-- Google Analytics -->
   <script async src="https://www.googletagmanager.com/gtag/js?id=G-XXXXXXXXXX"></script>
   <script>
     window.dataLayer = window.dataLayer || [];
     function gtag(){dataLayer.push(arguments);}
     gtag('js', new Date());
     gtag('config', 'G-XXXXXXXXXX');
   </script>
   ```

## Производительность

### Оптимизация Build:

```bash
# Сборка с tree-shaking и минификацией
flutter build web \
  --release \
  --web-renderer canvaskit \
  --source-maps \
  --pwa-strategy offline-first

# Для PWA с offline режимом
flutter build web --release --pwa-strategy offline-first
```

### Размер Bundle:

Проверить размер:
```bash
du -sh build/web
```

Типичные размеры:
- Без оптимизации: ~15-20 MB
- С оптимизацией: ~5-8 MB
- Gzip сжатие: ~2-3 MB

## Troubleshooting (Решение Проблем)

### Проблема: Белый экран после деплоя

**Решение:**
```bash
# Убедитесь, что указали правильный base-href
flutter build web --release --base-href "/udtaxi/"

# Проверьте путь в web/index.html
<base href="/udtaxi/">
```

### Проблема: Assets не загружаются

**Решение:**
Проверьте `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/icons/
    - assets/images/
```

### Проблема: Fonts не отображаются

**Решение:**
```bash
# Пересоберите с включением всех ресурсов
flutter clean
flutter pub get
flutter build web --release
```

## CI/CD Pipeline (Продвинутый)

Полный workflow для автоматического тестирования и деплоя:

`.github/workflows/ci-cd.yml`:
```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.35.4'
    - run: flutter pub get
    - run: flutter analyze
    - run: flutter test

  deploy:
    needs: test
    if: github.ref == 'refs/heads/main'
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v3
    - uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.35.4'
    - run: flutter pub get
    - run: flutter build web --release --base-href "/udtaxi/"
    - uses: peaceiris/actions-gh-pages@v3
      with:
        github_token: ${{ secrets.GITHUB_TOKEN }}
        publish_dir: ./build/web
```

## Безопасность

### Environment Variables:

Для секретных ключей используйте GitHub Secrets:

1. В репозитории: Settings → Secrets → Actions
2. Добавьте секреты (FIREBASE_API_KEY, MAPBOX_TOKEN, и т.д.)
3. Используйте в workflow:
   ```yaml
   env:
     FIREBASE_API_KEY: ${{ secrets.FIREBASE_API_KEY }}
   ```

## Заключение

После выполнения всех шагов:
- ✅ Ваше приложение доступно онлайн
- ✅ Автоматический деплой при каждом пуше
- ✅ Бесплатный хостинг
- ✅ HTTPS из коробки
- ✅ PWA поддержка

**Полезные ссылки:**
- [Flutter Web Docs](https://docs.flutter.dev/platform-integration/web)
- [GitHub Pages Docs](https://docs.github.com/en/pages)
- [GitHub Actions Docs](https://docs.github.com/en/actions)

---

**Удачного деплоя! 🚀**
