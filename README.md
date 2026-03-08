# Imposter (Flutter)

Миграция игры «Imposter» с Kivy на Flutter. Всё локально, без бэкенда.

## Запуск

```bash
cd imposter_flutter
flutter pub get
flutter run
```

Для выбора устройства: `flutter run -d chrome` или `flutter run -d <device_id>`.

## Ресурсы

- **Слова:** `assets/words_hy.json` — уже скопирован из `data/words_hy.json`.
- **Фон и логотип:** при необходимости скопируйте из корневого `assets/` в `imposter_flutter/assets/`:
  - `menu.JPG` → `assets/menu.jpg` (главное меню)
  - `logo.JPG` → `assets/logo.jpg` (логотип на меню)
  - `menu_blur.JPG` → `assets/menu_blur.jpg` (размытый фон для остальных экранов)

Если этих файлов нет, приложение покажет тёмный фон вместо картинок.

## GitHub Pages (веб-версия)

При пуше в ветку `main` GitHub Actions собирает Flutter Web и публикует на GitHub Pages.

**Включение:** в репозитории **Settings → Pages → Build and deployment**: Source = **GitHub Actions**. После первого пуша с workflow сайт будет доступен по адресу:

**https://meritsaturyan.github.io/imposter-flutter/**
