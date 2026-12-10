# Super Grow

Мобильное приложение для владельцев теплиц, которые подолгу бывают вдали от дома: показатели теплицы, управление, журнал каждого растения и ИИ-агроном.
Пользователь: Адилет, вахтовик (две недели на работе, две дома). Стек: **Flutter + Firebase (Cloud Firestore)**.

## Команда и роли

| Роль | Участник |
| --- | --- |
| Design/UI | Gabit Atazhan |
| Mobile/Frontend | Kuanyshkali Nurmuhammed |
| Backend/Data | Bagytzhan Adilzhan |
| QA/PM | Amanzhan Elnazar |

Макеты Figma: https://www.figma.com/design/R6czHy3bIxlWwQI2bjvFMv/SuperGrow

## Что есть на неделе 3

- Приложение запускается, открываются все 20 экранов (19 из Figma и «Энергия»), навигация как в Figma.
- База данных Cloud Firestore с тестовыми данными: показания (температура, влажность воздуха, влажность почвы, освещённость) за 7+ дней, 4 устройства с состоянием «вкл/выкл», настройки, уведомления, растения, журнал, задачи.
- В тестовых данных есть значения вне нормы (45,2 °C, влажность почвы 14 %, влажность воздуха 97 %, 6,5 °C, температура грунта 36,4 °C), они понадобятся для проверки уведомлений на неделе 5.
- Главная, Управление, История, Уведомления, Настройки, участок, огород, журнал и задачи читают данные из базы.
- Устройства: капельный полив, **приточная** и **вытяжная** вентиляция, освещение (питается от ветрогенератора), термобокс (электрообогрев от солнечной батареи).
- Показатель **температуры грунта**: выше 35 °C капельный полив работает 2–3 минуты (само правило включается на неделе 5, на неделе 3 данные и порог лежат в базе).
- Экран «Энергия»: мощность ветрогенератора и солнечной батареи, заряд аккумулятора.
- Весь код базы данных лежит отдельно от экранов (`lib/data/`).
- Ключей и паролей в репозитории нет.

## Структура проекта

```
lib/
  main.dart                  запуск, подключение Firebase
  firebase_options.dart      ключи Firebase (НЕ в git, создаётся локально)
  firebase_options.example.dart  шаблон без ключей
  app/                       тема (цвета Figma), маршруты, форматирование
  data/
    models/                  Reading, Device, AppSettings, AlertItem, Plant, JournalEntry, TaskItem
    repositories/            слой данных: ReadingsRepository, DevicesRepository, SettingsRepository,
                             AlertsRepository, PlantsRepository, JournalRepository, TasksRepository,
                             SeedService (тестовые данные)
  screens/                   21 файл: по одному на экран Figma + home_shell (нижнее меню)
  widgets/                   общие виджеты (карточка, плитка датчика и т. д.)
firestore.rules              правила базы (на неделе 3 открытые, на неделе 4 закроем)
```

Экраны не обращаются к Firebase напрямую: они вызывают классы из `lib/data/repositories/`.

## Как база данных соответствует плану недели 2

| Коллекция | Поля |
| --- | --- |
| greenhouses | id, ownerId, name |
| readings | greenhouseId, timestamp, tempAir, humidityAir, soilMoisture, soilTemp (температура грунта), light |
| energy | greenhouseId, timestamp, windPowerW (ветрогенератор), solarPowerW (солнечная батарея), batteryPercent |
| devices | greenhouseId, type (drip_irrigation, supply_vent, exhaust_vent, lighting, thermobox), state (true = включено), lastChanged |
| settings (документ gh1) | thresholds {tempMax, tempMin, soilMin, humidityMax, soilTempMax, thermoTarget}, schedule {irrigationTime, irrigationMinutes, dripMinMinutes, dripMaxMinutes}, units, language, helper |
| alerts | type, message, timestamp, read |
| plants | greenhouseId, crop, variety, count, place, status, row, plantedAt |
| journal | plantId, plantTitle, type, note, photoUrl, timestamp |
| tasks | title, dueAt, plantId, done |

