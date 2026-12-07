# **Q04. Первичная верификация**

**Версия промпта:** 1.0\
**Дата:** 07.12.2026\
**Шаг:** STEP-03\
**Контрольная точка:** CP-03.

Фиксирую действие **H-014**: результат Q03 принят, сборка успешна, JAR проверен, Git-коммит создан, материалы сохранены. Контрольная точка CP-02 пройдена по твоему решению.

| Объект  | Статус      |
| ------- | ----------- |
| Q03     | ACCEPTED    |
| STEP-02 | COMPLETED   |
| CP-02   | PASS        |
| STEP-03 | IN_PROGRESS |
| CP-03   | PENDING     |

Используем ранее подготовленный `scenario-tools-v1.0.ps1` **без изменений**. Новые проверочные скрипты не создаём.

## **1. Подготовка к проверкам**

Все команды выполняй в PowerShell из корневой директории проекта.

```
$version = (git rev-parse HEAD).Trim()
$runId = "primary-Q04-01"
$run = ".work/verification/primary/$runId"
$technical = "$run/technical"
$jar = "target/llm-metrics-analyzer-1.0-SNAPSHOT.jar"

git log -1 --oneline
git status --short

Write-Host "Version: $version"
```

Рабочая директория Git должна быть чистой. Если обнаружены изменения производственного кода или конфигурации, остановись.

Создай директории для результатов технических проверок:

```
if (Test-Path $run) {
    throw "Run already exists"
}

1..8 | ForEach-Object {
    New-Item -ItemType Directory -Force `
        -Path ("$technical/T{0:D2}" -f $_)
}

$version | Out-File "$run/git-hash.txt" -Encoding utf8

git status | Out-File "$run/git-status-before.txt" -Encoding utf8

Get-Date -Format o | Out-File "$run/date.txt"
```

## **2. Технические проверки T01–T08**

### **T01 — Проверка Java 17**

```
java -version 2>&1 |
    Tee-Object "$technical/T01/java.txt"
$LASTEXITCODE | Out-File "$technical/T01/java-exit.txt"

javac -version 2>&1 |
    Tee-Object "$technical/T01/javac.txt"
$LASTEXITCODE | Out-File "$technical/T01/javac-exit.txt"

mvn -version 2>&1 |
    Tee-Object "$technical/T01/maven.txt"
$LASTEXITCODE | Out-File "$technical/T01/maven-exit.txt"

git --version |
    Tee-Object "$technical/T01/git.txt"
$LASTEXITCODE | Out-File "$technical/T01/git-exit.txt"
```

Ожидается Java 17, Javac 17 и запуск Maven под Java 17.

### **T02 — Сборка и исполняемый JAR**

```
mvn clean verify 2>&1 |
    Tee-Object "$technical/T02/build.txt"

$buildExit = $LASTEXITCODE
$buildExit | Out-File "$technical/T02/build-exit.txt"

if ($buildExit -ne 0) {
    throw "Build failed"
}

jar tf $jar |
    Tee-Object "$technical/T02/jar-content.txt"

$LASTEXITCODE | Out-File "$technical/T02/jar-exit.txt"

Get-FileHash $jar -Algorithm SHA256 |
    Format-List |
    Out-File "$run/jar-hash.txt"
```

Проверка манифеста:

```
$jarPath = (Resolve-Path $jar).Path

Push-Location "$technical/T02"

try {
    jar xf $jarPath META-INF/MANIFEST.MF
    Get-Content META-INF/MANIFEST.MF
}
finally {
    Pop-Location
}
```

Ожидается:

```
Main-Class: com.dpnevsky.LlmMetricsAnalyzer
```

Функциональная часть T02 будет проверена сценарием S01.

### **T03 — Отсутствие сторонних зависимостей**

```
mvn dependency:tree 2>&1 |
    Tee-Object "$technical/T03/dependencies.txt"

$LASTEXITCODE |
    Out-File "$technical/T03/dependencies-exit.txt"

Copy-Item pom.xml "$technical/T03/pom.xml"
```

Проверь отсутствие сторонних зависимостей приложения. Maven-плагины сборки не являются зависимостями приложения.

### **T04 — Использование стандартной библиотеки**

```
Get-Content src/main/java/com/dpnevsky/LlmMetricsAnalyzer.java |
    Tee-Object "$technical/T04/source.txt"
