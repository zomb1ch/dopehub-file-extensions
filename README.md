# Расширения файлов — демо-твик DopeHub

Пример модуля вида `tweak` («кастомизация Windows»): отдельные скрипты, которые применяют
изменение и умеют его отменить.

- `scripts/apply.ps1` — включает показ расширений файлов в Проводнике
  (`HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\HideFileExt = 0`),
  предварительно сохранив прежнее значение в `%DOPE_HUB_DATA_DIR%\state.json`.
- `scripts/revert.ps1` — возвращает сохранённое значение (по умолчанию 1) и удаляет state-файл.

Твик не требует прав администратора и затрагивает только текущего пользователя. DopeHub
показывает кнопки «Применить» и «Отменить изменения», передаёт скриптам переменные
`DOPE_HUB_DATA_DIR`, `DOPE_HUB_MODULE_DIR`, `DOPE_HUB_MODULE_ID`, `DOPE_HUB_VERSION` и пишет
вывод скриптов в журнал модуля.

## Манифест

```json
{
  "schemaVersion": 2,
  "kind": "tweak",
  "apply": { "command": "powershell.exe", "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "scripts/apply.ps1"] },
  "revert": { "command": "powershell.exe", "args": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "scripts/revert.ps1"] }
}
```

## Сборка и релиз

```powershell
npm install
npm run pack
```

Релиз `v1.0.0` содержит `com.dopehub.file-extensions-1.0.0.dhmod` и `SHA256SUMS.txt`.
Новая версия: поднимите `version` в `module.json`, закоммитьте и отправьте тег `v<версия>`.

Подробная спецификация формата:
[руководство разработчика DopeHub](https://github.com/zomb1ch/dopehub/blob/main/docs/MODULE_GUIDE.md).