## Как запустить

1. Установите Flutter SDK (версия 3.22 или новее) и Android Studio (эмулятор) или Xcode.
2. Создайте проект и перенесите код:
   ```
   flutter create super_grow_app --org kz.supergrow --platforms=android,ios
   ```
   Замените в созданной папке `lib/` и `pubspec.yaml` файлами из этого репозитория, удалите `test/widget_test.dart`.
3. Создайте проект в [Firebase Console](https://console.firebase.google.com): включите **Firestore Database** (режим тестирования).
4. Подключите Firebase к приложению (создаёт `lib/firebase_options.dart`, который в git не попадает):
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Если команда недоступна, скопируйте `lib/firebase_options.example.dart` в `lib/firebase_options.dart` и впишите значения из Firebase Console (Project settings → Your apps).
5. Для Android в `android/app/build.gradle` поставьте `minSdkVersion 23` (если сборка просит).
6. Запуск:
   ```
   flutter pub get
   flutter run
   ```
7. В приложении: вход → вкладка **Настройки** → кнопка **«Загрузить тестовые данные»**. После этого все экраны покажут данные.

## Как проверить (сценарий защиты недели 3)

1. Запустить приложение и открыть каждый экран.
2. Открыть Firebase Console → Firestore и показать коллекции.
3. Изменить значение в консоли (например, `tempAir` в последнем документе `readings` на 45) и показать новое значение на Главной.
4. Показать в коде слой данных (`lib/data/repositories/`) и где хранятся ключи (`lib/firebase_options.dart` в `.gitignore`).

## Безопасность

- Файлы с ключами (`lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`, `*.jks`, `.env`) перечислены в `.gitignore` и не попадают на GitHub.
- В репозитории лежит только шаблон `firebase_options.example.dart` без настоящих значений.
- Правила `firestore.rules` на неделе 3 открытые (только для разработки). На неделе 4 вместе с входом они ограничат доступ: пользователь видит только свою теплицу.

## План по неделям

1. Идея и команда, 2. Дизайн, **3. Скелет и данные (сейчас)**, 4. Вход, панель, управление (M1–M3), 5. Автоматика, уведомления, история (M4–M8), 6. Фирменная функция (ИИ-агроном и журнал) и финальная защита.


## Design (Figma, Week 3)

The screens follow the Figma frames: sky background with grass, brown "soil" bottom bar
(Main, Control, History, Alerts, Settings), white rounded cards, gradient sensor tiles.
The UI language is English, like the Figma frames. Illustrations (greenhouse, fence, daisy,
tomato, sun) are drawn in code (`lib/widgets/painters.dart`); bees and butterflies are emoji.
Charts are drawn by `lib/widgets/charts.dart` (no extra packages).

Extra features added to the same style (not yet in Figma): second ventilation, soil
temperature tile and chart, drip watering (soil above 35 °C, 2-3 min), Energy screen
(wind generator -> lighting, solar battery -> thermobox heater).


## Week 4: Login, Dashboard, Control

- **M1 Login:** Firebase Authentication (e-mail + password). Wrong password shows an error text.
  Logout is in Settings. The session is saved: a logged-in user opens Main directly.
- **Each user sees only their own greenhouse:** all data lives under `users/{uid}/...`
  (readings, energy, devices, settings, alerts, plants, journal, tasks). `firestore.rules`
  allow a user to read and write only their own branch.
- **M2 Dashboard:** 6 live values (air temperature, air humidity, soil moisture, light, soil
  temperature, battery) and the time of the last update. Values come from a Firestore
  `snapshots()` stream, so they change by themselves when the database changes.
- **M3 Control:** 5 devices. A switch writes the state to the database, then reads it back from
  the server to confirm (limit 5 s). The app shows "Saved in the database in X s".
- Registration creates the account, the user document, 5 devices (off) and default settings.
  Test data: Settings > "Load test data" (loads data for the logged-in account only).

### Run
```
flutter pub get
flutter run
```
Release APK: `flutter build apk --release`
(file: `build/app/outputs/flutter-apk/app-release.apk`).
