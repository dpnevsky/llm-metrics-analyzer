# **Q08. Итоговая верификация**

**Версия промпта:** 1.0\
**Шаг:** STEP-05\
**Контрольная точка:** CP-05\
**Дата:** 07.12.2026.

Фиксирую действие **H-018**: возврат к неизменённой основной версии подтверждён, первичные функциональные и технические проверки пройдены, материалы сохранены, результат Q07 принят.

| Контрольная точка             | Статус  |
| ----------------------------- | ------- |
| CP-01 — сценарии              | PASS    |
| CP-02 — реализация            | PASS    |
| CP-03 — первичная верификация | PASS    |
| CP-04 — исправление DEF-01    | PASS    |
| CP-05 — итоговая верификация  | PENDING |
| CP-06 — итоговая приёмка      | PENDING |

Используем существующий скрипт `scenario-tools-v1.0.ps1` в режиме `final`. Исходный код, сценарии, эталоны и конфигурацию сборки не изменяем.

## **1. Подготовка итогового прогона**

Выполни в PowerShell:

```
Set-Location "C:\Users\danil\IdeaProjects\llm-metrics-analyzer"

$version = (git rev-parse HEAD).Trim()
$runId = "final-01"
$run = ".work/verification/final/$runId"
$technical = "$run/technical"
$jar = "target/llm-metrics-analyzer-1.0-SNAPSHOT.jar"

if ($version -ne "f2efb8f415d89df3024c13043e2674db9e9d2b38") {
    throw "Unexpected Git version"
}

if (git status --porcelain) {
    throw "Working directory is not clean"
}

if (Test-Path $run) {
    throw "Run already exists"
}

1..8 | ForEach-Object {
    New-Item -ItemType Directory -Force `
        -Path ("$technical/T{0:D2}" -f $_)
}

$version | Out-File "$run/git-hash.txt"
git status | Out-File "$run/git-status-before.txt"
Get-Date -Format o | Out-File "$run/date.txt"
```

Все результаты итоговой верификации будут храниться отдельно от первичных и экспериментальных проверок.

## **2. Технические проверки и чистая сборка**

Повтори команды T01–T06 из раздела 2 ответа Q04, используя установленные выше переменные `$run` и `$technical`.

| ID  | Проверка                                  | Условие PASS                          |
| --- | ----------------------------------------- | ------------------------------------- |
| T01 | Версии Java, Javac, Maven, Git            | JDK 17, compiler release 17           |
| T02 | `mvn clean verify`, JAR, манифест, S01    | Успешная сборка и запуск              |
| T03 | `mvn dependency:tree`, POM, JAR           | Нет сторонних зависимостей приложения |
| T04 | Анализ всего производственного кода       | Только стандартная библиотека Java    |
| T05 | Подсчёт строк                             | 98 учитываемых строк                  |
| T06 | Содержимое `src` и JAR                    | Проверочный код и данные отделены     |
| T07 | Анализ исходника и автономный запуск      | Нет внешнего взаимодействия           |
| T08 | Анализ интерфейса и сценарии S01, S12–S14 | Соответствие требованиям CLI          |

После сборки T02 сохрани исходную контрольную сумму JAR в `$run/jar-hash.txt`, как в Q04. Для T05 укажи также количество строк только с комментариями (ожидается 0).

T07 и T08 завершаются после функционального прогона. При неуспешной сборке или иной блокирующей проблеме остановись и сохрани фактические результаты.

## **3. Полный функциональный прогон**

Запусти существующий скрипт без изменений:

```
powershell.exe -NoProfile `
    -File .work/process/scenario-tools-v1.0.ps1 `
    -Mode Run `
    -Phase final `
    -RunId $runId `
    -VersionId $version

$LASTEXITCODE | Out-File "$run/runner-exit.txt"

Get-Content "$run/functional/summary.json"
```

Ожидаемый результат:

PASS

# **64**

FAIL

# **0**

BLOCKED

# **0**

