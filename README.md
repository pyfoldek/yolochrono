<p align="center"><img src="docs/icon.webp" width="120" alt="YoloChrono"></p>

<h1 align="center">YoloChrono</h1>

<p align="center">Будильник, который считает циклы сна.<br>Часы, таймер и секундомер без доступа в интернет</p>

<p align="center">
  <img src="https://img.shields.io/badge/Android-6%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android: 6+">
  <a href="https://github.com/vicolo-dev/chrono"><img src="https://img.shields.io/badge/%D0%BE%D1%81%D0%BD%D0%BE%D0%B2%D0%B0-Chrono-6750A4?style=for-the-badge" alt="основа: Chrono"></a>
  <img src="https://img.shields.io/badge/%D0%BB%D0%B8%D1%86%D0%B5%D0%BD%D0%B7%D0%B8%D1%8F-GPL--3.0-4F378B?style=for-the-badge" alt="лицензия: GPL-3.0">
</p>

<p align="center"><a href="https://yolo.pyfold.org"><b>Скачать APK</b></a></p>

<p align="center">
  <img src="docs/screens/alarms.webp" width="24%" alt="Будильники">
  <img src="docs/screens/clock.webp" width="24%" alt="Часы">
  <img src="docs/screens/timer.webp" width="24%" alt="Таймер">
  <img src="docs/screens/light.webp" width="24%" alt="Светлая тема">
</p>

## Что нового по сравнению с Chrono

**Приватность**
- У приложения нет разрешения на доступ в интернет, сборка это проверяет
- Названия будильников можно скрыть в уведомлениях
- Запрет снимков экрана и скрытие в списке недавних приложений
- Журнал по умолчанию выключен и стирается одной кнопкой

**Функции**
- Сон: подбирает время подъёма или отхода ко сну по 90-минутным циклам и ставит будильник
- Ночные часы: чёрный экран, яркость жестом, цифры понемногу сдвигаются, чтобы не выжигать OLED
- Быстрые будильники на 15 и 30 минут, 1, 2 и 8 часов в одно нажатие
- Время до ближайшего будильника на главном экране

**Оформление**
- Цвета из обоев или свой цвет, чёрный фон для AMOLED
- Скругление углов, плотность карточек, размер часов и толщина цифр
- Плавающая нижняя панель и крупные карточки в стиле Yologram

**Скорость**
- Часы без секунд перерисовываются раз в минуту, а не каждую секунду
- Системные мелодии запрашиваются только при первом запуске
- Нет записи журнала и сбора стека вызовов, пока журнал выключен

Задания для отключения будильника, расписания, метки, фильтры, мировое время и виджеты остались от Chrono.

## Сборка

Нужен Flutter 3.22.2 и Java 17.

```bash
flutter pub get
flutter build apk --debug --flavor dev
```

APK для телефона собирает GitHub Actions, он лежит в результатах сборки под именем `apk`. Для большинства телефонов нужен файл `arm64-v8a`.

## Лицензия

GPL v3, как у Chrono. Автор исходного приложения — [Vicolo](https://github.com/vicolo-dev), изменения форка описаны выше.
