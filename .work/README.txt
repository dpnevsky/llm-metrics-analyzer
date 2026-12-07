LLM Metrics Analyzer — инструкция по воспроизведению
Версия приложения: 1.0-SNAPSHOT. Требования: 1.0. Сценарии: 1.0.
Проверенная версия реализации: f2efb8f415d89df3024c13043e2674db9e9d2b38

1. Назначение
Консольный анализ метрик LLM по одному локальному CSV: количества запросов,
процент ошибок, задержки (средняя, минимум, максимум, P50/P95/P99), токены.
Java 17, стандартная библиотека; без сети, БД и сторонних зависимостей приложения.

2. Инструменты и рабочая директория
Распакуйте архив в отдельный каталог. Откройте PowerShell в корне распакованного
проекта (рядом с pom.xml и README.txt). Требуются JDK 17 и Maven; Git для сборки
из архива не нужен. Проверьте версии:
    java -version
    javac -version
    mvn -version
Java, Javac и JVM Maven должны быть версии 17. При первой сборке Maven может
загрузить плагины из репозиториев. Для запуска приложения сеть не требуется.

3. Сборка и контрольный запуск
    mvn clean verify
    java -jar target/llm-metrics-analyzer-1.0-SNAPSHOT.jar src/test/resources/data/sample.csv
Ожидается BUILD SUCCESS, код сборки 0; путь JAR указан в команде.
В манифесте Main-Class: com.dpnevsky.LlmMetricsAnalyzer.
Для контрольного запуска ожидаются пустой stderr, exit 0 и ровно 13 строк stdout:

total_requests=5
successful_requests=3
failed_requests=2
error_rate_percent=40.00
avg_latency_ms=400.00
min_latency_ms=100
max_latency_ms=1000
p50_latency_ms=300
p95_latency_ms=1000
p99_latency_ms=1000
total_input_tokens=150
total_output_tokens=100
total_tokens=250

Чтобы сохранить потоки в PowerShell без перекодирования:
    cmd.exe /d /c "java -jar target/llm-metrics-analyzer-1.0-SNAPSHOT.jar src/test/resources/data/sample.csv > stdout.txt 2> stderr.txt"
    $LASTEXITCODE
    Get-Content stdout.txt
    (Get-Item stderr.txt).Length
Сравните со значениями выше; для Windows можно использовать fc.exe /b с
.work/process/expected-v1.0/S01/stdout.txt. Учитываются платформенные окончания
строк согласно требованиям. В stderr должно быть 0 байт.

4. Формат CSV и ошибки
UTF-8 без BOM; точный заголовок:
model,status,latency_ms,input_tokens,output_tokens
Ровно 5 полей, разделитель — запятая, без кавычек, пробелов вокруг полей и
пустых строк. Имя модели: [A-Za-z0-9][A-Za-z0-9._:/-]*. Статус SUCCESS или ERROR.
Числовые поля: ASCII-цифры, значения 0..2147483647, ведущие нули допустимы.
Окончания LF/CRLF/CR; последний перевод строки необязателен. Дубли учитываются.
Пустая выборка с правильным заголовком: количества и токены 0, задержки и доля
ошибок N/A. Все записи, включая ERROR, участвуют в расчёте задержек и токенов.
Код 0 — успех; 1 — ошибка чтения/формата, 2 — неверные аргументы.
При ошибке stdout пуст, stderr содержит точное сообщение согласно требованиям.

5. Структура и материалы
README.md — описание приложения; src/main/java — производственный код;
src/test/java и src/test/resources/data — проверочные материалы;
docs/requirements/requirements-v1.0.md — утверждённые требования.
.work/completion-criteria-v1.0.md — критерии завершения;
.work/process/ — карты 1.0/1.1, контракты, сценарии, скрипт и эталоны;
.work/prompts/ — точные запросы/ответы и подготовленные шаблоны;
.work/journal/journal.md — единый журнал, реестр решений по аудиту;
.work/transfer/process-audit-v1.0/ — исторический пакет передачи в Audit;
.work/verification/primary/ — первичные прогоны;
.work/verification/failures/DEF-01/ — снимки кода и история дефекта;
.work/verification/final/final-01/ — итоговый прогон, технические результаты,
матрица traceability-v1.0.md; в technical/T07/ сохранены исходное расхождение
и дополнительные доказательства Q10;
.work/verification/final/acceptance-v1.0.md — решение о приёмке;
.work/final-report.docx — отчёт с паспортом проекта и рефлексией.

6. Итоговые проверки
По представленным материалам: 64/64 функциональных, 8/8 технических,
12/12 требований PASS. Контролируемый DEF-01 устранён в отдельной копии
за один запрос на исправление; основная версия сохранена.
Полный скрипт .work/process/scenario-tools-v1.0.ps1 использовался в исходном
Git-проекте. Режим final привязан к Git-версии; для контрольного запуска
из архива без .git используйте команды раздела 3, не режим final.
Ограничения приложения приведены в требованиях; незапрошенные функции
не реализованы. Фактическая проверка окончательного ZIP выполняется отдельно,
после упаковки; её результаты не считаются полученными до выполнения.
