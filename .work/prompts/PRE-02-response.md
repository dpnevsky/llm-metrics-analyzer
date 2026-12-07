# **Подготовка рабочего окружения LLM Metrics Analyzer**

На данном этапе подготовим только окружение, Maven-проект, структуру директорий и систему контроля версий Git.

Функциональные требования, архитектуру приложения и исходный Java-код пока не разрабатываем.

## **1. Проверка установленных инструментов**

Открой PowerShell и последовательно выполни следующие команды.

| Инструмент    | Команда                     | Ожидаемый результат             |
| ------------- | --------------------------- | ------------------------------- |
| Java          | `java -version`             | Java 17                         |
| Java Compiler | `javac -version`            | javac 17                        |
| Maven         | `mvn -version`              | Maven 3.9.x рекомендуется       |
| Git           | `git --version`             | Git 2.x                         |
| PowerShell    | `$PSVersionTable.PSVersion` | Установленная версия PowerShell |
| JAVA_HOME     | `$env:JAVA_HOME`            | Путь к JDK 17                   |

Дополнительно проверь, откуда запускаются исполняемые файлы:

```
where.exe java
where.exe javac
where.exe mvn
where.exe git
```

Особое внимание обрати на результат команды:

```
mvn -version
```

В выводе должно присутствовать:

```
Apache Maven 3.9.x
Java version: 17.x.x
Java home: <path-to-jdk-17>
OS name: "windows..."
```

Это пример ожидаемого вывода, а не результат фактической проверки твоего компьютера.

### **Если Maven использует другую версию Java**

Укажи фактический путь к установленному JDK 17:

```
$env:JAVA_HOME = "C:\Program Files\Java\jdk-17"
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
```

Путь приведён в качестве примера. Его необходимо заменить на путь к установленному JDK.

Эти команды изменяют переменные окружения только для текущего сеанса PowerShell.

Для постоянной настройки в Windows открой:

**Система → Дополнительные параметры системы → Переменные среды.**

Установи переменную `JAVA_HOME` и добавь `%JAVA_HOME%\bin` в `Path`, проверив, чтобы более ранние записи не указывали на другую версию Java.

После этого перезапусти PowerShell и повтори:

```
java -version
javac -version
mvn -version
```

**Критерий проверки:** Java, компилятор и Maven используют JDK 17.

## **2. Создание Maven-проекта**

Создадим Maven-проект вручную через PowerShell, а затем откроем его в IntelliJ IDEA.

Это позволит избежать автоматически сгенерированных Java-классов, тестов и сторонних зависимостей.

### **2.1. Создание корневой директории**

```
Set-Location "$HOME\IdeaProjects"

New-Item -ItemType Directory -Name "llm-metrics-analyzer"

Set-Location "llm-metrics-analyzer"
```

Проверка:

```
Get-Location
Get-ChildItem -Force
```

Ожидаемый путь:

```
C:\Users\<username>\IdeaProjects\llm-metrics-analyzer
```

### **2.2. Создание pom.xml**

Выполни:

```
New-Item -ItemType File -Name "pom.xml"

notepad pom.xml
```

Добавь следующее содержимое:

```

<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
         https://maven.apache.org/xsd/maven-4.0.0.xsd">

    <modelVersion>4.0.0</modelVersion>

    <groupId>com.example</groupId>
    <artifactId>llm-metrics-analyzer</artifactId>
    <version>1.0-SNAPSHOT</version>
    <packaging>jar</packaging>

    <properties>
        <maven.compiler.release>17</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.13.0</version>
            </plugin>
        </plugins>
    </build>

</project>

```

Назначение основных параметров:

| Параметр                 | Назначение                         |
| ------------------------ | ---------------------------------- |
| `groupId`                | Идентификатор группы проектов      |
| `artifactId`             | Название проекта                   |
| `version`                | Версия разрабатываемого приложения |
| `packaging`              | Формирование JAR-файла             |
| `maven.compiler.release` | Компиляция для Java 17             |
| `sourceEncoding`         | Кодировка исходных файлов UTF-8    |
| `maven-compiler-plugin`  | Плагин компиляции Java             |

