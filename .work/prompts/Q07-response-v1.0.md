# **Q07. Завершение исправления и итоговая верификация**

**Версия промпта:** 1.0\
**Дата:** 07.12.2026.

Фиксирую действие **H-017**: DEF-01 исправлен в экспериментальной копии, повторные проверки успешны, материалы сохранены, результат Q06 принят.

PASS

# **64**

FAIL

# **0**

BLOCKED

# **0**

| Объект                 | Статус                                |
| ---------------------- | ------------------------------------- |
| DEF-01                 | FIXED — по подтверждению пользователя |
| Запросы на исправление | 1 из 2                                |
| STEP-04                | COMPLETED                             |
| CP-04                  | PASS                                  |
| STEP-03                | IN_PROGRESS                           |
| CP-03                  | PENDING                               |
| STEP-05                | NOT_STARTED                           |

Для завершения STEP-03 осталось подтвердить неизменность основной версии, выполнить повторную сборку и проверки, зафиксировать результаты обязательных технических проверок T01–T08.

## **2. Завершение STEP-03**

### **2.1. Возврат к основной версии**

```
Set-Location "C:\Users\danil\IdeaProjects\llm-metrics-analyzer"

git rev-parse HEAD
git status --short
```

Ожидаемый хеш:

```
f2efb8f415d89df3024c13043e2674db9e9d2b38
```

Рабочая директория должна быть чистой.

Сверь основную версию с сохранённым состоянием до эксперимента:

```
$baseline = ".work/verification/failures/DEF-01/baseline"

Get-FileHash @(
    "src/main/java/com/dpnevsky/LlmMetricsAnalyzer.java",
    "$baseline/LlmMetricsAnalyzer.java",
    "pom.xml",
    "$baseline/pom.xml"
)
```

Контрольные суммы соответствующих файлов должны совпадать попарно. При несовпадении остановись.

### **2.2. Повторная сборка и проверки**

Чтобы не дублировать инструкции Q04, используем те же команды с новым идентификатором прогона:

```
$version = (git rev-parse HEAD).Trim()
$runId = "primary-Q07-01"
$run = ".work/verification/primary/$runId"
$technical = "$run/technical"
$jar = "target/llm-metrics-analyzer-1.0-SNAPSHOT.jar"

if (Test-Path $run) {
    throw "Run already exists"
}

1..8 | ForEach-Object {
    New-Item -ItemType Directory -Force `
        -Path ("$technical/T{0:D2}" -f $_)
}

$version | Out-File "$run/git-hash.txt"
git status | Out-File "$run/git-status-before.txt"

Get-FileHash @(
    "src/main/java/com/dpnevsky/LlmMetricsAnalyzer.java",
    "$baseline/LlmMetricsAnalyzer.java",
    "pom.xml",
    "$baseline/pom.xml"
) | Format-List | Out-File "$run/return-verification.txt"
```

Выполни технические проверки T01–T06 по инструкциям Q04, включая `mvn clean verify`.

Затем запусти полный функциональный прогон:

```
powershell.exe -NoProfile `
    -File .work/process/scenario-tools-v1.0.ps1 `
    -Mode Run `
    -Phase primary `
    -RunId $runId `
    -VersionId $version

$LASTEXITCODE | Out-File "$run/runner-exit.txt"

Get-Content "$run/functional/summary.json"
```

Ожидается 64 PASS, 0 FAIL, 0 BLOCKED.

## **3. Обязательные технические проверки**

Все восемь проверок необходимо подтвердить фактическими результатами.

| ID  | Проверка              | Ожидаемый результат                  |
| --- | --------------------- | ------------------------------------ |
| T01 | Версии инструментов   | Java 17                              |
| T02 | Сборка и запуск JAR   | Успешно                              |
| T03 | Зависимости           | Нет сторонних зависимостей           |
| T04 | Анализ исходного кода | Стандартная библиотека Java          |
| T05 | Объём кода            | 98 учитываемых строк                 |
| T06 | Разделение кода       | Тестовые материалы отсутствуют в JAR |
| T07 | Автономная работа     | Успешный S01 при отключённой сети    |
| T08 | Консольный интерфейс  | Соответствует требованиям            |

