# Didi Celis · ресурсы

Панорамы горизонта, спрайты врагов, плитки и реквизит созданы для этой версии с помощью генерации изображений и подготовлены для игры в assets/horizons.jpg, assets/foes.png и assets/tiles.png. Кадры героя и оружие рисует генератор tools/forge.py. Скрипт tools/bake.py упаковывает используемые кадры в атлас движка. Звуки и музыка синтезированы в tools/sound.py. Игровые ассеты Dead Cells в сборке отсутствуют.

Для HUD я использовал [Arimo](https://github.com/google/fonts/tree/main/ofl/arimo) с насыщенностью 700. Copyright 2026 The Arimo Project Authors. [SIL Open Font License 1.1](assets/Arimo-OFL.txt). Для повторной генерации запустите `python3 tools/hud.py 'Arimo[wght].ttf'` с Pillow и файлом шрифта из Google Fonts.

Библиотеки проекта — [LibGDX](https://github.com/libgdx/libgdx) и [Kotlin](https://github.com/JetBrains/kotlin) под Apache 2.0, [LWJGL](https://github.com/LWJGL/lwjgl3) под BSD-3-Clause. Сведения о Java входят в runtime/legal. Полная проверка лицензий для публикации не завершена.