В качестве `groupId` пока выбран нейтральный идентификатор `com.example`. Это предварительное техническое решение, которое при необходимости можно изменить.

Сторонние зависимости приложения отсутствуют. Maven Compiler Plugin является инструментом сборки, а не библиотекой приложения.

Проверка:

```
mvn validate
```

Ожидаемый результат:

```
[INFO] BUILD SUCCESS
```

## **3. Создание структуры директорий**

Предлагаю разделить материалы на две группы:

- Производственные материалы проекта: исходный код, тестовые данные, технические требования.
- Рабочие материалы: промпты, журнал работы и результаты проверок.

Рабочие материалы будут находиться в отдельной директории `.work` и не будут автоматически попадать в публичный Git-репозиторий.

**llm-metrics-analyzer**

&#x20;src

&#x20;main

&#x20;java

&#x20;resources

&#x20;test

&#x20;java

&#x20;resources

&#x20;data

&#x20;docs

&#x20;requirements

&#x20;.work Локальные материалы

&#x20;prompts

&#x20;journal

&#x20;verification

&#x20;pom.xml

&#x20;.gitignore

&#x20;README.md

### **3.1. Создание директорий через PowerShell**

Находясь в корневой директории проекта, выполни:

```
$directories = @(
    "src/main/java",
    "src/main/resources",
    "src/test/java",
    "src/test/resources/data",
    "docs/requirements",
    ".work/prompts",
    ".work/journal",
    ".work/verification"
)

New-Item -ItemType Directory -Force -Path $directories
```

### **3.2. Назначение директорий**

| Директория                | Содержимое                                 |
| ------------------------- | ------------------------------------------ |
| `src/main/java`           | Производственный Java-код                  |
| `src/main/resources`      | Ресурсы приложения при необходимости       |
| `src/test/java`           | Код тестирования                           |
| `src/test/resources/data` | Тестовые CSV-файлы                         |
| `docs/requirements`       | Версии технических требований              |
| `.work/prompts`           | Использованные рабочие промпты             |
| `.work/journal`           | Журнал разработки                          |
| `.work/verification`      | Результаты компиляции, запусков и проверок |

### **3.3. Сохранение пустых директорий в Git**

Git не отслеживает пустые директории. Чтобы сохранить структуру проекта до появления исходного кода, создадим файлы `.gitkeep`.

```
$trackedDirectories = @(
    "src/main/java",
    "src/main/resources",
    "src/test/java",
    "src/test/resources/data",
    "docs/requirements"
)

foreach ($directory in $trackedDirectories) {
    New-Item -ItemType File -Path "$directory/.gitkeep"
}
```

Файлы `.gitkeep` не являются частью производственного Java-кода и не учитываются в ограничении 50–150 строк.

Проверка:

```
tree /F /A
```

## **4. Открытие проекта в IntelliJ IDEA**

### **4.1. Импорт Maven-проекта**

1. Запусти IntelliJ IDEA.
2. Выбери `File → Open`.
3. Укажи директорию `llm-metrics-analyzer`.
4. При необходимости подтверди открытие доверенного проекта.
5. Дождись импорта Maven-конфигурации.

Если IntelliJ IDEA не распознала Maven-проект автоматически, нажми правой кнопкой мыши на `pom.xml` и выбери `Add as Maven Project`.

### **4.2. Настройка Java 17**

Открой:

`File → Project Structure → Project`

Установи следующие параметры:

## **Project Settings**

Project name

llm-metrics-analyzer

SDK

JDK 17

Language level

17 — Sealed types, always-strict floating-point semantics

Cancel

Apply

Это схема необходимых настроек, а не фактический скриншот установленной IntelliJ IDEA.

Если JDK 17 отсутствует в списке, используй `Add SDK → JDK` и укажи путь к установленному JDK.

В разделе:

`File → Project Structure → Modules`

проверь, что модуль наследует Project SDK и использует Java 17.

### **4.3. Настройка Maven**

Открой:

