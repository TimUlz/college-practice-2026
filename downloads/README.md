# Скачать игры для демонстрации

Выберите сборку для своей системы и распакуйте ZIP целиком. В Windows откройте файл `.exe`, в macOS — приложение `.app`, в Linux — исполняемый файл из архива. Для готовых сборок Godot и Unreal Engine редактор не нужен.

| День | Игра и версия | Скачать |
|---|---|---|
| 01 | Orbit · Godot · движение и анимация | [Windows x64](https://media.githubusercontent.com/media/TimUlz/college-practice-2026/main/Builds/Day01-Orbit-Windows-x64.zip) · [macOS](https://media.githubusercontent.com/media/TimUlz/college-practice-2026/main/Builds/Day01-Orbit-macOS.zip) |
| 02 | Orbit · Godot · арена, противники и ловушки | [Windows x64](https://media.githubusercontent.com/media/TimUlz/college-practice-2026/main/Builds/Day02-Orbit-Windows-x64.zip) · [macOS](https://media.githubusercontent.com/media/TimUlz/college-practice-2026/main/Builds/Day02-Orbit-macOS.zip) |
| 03 | PaperPractice · Unreal Engine · платформер | [macOS Apple Silicon](https://media.githubusercontent.com/media/TimUlz/college-practice-2026/main/Builds/Day03-Orbit-macOS-arm64.zip) |
| 04 | PaperPractice · Unreal Engine · бой и интерфейс | [macOS Apple Silicon](https://media.githubusercontent.com/media/TimUlz/college-practice-2026/main/Builds/Day04-Orbit-macOS-arm64.zip) |
| 05 | Didi Celis · Tides · LibGDX | [macOS Apple Silicon](https://github.com/TimUlz/college-practice-2026/raw/main/day-05/dist/DidiCelis-macOS-arm64.zip) · [JAR для Java 17+](https://github.com/TimUlz/college-practice-2026/raw/main/day-05/dist/DidiCelis.jar) |
| 06 | RobloxQuest · Сад фонарей | [Карта RBXL](https://github.com/TimUlz/college-practice-2026/raw/main/day-06/RobloxQuest.rbxl) · [Упражнение FirstPlay](https://github.com/TimUlz/college-practice-2026/raw/main/day-06/exercises/FirstPlay.rbxl) |
| 07 | RobloxQuest · магазин и раунды | [Карта RBXL](https://github.com/TimUlz/college-practice-2026/raw/main/day-07/RobloxQuest.rbxl) |
| 08 | Orbit Night Shift · одиночная аркада | [Windows x64](https://github.com/TimUlz/college-practice-2026/raw/main/day-08/dist/OrbitNightShift-Windows.zip) · [macOS](https://github.com/TimUlz/college-practice-2026/raw/main/day-08/dist/OrbitNightShift-macOS.zip) · [Linux x64](https://github.com/TimUlz/college-practice-2026/raw/main/day-08/dist/OrbitNightShift-Linux.zip) |
| 09 | Orbit Relay · сетевая игра на Godot | [Windows](https://github.com/TimUlz/college-practice-2026/releases/download/v0.9.0/OrbitRelay-Windows.zip) · [macOS](https://github.com/TimUlz/college-practice-2026/releases/download/v0.9.0/OrbitRelay-macOS.zip) · [Linux](https://github.com/TimUlz/college-practice-2026/releases/download/v0.9.0/OrbitRelay-Linux.zip) |
| 09 | Relay · сетевая демонстрация Unreal Engine | [macOS](https://github.com/TimUlz/college-practice-2026/releases/download/v0.9.0/Relay-UE-Mac.zip) |
| 09 | RelayDash · сетевой рывок в Roblox | [Карта RBXL](https://github.com/TimUlz/college-practice-2026/releases/download/v0.9.0/RelayDash.rbxl) |

## Как запустить демонстрацию

- **Didi Celis.** В приложение для Mac уже входит Java. Для отдельного JAR откройте терминал в папке загрузки и выполните `java -jar DidiCelis.jar`. На macOS используйте `java -XstartOnFirstThread -jar DidiCelis.jar`.
- **RobloxQuest и RelayDash.** Откройте скачанный файл `.rbxl` в Roblox Studio и нажмите **Play**. Для сетевой проверки RelayDash выберите **Server & Clients**, укажите двух клиентов и нажмите **F7**.
- **Orbit Relay.** Запустите две копии игры. В первой нажмите **Host Game**, во второй введите `127.0.0.1` и нажмите **Join Game**. На разных компьютерах в одной сети укажите локальный IP ведущего.
- **Relay на Unreal Engine.** Для первого экземпляра передайте аргумент `/Engine/Maps/Entry?listen`, для второго — `127.0.0.1`. [Инструкция и управление](../day-09/#остальные-лабораторные).

[Релиз дня 9](https://github.com/TimUlz/college-practice-2026/releases/tag/v0.9.0) · [Контрольные суммы](https://github.com/TimUlz/college-practice-2026/releases/download/v0.9.0/SHA256SUMS.txt) · [Все релизы GitHub](https://github.com/TimUlz/college-practice-2026/releases) · [Вернуться к отчётам](../)