Дополнительно в сводке должны быть:

```
"jarUnchanged": true,
"finalVersionCheck": true
```

### **Проверка отсутствия DEF-01**

```
Get-Content "$run/functional/S01/stdout.txt"
```

Ожидаемая первая строка:

```
total_requests=5
```

Сценарий S01 и все связанные сценарии должны иметь статус PASS.

## **4. Завершение T07 — автономная работа**

Временно отключи сетевой доступ, если это безопасно.

```
Get-NetAdapter |
    Select-Object Name, Status |
    Out-File "$technical/T07/network-off.txt"

cmd.exe /d /c "java -jar $jar src/test/resources/data/sample.csv > $technical/T07/stdout.txt 2> $technical/T07/stderr.txt"

$LASTEXITCODE | Out-File "$technical/T07/exit.txt"
```

Сравни результаты с эталонами:

```
fc.exe /b "$technical/T07/stdout.txt" `
    ".work/process/expected-v1.0/S01/stdout.txt"

fc.exe /b "$technical/T07/stderr.txt" `
    ".work/process/expected-v1.0/S01/stderr.txt"

Get-Content "$technical/T07/exit.txt"
```

Оба потока должны совпадать с эталонами, код завершения — `0`.

Восстанови сетевое подключение и сохрани его состояние:

```
Get-NetAdapter |
    Select-Object Name, Status |
    Out-File "$technical/T07/network-restored.txt"
```

Если автономную проверку невозможно выполнить, зафиксируй BLOCKED, а не PASS.

## **5. Завершение итогового прогона**

Заполни `technical/results.md` по шаблону Q04, указав фактические результаты T01–T08 для нового прогона `final-01`.

Проверь неизменность версии:

```
git rev-parse HEAD |
    Tee-Object "$run/git-hash-after.txt"

git status |
    Tee-Object "$run/git-status-after.txt"

Get-FileHash $jar -Algorithm SHA256 |
    Format-List |
    Tee-Object "$run/jar-hash-after.txt"
```

Git-коммит и контрольная сумма JAR должны совпадать с зафиксированными перед проверками. Рабочая директория должна оставаться чистой.

Новый Git-коммит не требуется.

## **6. Полный актуальный журнал**

**Скачать journal.md⁠**

37 уникальных записей · Полная актуальная редакция

Сохранить с заменой `.work/journal/journal.md`.

| Категория | Количество |
| --------- | ---------- |
| PRE       | 11         |
| Q         | 8          |
| H         | 18         |
| **Всего** | **37**     |

Добавлены H-018 и Q08. Зафиксированы прохождение CP-03, завершение STEP-03 и начало STEP-05.

Сохрани точный текущий запрос и полный ответ:

```
.work/prompts/Q08-prompt-v1.0.md
.work/prompts/Q08-response-v1.0.md
```

## **7. Что предоставить в Q09**

- `functional/summary.json`.
- `technical/results.md` с фактическими результатами всех восьми проверок.
- Результат автономного запуска S01.
- Stdout S01 и подтверждение неизменности версии.
- Расхождения и непроверенные условия, если имеются.

На основании этих результатов сформируем итоговую матрицу `traceability-v1.0.md`.

## **8. Текущее состояние**

## **Выполнение процесса**

## **4 из 6**

STEP-01

**Подготовка сценариев**

COMPLETED

STEP-02

**Реализация приложения**

COMPLETED

STEP-03

**Первичная верификация**

COMPLETED

STEP-04

**Исправление дефекта**

COMPLETED

STEP-05

**Итоговая верификация**

IN_PROGRESS

STEP-06

**Документирование и приёмка**

NOT_STARTED

**Ограничения:** прохождение первичных проверок принято на основании твоего подтверждения. Итоговый прогон моделью не выполнялся. Структура обновлённого журнала проверена программно. Новые скрипты, требования и функциональность не добавлялись.

**CP-05 — PENDING. К STEP-06 пока не переходим.**