`File → Settings → Build, Execution, Deployment → Build Tools → Maven`

| Настройка                    | Значение                               |
| ---------------------------- | -------------------------------------- |
| Maven home path              | Установленный Maven или Bundled Maven  |
| User settings file           | Стандартное значение                   |
| Local repository             | Стандартное значение                   |
| Work offline                 | Выключено на этапе первичной настройки |
| Importing → JDK for importer | JDK 17                                 |
| Runner → JRE                 | Project JDK 17                         |

Для согласованности сборок рекомендуется использовать тот же установленный Maven, который запускается из PowerShell.

### **4.4. Проверка директорий в IntelliJ IDEA**

После импорта Maven-проекта директории должны иметь следующие назначения:

**src/main/java**

Sources Root

**src/test/java**

Test Sources Root

**src/main/resources**

Resources Root

**src/test/resources**

Test Resources Root

**docs и .work**

Обычные директории, не участвующие в компиляции

При необходимости назначение директории можно установить через контекстное меню `Mark Directory as`.

### **4.5. Настройка кодировки**

Открой:

`File → Settings → Editor → File Encodings`

Установи:

| Параметр                              | Значение |
| ------------------------------------- | -------- |
| Global Encoding                       | UTF-8    |
| Project Encoding                      | UTF-8    |
| Default encoding for properties files | UTF-8    |

Открой встроенный терминал IntelliJ IDEA и выполни:

```
java -version
mvn -version
```

Проверь, что встроенный терминал также использует Java 17.

## **5. Настройка Git**

### **5.1. Инициализация репозитория**

В корневой директории проекта выполни:

```
git init -b main
```

Проверка:

```
git status
git branch --show-current
```

Название текущей ветки должно быть `main`.

### **5.2. Проверка автора коммитов**

```
git config --get user.name
git config --get user.email
```

Если данные отсутствуют или необходимо использовать другие данные для этого проекта:

```
git config --local user.name "Your Name"
git config --local user.email "your-email@example.com"
```

Замени значения на собственные.

### **5.3. Создание .gitignore**

Выполни:

```
@'
# Maven build output
/target/

# IntelliJ IDEA
/.idea/
*.iml
*.ipr
*.iws

# Compiled Java files
*.class

# Local working materials
/.work/

# Operating system files
.DS_Store
Thumbs.db
'@ | Set-Content -Path ".gitignore" -Encoding ascii
```

Таким образом, в Git не попадут результаты сборки, локальные настройки IDE, промпты, рабочий журнал и результаты проверок.

При этом тестовые CSV-файлы и технические требования смогут храниться в репозитории.

Проверка правил исключения:

```
git check-ignore -v target/
git check-ignore -v .idea/
git check-ignore -v .work/prompts/
git check-ignore -v .work/journal/
git check-ignore -v .work/verification/
```

Для каждого указанного пути Git должен вывести соответствующее правило исключения.

### **5.4. Создание минимального README.md**

Поскольку утверждённых требований и реализации ещё нет, пока достаточно указать название проекта.

```
'# LLM Metrics Analyzer' |
    Set-Content -Path "README.md" -Encoding ascii
```

Не будем преждевременно описывать формат CSV, алгоритмы расчёта метрик, архитектуру и способы запуска приложения.

## **6. Проверка Maven-сборки**

Выполни:

```
mvn clean verify
```

На данном этапе Maven должен проверить конфигурацию проекта и выполнить предусмотренные жизненным циклом сборки этапы.

Ожидаемый итог:

```
[INFO] BUILD SUCCESS
```

Проверка наличия JAR-файла:

```
Get-ChildItem target
```

Ожидаемое название:

```
llm-metrics-analyzer-1.0-SNAPSHOT.jar
```

Проверка содержимого JAR:

```
jar tf target/llm-metrics-analyzer-1.0-SNAPSHOT.jar
```

Поскольку исходный код ещё отсутствует, исполняемых классов приложения внутри JAR-файла быть не должно.

**Важно:** успешная сборка пустого Maven-проекта подтверждает корректность базовой конфигурации, но не работоспособность будущего приложения и не прохождение функциональных тестов.

