# RobloxQuest · Сад фонарей
Небольшая 3D-сцена с тремя платформами, лестницей и двумя светящимися блоками. [Отчёт и скриншоты](report.md)\
Скачайте [RobloxQuest.rbxl](https://github.com/TimUlz/college-practice-2026/raw/main/day-06/RobloxQuest.rbxl), откройте его в Roblox Studio и запустите Test (F5). На Mac при ошибке `Malformed number` используйте [Start.command](Start.command) из папки проекта.\
Щёлкните по игровому окну. WASD — движение, пробел — прыжок, E — первый блок, Q — второй. Повторный запрос для одного блока доступен через 0,5 с.\
В [src](src/) лежат ColorClient для StarterPlayerScripts, ColorServer и ColorController для ServerScriptService, GameConfig для ReplicatedStorage. События ChangeColor и ChangeColor2 находятся в ReplicatedStorage.\
Для проверки выберите Server and Clients (F7) и два клиента. При нажатии E или Q оба игрока должны увидеть одинаковые цвета.\
Первое упражнение с TestBlock и WelcomeScript сохранено отдельно в [FirstPlay.rbxl](exercises/FirstPlay.rbxl).
