# 🚀 Инструкция по размещению на бесплатном хостинге

## ✅ Веб-версия уже собрана!
Папка `build/web` содержит готовые файлы для размещения.

---

## 🌐 Вариант 1: Netlify (Самый простой - РЕКОМЕНДУЕТСЯ)

### Способ 1: Drag & Drop (Без регистрации на GitHub)

1. **Откройте сайт:** https://app.netlify.com/drop
2. **Перетащите папку** `build/web` на страницу
3. **Готово!** Сайт будет доступен по ссылке типа: `https://random-name-123.netlify.app`

### Способ 2: Через Netlify CLI (Более профессионально)

1. **Установите Netlify CLI:**
   ```bash
   npm install -g netlify-cli
   ```

2. **Войдите в Netlify:**
   ```bash
   netlify login
   ```

3. **Задеплойте:**
   ```bash
   cd build/web
   netlify deploy --prod
   ```

4. **Следуйте инструкциям** - сайт будет размещен!

---

## 🔥 Вариант 2: Vercel (Альтернатива)

1. **Откройте:** https://vercel.com
2. **Зарегистрируйтесь** (можно через GitHub)
3. **Нажмите "Add New Project"**
4. **Перетащите папку** `build/web` или используйте CLI:
   ```bash
   npm install -g vercel
   cd build/web
   vercel --prod
   ```

---

## 📦 Вариант 3: Firebase Hosting (От Google)

1. **Установите Firebase CLI:**
   ```bash
   npm install -g firebase-tools
   ```

2. **Войдите:**
   ```bash
   firebase login
   ```

3. **Инициализируйте проект:**
   ```bash
   cd build/web
   firebase init hosting
   ```
   - Выберите существующий проект или создайте новый
   - Public directory: `.` (точка)
   - Single-page app: `Yes`
   - GitHub: `No`

4. **Задеплойте:**
   ```bash
   firebase deploy
   ```

---

## 🎯 Вариант 4: GitHub Pages (Если есть GitHub)

1. **Создайте репозиторий на GitHub**
2. **Скопируйте содержимое** `build/web` в репозиторий
3. **Включите GitHub Pages** в настройках репозитория
4. **Выберите папку** с файлами

---

## ⚡ Быстрый деплой через Netlify (Drag & Drop)

**Самый простой способ:**

1. Откройте: https://app.netlify.com/drop
2. Откройте папку `finance_assistant_flutter/build/web` в проводнике
3. Перетащите ВСЕ файлы из папки `web` на страницу Netlify
4. Через 30 секунд получите ссылку на ваш сайт!

---

## 📝 После деплоя:

- ✅ Сайт будет доступен по ссылке
- ✅ Можно настроить свой домен (опционально)
- ✅ Автоматическое HTTPS
- ✅ Бесплатно навсегда!

---

## 🔄 Обновление сайта:

После изменений в коде:

1. **Соберите заново:**
   ```bash
   flutter build web --release
   ```

2. **Задеплойте снова** (через drag & drop или CLI)

---

**Рекомендация:** Используйте **Netlify Drag & Drop** - это самый быстрый способ!