Для T07 после сборки временно отключи сеть, если это безопасно, сохрани состояние сетевых адаптеров и выполни S01:

```
Get-NetAdapter |
    Select-Object Name, Status |
    Out-File "$technical/T07/network-off.txt"

powershell.exe -NoProfile `
    -File .work/process/scenario-tools-v1.0.ps1 `
    -Mode Run `
    -Phase primary `
    -RunId "offline-Q07-01" `
    -VersionId $version `
    -CaseIds S01
```

После проверки восстанови сеть. Результаты T01–T08 сохрани в `technical/results.md` по ранее предоставленному шаблону Q04. Автономный прогон и анализ исходника вместе подтверждают T07.

В конце сохрани состояние версии:

```
git rev-parse HEAD |
    Out-File "$run/git-hash-after.txt"

git status |
    Out-File "$run/git-status-after.txt"

Get-FileHash $jar -Algorithm SHA256 |
    Format-List |
    Out-File "$run/jar-hash-after.txt"
```

Хеш JAR должен совпадать с хешем, сохранённым после новой сборки T02.

## **4. Переход к STEP-05**

Только после успешного завершения перечисленных проверок и твоего решения о прохождении CP-03 начинается итоговая верификация.

Для неё используем тот же скрипт, но с параметром `-Phase final`:

```
$version = (git rev-parse HEAD).Trim()
$runId = "final-01"
$run = ".work/verification/final/$runId"
$technical = "$run/technical"
```

В новой директории прогона необходимо повторить чистую сборку, технические проверки T01–T08 и все функциональные сценарии:

```
powershell.exe -NoProfile `
    -File .work/process/scenario-tools-v1.0.ps1 `
    -Mode Run `
    -Phase final `
    -RunId $runId `
    -VersionId $version
```

Для автономного S01 в итоговом прогоне используй прямой запуск того же JAR при отключённой сети и сравнение stdout, stderr и кода завершения с эталоном S01 по разделу 5 сценариев v1.0. Режим `final` проверочного скрипта не допускает выборочного запуска через `CaseIds`.

По фактическим результатам STEP-05 сформируем итоговую матрицу `traceability-v1.0.md`.

**Пока команды итогового прогона не выполняй: сначала необходимо принять CP-03.**

## **5. Полный актуальный журнал**

Скачать journal.md⁠

Сохрани с заменой `.work/journal/journal.md`.

Журнал содержит **35 уникальных записей**:

| Категория | Количество |
| --------- | ---------- |
| PRE       | 11         |
| Q         | 7          |
| H         | 17         |
| Всего     | 35         |

Добавлены H-017 и Q07. Все исторические записи сохранены.

Сохрани также:

```
.work/prompts/Q07-prompt-v1.0.md
.work/prompts/Q07-response-v1.0.md
```

## **6. Текущее состояние процесса**

STEP-01

**Подготовка сценариев**

COMPLETED

STEP-02

**Реализация приложения**

COMPLETED

STEP-04

**Исправление DEF-01**

COMPLETED

STEP-03

**Завершение первичной верификации**

IN_PROGRESS

STEP-05

**Итоговая верификация**

NOT_STARTED

STEP-06

**Документирование и приёмка**

NOT_STARTED

**Непроверенные условия:** фактические результаты T01–T08, подтверждение возврата к основной версии и её повторной проверки. Исправление DEF-01 и CP-04 приняты на основании твоего подтверждения.

Исходный код, сценарии и скрипт не изменялись. Для простоты после возврата повторяем все 64 запуска. Новый Git-коммит не требуется.

Следующий запрос — **Q08**, в котором необходимо зафиксировать результаты завершения STEP-03 и решение по CP-03.