При первой сборке Maven может обращаться к репозиториям для загрузки плагинов. Это не нарушает ограничение на отсутствие сетевого взаимодействия у разрабатываемого приложения.

## **7. Сохранение результатов проверки окружения**

Для сохранения фактических результатов выполни следующие команды:

```
java -version 2>&1 |
    Out-File ".work/verification/01-java-version.txt"

javac -version 2>&1 |
    Out-File ".work/verification/02-javac-version.txt"

mvn -version 2>&1 |
    Out-File ".work/verification/03-maven-version.txt"

git --version 2>&1 |
    Out-File ".work/verification/04-git-version.txt"

tree /F /A |
    Out-File ".work/verification/05-project-structure.txt"
```

Отдельно сохрани результат сборки:

```
mvn clean verify 2>&1 |
    Tee-Object -FilePath ".work/verification/06-initial-build.txt"

$LASTEXITCODE
```

Код завершения `0` будет означать успешное завершение команды Maven.

Проверка сохранённых файлов:

```
Get-ChildItem .work/verification
```

Просмотр результата сборки:

```
Get-Content .work/verification/06-initial-build.txt
```

Таким образом, результаты проверок будут основаны на реальных выводах инструментов.

## **8. Создание первого Git-коммита**

Проверь состояние репозитория:

```
git status --short
```

Добавь файлы:

```
git add .
```

Проверь подготовленные к коммиту изменения:

```
git diff --cached --stat
git diff --cached
git ls-files
```

Убедись, что директории `.work`, `.idea` и `target` не попали в список отслеживаемых файлов.

Если результаты проверок соответствуют ожидаемым, создай первый коммит:

```
git commit -m "Initialize Maven project structure"
```

Проверка:

```
git log --oneline
git status
```

Ожидаемое состояние рабочей директории:

```
On branch main
nothing to commit, working tree clean
```

Первый коммит фиксирует только подготовку проекта, а не утверждение требований или реализацию приложения.

## **9. Итоговая проверка рабочего окружения**

Отмечай пункты по мере фактического выполнения.

## **Готовность окружения**

## **15 / 15**

Java 17 установлена и доступна из PowerShell

Компилятор javac использует Java 17

Maven использует JDK 17

Git установлен и настроен

Создан Maven-проект llm-metrics-analyzer

Созданы необходимые директории

Настроена кодировка UTF-8

IntelliJ IDEA использует JDK 17

В pom.xml отсутствуют сторонние зависимости приложения

Настроен .gitignore

Команда mvn clean verify завершилась успешно

Сформирован JAR-файл

Сохранены фактические результаты проверок

Создан первый Git-коммит

Рабочая директория Git находится в чистом состоянии

&#x20;Все пункты отмечены пользователем

&#x20;Скопировать результаты проверки

## **10. Принятые технические решения и ограничения**

| Параметр                    | Решение                      |
| --------------------------- | ---------------------------- |
| Способ создания проекта     | Maven-проект без archetype   |
| Group ID                    | `com.example`                |
| Начальная версия            | `1.0-SNAPSHOT`               |
| Формат сборки               | JAR                          |
| Основная ветка Git          | `main`                       |
| Кодировка                   | UTF-8                        |
| Хранение рабочих материалов | Локальная директория `.work` |
| Сторонние библиотеки        | Отсутствуют                  |
| Удалённый репозиторий       | Пока не подключён            |
| Производственный Java-код   | Не создавался                |
| Архитектура                 | Не определялась              |
| Технические требования      | Не формулировались           |

Директории, идентификатор группы, начальная версия и способ хранения рабочих материалов предложены мной в рамках подготовки окружения. Директория `.work` исключена из Git, поэтому её содержимое потребуется сохранять отдельно.

Фактический доступ к твоему компьютеру отсутствует. Команды не выполнялись, результаты сборки и проверок не подтверждены.

**На этом подготовительная задача завершена в части предоставления инструкции. К разработке требований, архитектуры и исходного кода не переходим.**