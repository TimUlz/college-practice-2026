# Didi Celis · ресурсы

Авторская графика учебного проекта создана локальными скриптами. tools/forge.py рисует кадры, предметы и фоны с помощью Pillow. tools/pack.sh использует LibGDX TexturePacker 1.14.0 для сборки assets/salt.atlas и salt.png. Звуки и музыка в assets/*.wav синтезированы в tools/sound.py. Чужие игровые материалы не использованы.

Для HUD я использовал [Arimo](https://github.com/google/fonts/tree/main/ofl/arimo) с насыщенностью 700. Copyright 2026 The Arimo Project Authors. [SIL Open Font License 1.1](assets/Arimo-OFL.txt). Для повторной генерации запустите `python3 tools/hud.py 'Arimo[wght].ttf'` с Pillow и файлом шрифта из Google Fonts.

Библиотеки проекта — [LibGDX](https://github.com/libgdx/libgdx) и [Kotlin](https://github.com/JetBrains/kotlin) под Apache 2.0, [LWJGL](https://github.com/LWJGL/lwjgl3) под BSD-3-Clause. Сведения о Java входят в runtime/legal. Полная проверка лицензий для публикации не завершена.