```

В исходнике, предоставленном в Q03, используются только классы стандартной библиотеки Java.

Необходимо подтвердить, что локальная версия соответствует предоставленному исходнику.

### **T05 — Количество строк кода**

```
$files = Get-ChildItem src/main/java -Recurse -Filter *.java

$files | ForEach-Object {
    $lines = @(Get-Content $_.FullName)

    [PSCustomObject]@{
        File = $_.Name
        Total = $lines.Count
        Blank = @($lines | Where-Object {
            $_.Trim() -eq ""
        }).Count
        NonBlank = @($lines | Where-Object {
            $_.Trim() -ne ""
        }).Count
    }
} | Format-Table -AutoSize |
    Tee-Object "$technical/T05/lines.txt"
```

Ожидаемые значения для неизменённого исходника Q03:

Физических строк

# **110**

Пустых строк

# **12**

Строк только с комментариями

# **0**

Учитываемых строк

# **98**

Команда считает непустые строки. Для данной реализации этот способ применим, поскольку исходник Q03 не содержит комментариев. Подтверди это просмотром локального кода.

### **T06 — Разделение производственного и проверочного кода**

```
Get-ChildItem src -Recurse -File |
    Select-Object FullName |
    Out-File "$technical/T06/files.txt"

jar tf $jar |
    Tee-Object "$technical/T06/jar-content.txt"
```

Проверь, что производственный JAR не содержит `ArgumentProbe.class` и тестовых CSV-файлов.

### **T07 — Отсутствие внешнего взаимодействия**

Эту проверку выполним после автоматизированного функционального прогона — раздел 4.

### **T08 — Консольный интерфейс**

Проверяется анализом исходного кода и результатами S01, S12, S13, S14.

Дополнительная программа для проверки не требуется.

## **3. Автоматизированный функциональный прогон**

Запусти ранее подготовленный скрипт:

```
powershell.exe -NoProfile `
    -File .work/process/scenario-tools-v1.0.ps1 `
    -Mode Run `
    -Phase primary `
    -RunId $runId `
    -VersionId $version

$LASTEXITCODE |
    Tee-Object "$run/runner-exit.txt"
```

Скрипт выполнит все 64 согласованных запуска и сравнит фактические stdout, stderr и коды завершения с ожидаемыми.

Групп сценариев

# **15**

Запусков

# **64**

Технических проверок

# **8**

### **Получение сводки**

```
Get-Content "$run/functional/summary.json"
```

Ожидаемые показатели при отсутствии расхождений:

| Поле         | Ожидаемое значение |
| ------------ | ------------------ |
| cases        | 64                 |
| pass         | 64                 |
| fail         | 0                  |
| blocked      | 0                  |
| jarUnchanged | true               |

Это ожидаемые, а не фактические результаты.

### **Вывод неуспешных сценариев**

```
Get-ChildItem "$run/functional" `
    -Recurse -Filter result.json |
    ForEach-Object {
        Get-Content $_.FullName -Raw |
            ConvertFrom-Json
    } |
    Where-Object { $_.status -ne "PASS" } |
    ConvertTo-Json -Depth 6
```

Если все сценарии пройдены, команда не выведет записей о неуспешных проверках.

При обнаружении FAIL ничего самостоятельно не исправляй. Сохрани результаты.

## **4. Завершение T07 — автономная работа**

После сборки и основного прогона временно отключи сетевой доступ, если это безопасно и не нарушает удалённое подключение к компьютеру.

Зафиксируй состояние сетевых адаптеров:

```
Get-NetAdapter |
    Select-Object Name, Status |
    Tee-Object "$technical/T07/network-off.txt"
```

Выполни только S01 ранее подготовленным скриптом:

```
powershell.exe -NoProfile `
    -File .work/process/scenario-tools-v1.0.ps1 `
    -Mode Run `
    -Phase primary `
    -RunId "offline-Q04-01" `
    -VersionId $version `
    -CaseIds S01
```

Проверь результат:

```
Get-Content ".work/verification/primary/offline-Q04-01/functional/summary.json"
```

После этого восстанови сетевое подключение и сохрани его состояние:

```
Get-NetAdapter |
    Select-Object Name, Status |
    Out-File "$technical/T07/network-restored.txt"
