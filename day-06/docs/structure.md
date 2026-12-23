# Структура RobloxQuest.rbxl

Выгрузка из бинарного файла. Для декораций Garden приведено только общее число деталей. Обновить список можно командой `lune run tools/hierarchy`.

| Путь | Класс | Свойства |
|---|---|---|
| `Workspace` | Workspace |  |
| `Workspace.Camera` | Camera |  |
| `Workspace.ColorBlock` | Part | (0, 7, -30) · Anchored true · CanCollide true |
| `Workspace.ColorBlock.Glow` | PointLight |  |
| `Workspace.ColorBlock2` | Part | (14, 10, -30) · Anchored true · CanCollide true |
| `Workspace.ColorBlock2.Glow` | PointLight |  |
| `Workspace.Floor` | Part | (0, -0.5, -18) · Anchored true · CanCollide true |
| `Workspace.Garden` | Folder | 291 деталей |
| `Workspace.Level` | Model | PrimaryPart = Platform1 |
| `Workspace.Level.Platform1` | Part | (0, 1, -12) · Anchored true · CanCollide true |
| `Workspace.Level.Platform2` | Part | (0, 4, -30) · Anchored true · CanCollide true |
| `Workspace.Level.Platform3` | Part | (14, 7, -30) · Anchored true · CanCollide true |
| `Workspace.Level.Step1` | Part | (5.66667, 4.75, -30) · Anchored true · CanCollide true |
| `Workspace.Level.Step2` | Part | (7, 5.5, -30) · Anchored true · CanCollide true |
| `Workspace.Level.Step3` | Part | (8.33333, 6.25, -30) · Anchored true · CanCollide true |
| `Workspace.SpawnLocation` | SpawnLocation | (0, 0.5, 5) · Anchored true · CanCollide true |
| `ReplicatedStorage` | ReplicatedStorage |  |
| `ReplicatedStorage.ChangeColor` | RemoteEvent |  |
| `ReplicatedStorage.ChangeColor2` | RemoteEvent |  |
| `ReplicatedStorage.GameConfig` | ModuleScript |  |
| `ServerScriptService` | ServerScriptService |  |
| `ServerScriptService.ColorController` | ModuleScript |  |
| `ServerScriptService.ColorServer` | Script |  |
| `StarterPlayer` | StarterPlayer |  |
| `StarterPlayer.StarterPlayerScripts` | StarterPlayerScripts |  |
| `StarterPlayer.StarterPlayerScripts.ColorClient` | LocalScript |  |
| `Lighting` | Lighting |  |
| `Lighting.LanternBloom` | BloomEffect |  |
