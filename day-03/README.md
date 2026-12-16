# PaperPractice · День 3

[Мой отчёт](report.md) · [Задание](https://yaroslavrychikin-crypto.github.io/Practika-3k/day-03.html)

Я подготовил C++-проект бокового платформера для **Unreal Engine 5.4** с Paper2D и Enhanced Input. В качестве целевой среды Windows я выбрал **Visual Studio 2022 (17.8)**. На Mac я использовал Apple Clang 21.0.0 для автономных тестов. Сборку модулей в Unreal Editor я пока не проверил.

## Управление

| Действие | Привязка | Как я обрабатываю ввод |
|---|---|---|
| IA_Move, Axis2D | A / D | Для A я инвертирую X через Negate. D даёт положительный X. |
| IA_Move, Axis2D | W / S | Я переношу значение на Y через Swizzle YXZ. Для S дополнительно применяю Negate. Эту ось я оставил для расширения управления. |
| IA_Move, Axis2D | Левый стик | Я задал нижний порог Dead Zone 0,2. Герой движется только по X. |
| IA_Jump, Digital | Пробел / A геймпада | Я вызываю прыжок один раз по событию Started. |

Я установил OrthoWidth = 1920, PPU = 1 и соотношение сторон 16:9. При разрешении 1920 × 1080 одному пикселю исходной текстуры соответствует одна единица мира. Для чётких краёв я выбрал Nearest и отключил сглаживание.

## Как я подготовил запуск

1. Я разделил проект на игровой модуль PaperPractice и модуль редактора PaperTools. Для первого запуска нужна сборка цели PaperPracticeEditor в конфигурации Development Editor.
2. Для создания ресурсов я написал командлет PreparePaper. В примере ниже я использую путь стандартной установки UE 5.4 на macOS. Запускать команду нужно из папки day-03 после сборки редакторской цели.

```sh
"/Users/Shared/Epic Games/UE_5.4/Engine/Binaries/Mac/UnrealEditor.app/Contents/MacOS/UnrealEditor" "$PWD/PaperPractice.uproject" -run=PreparePaper -unattended -nop4 -NullRHI
```

В Windows я предусмотрел такой же вызов через PowerShell.

```powershell
& "C:\Program Files\Epic Games\UE_5.4\Engine\Binaries\Win64\UnrealEditor-Cmd.exe" "$PWD\PaperPractice.uproject" -run=PreparePaper -unattended -nop4 -NullRHI
```

3. В [Art](Art/) я сохранил кадры в виде сеток 16 × 16. Командлет преобразует их в текстуры, спрайты и флипбуки, создаёт действия, контекст ввода и BP_Hero. Я добавил защиту от перезаписи существующих ресурсов в Content/Orbit. После успешной генерации повторный запуск не нужен.
4. Для проверки я открываю [PaperPractice.uproject](PaperPractice.uproject) и выбираю Play с запуском от PlayerStart. На базовой карте Entry я создаю уровень программно в InitGame. До запуска игровая геометрия в редакторе отсутствует.

## Автономная проверка

Я вынес расчёты в общий заголовок [OrbitRules.h](Source/PaperPractice/OrbitRules.h). Из папки day-03 я запускаю проверку так:

```sh
clang++ -std=c++17 -Wall -Wextra -Werror Tests/rules.cpp -o /tmp/orbit3test
/tmp/orbit3test
```