```

В результатах T07 укажи, был ли фактически отключён сетевой доступ. Если отключить сеть невозможно, отметь проверку BLOCKED.

Один автономный запуск не заменяет проверку исходного кода на отсутствие сетевого взаимодействия.

## **5. Фиксация результатов технических проверок**

Создай файл:

`.work/verification/primary/primary-Q04-01/technical/results.md`

Заполни следующую таблицу по фактическим результатам.

# Результаты технических проверок

Версия требований: 1.0.\
Версия сценариев: 1.0.\
Прогон: primary-Q04-01.\
Дата:\
Git-коммит:

| ID  | Проверка                                         | Статус  | Фактический результат и замечания |
| --- | ------------------------------------------------ | ------- | --------------------------------- |
| T01 | Java 17                                          | NOT_RUN | <br>                              |
| T02 | Сборка и исполняемый JAR                         | NOT_RUN | <br>                              |
| T03 | Отсутствие сторонних зависимостей                | NOT_RUN | <br>                              |
| T04 | Стандартная библиотека Java                      | NOT_RUN | <br>                              |
| T05 | 50–150 строк кода                                | NOT_RUN | <br>                              |
| T06 | Разделение производственного и проверочного кода | NOT_RUN | <br>                              |
| T07 | Отсутствие внешнего взаимодействия               | NOT_RUN | <br>                              |
| T08 | Консольный интерфейс                             | NOT_RUN | <br>                              |

## Расхождения

Заполняется по факту.

## Непроверенные условия

Заполняется по факту.

## Решение пользователя

PENDING.

Возможные статусы: PASS, FAIL, BLOCKED, NOT_RUN.

Для каждой проверки укажи фактическое наблюдение, а не только статус.

В конце проверь неизменность версии:

```
git rev-parse HEAD |
    Tee-Object "$run/git-hash-after.txt"

git status |
    Tee-Object "$run/git-status-after.txt"

Get-FileHash $jar -Algorithm SHA256 |
    Format-List |
    Tee-Object "$run/jar-hash-after.txt"
```

Хеш коммита и контрольная сумма JAR должны совпадать с первоначальными.

## **6. Актуальный журнал**

Скачать полный journal.md⁠

Сохранить с заменой `.work/journal/journal.md`.

Журнал содержит **29 уникальных записей**: 11 PRE, 4 Q и 14 H.

Добавлены H-014 и Q04. Зафиксировано прохождение CP-02 и начало STEP-03.

Сохрани точный текущий запрос и полный ответ:

```
.work/prompts/Q04-prompt-v1.0.md
.work/prompts/Q04-response-v1.0.md
```

## **7. Что предоставить в следующем запросе**

Для оценки результатов достаточно предоставить:

- `functional/summary.json`;
- `technical/results.md`;
- сводку автономного прогона S01;
- фактический Git-хеш;
- при наличии FAIL или BLOCKED — соответствующие `result.json`, stdout и stderr;
- подтверждение сохранения материалов.

Следующий запрос — **Q05**, продолжение STEP-03.

## **8. Дальнейший маршрут**

**STEP-03 — первичные проверки**

64 запуска и T01–T08

**Обнаружен дефект**

Регистрируем DEF-01, определяем область влияния и согласовываем переход к STEP-04.

**Дефектов нет**

Запрашиваем разрешение на контролируемое воспроизведение дефекта в отдельной копии.

При ошибке проверочного сценария — возврат к STEP-01. При недостаточности данных — остановка.

Даже если все 64 запуска и восемь технических проверок пройдены, для прохождения CP-03 необходимо выполнить критерий C09 — документировать минимум один фактически воспроизведённый и исправленный дефект.

## **9. Текущее состояние**

| Объект                            | Статус           |
| --------------------------------- | ---------------- |
| CP-01                             | PASS             |
| CP-02                             | PASS             |
| STEP-03                           | IN_PROGRESS      |
| Первичные функциональные проверки | NOT_RUN          |
| Первичные технические проверки    | NOT_RUN          |
| Зарегистрированные дефекты        | Пока отсутствуют |
| C09                               | Не подтверждён   |
| CP-03                             | PENDING          |
| STEP-04                           | NOT_ACTIVATED    |
| STEP-05                           | NOT_STARTED      |

**Ограничения:** фактические результаты локальной сборки и Git-коммита приняты на основании твоего подтверждения. Первичный прогон моделью не выполнялся. Ранее подготовленный скрипт проверен по его исходному тексту и используется без изменений.

Дополнительные решения ограничиваются идентификаторами прогонов и способом сохранения технических результатов.

Исходный код, сценарии и утверждённые документы не изменялись.

**К STEP-04 и STEP-05 пока не перехожу.**