# ИППРПО — Инструменты поддержки процессов разработки ПО (4-й курс, 7-й семестр)

Лабораторные работы по Java, Maven, CI/CD (Jenkins), статическому анализу (Checkstyle), мониторингу (Prometheus + Grafana), управлению конфигурациями, автоматическому деплою и тестированию надёжности.

## 1. Структура папки

- `lab01/`, `lab02/` — автономные проекты IntelliJ IDEA (чистая Java → Maven), не требующие Docker.
- [jenkins/](jenkins/) — инфраструктура Docker Compose (`compose.yaml`, `Dockerfile`, `prometheus.yml`), в которой монтируется каталог `./projects:/projects`:
  - **Jenkins** (`:8080`, образ `jenkins/jenkins:jdk25` с предустановленным Maven) — сборка, проверки, тестирование и деплой `lab03`–`lab09`.
  - **Prometheus** (`:9090`, `prom/prometheus:latest`) — сбор метрик приложения (`host.docker.internal:8081/metrics`, интервал 1 с).
  - **Grafana** (`:3000`, `grafana/grafana:latest`) — визуализация метрик на дашбордах.
  - [jenkins/git-history/](jenkins/git-history/) — полные локальные истории Git-репозиториев `lab04`–`lab09` (`.bundle`-архивы и лог [git_log.txt](jenkins/git-history/git_log.txt)). Инструкция по восстановлению вынесена в [GIT_HISTORY.md](GIT_HISTORY.md).

Артефакты сборки и деплоя (`target/`, `out/`, `.idea/`, `lab08_deploy/`, `lab09_deploy/`) исключены через `.gitignore` и пересоздаются при сборке.

## 2. Эволюция пайплайнов и SCM-репозитории

Каждая следующая лабораторная работа (`lab01` → `lab09`) является поэтапной доработкой предыдущего проекта (сервис доставки еды: `Customer`, `Dish`, `Order`, `OrderRepository`, `OrderService`) и его `Jenkinsfile`:

| Папка | Задание | Что добавлено / изменено | Исходный GitHub-репозиторий (SCM) | Коммитов |
| :--- | :--- | :--- | :--- | :---: |
| `lab01/` | `ЛР_1_ИППРПО.docx` | Классы предметной области, IntelliJ IDEA, [Теория_01.txt](lab01/Теория_01.txt) | — | — |
| `lab02/` | `ЛР_2_ИППРПО.docx` | Миграция на Maven (`pom.xml`), структура `src/main` и `src/test`, [Теория_02.txt](lab02/Теория_02.txt) | — | — |
| `jenkins/projects/lab03/` | `ЛР_3_ИППРПО.docx` | Первый Jenkins Pipeline (`dir('/projects/lab03')`: `Build → Test → Package`) | — (локальная папка) | — |
| `jenkins/projects/lab04/` | `ЛР_4_ИППРПО.docx` | Перенос в Git и переход на Pipeline from SCM | `https://github.com/zmorok/lab04-ipprpo.git` | 10 |
| `jenkins/projects/lab05/` | `ЛР_5_ИППРПО.docx` | Статический анализ (`checkstyle.xml`, стадия `Static Analysis`) и логирование Logback | `https://github.com/zmorok/lab05-ipprpo.git` | 22 |
| `jenkins/projects/lab06/` | `ЛР_6_ИППРПО.docx` | Экспорт метрик `/metrics` для Prometheus и визуализация в Grafana | `https://github.com/zmorok/lab06-ipprpo.git` | 29 |
| `jenkins/projects/lab07/` | `ЛР_7_ИППРПО.docx` | Конфигурации окружений (`config/dev.properties`, `config/test.properties`), `Validate Environment`, Jenkins Credentials (`food-delivery-admin-secret`) | `https://github.com/zmorok/lab07-ipprpo.git` | 36 |
| `jenkins/projects/lab08/` | `ЛР_8_ИППРПО.docx` | Автоматический `Deploy` в `/projects/lab08_deploy`, резервное копирование JAR, `Run and Verify` (smoke-тест) и автоматический `ROLLBACK` при сбое | `https://github.com/zmorok/lab08-ipprpo.git` | 48 |
| `jenkins/projects/lab09/` | `ЛР_9_ИППРПО.docx` | Стадия `Reliability Testing` (отдельный прогон `*ReliabilityTest`) и деплой в `/projects/lab09_deploy` | `https://github.com/zmorok/lab09-ipprpo.git` | 58 |

## 3. Запуск Docker Compose

```bash
cd jenkins
docker compose up -d
```

Сервисы после запуска:
- Jenkins: `http://localhost:8080`
- Prometheus: `http://localhost:9090`
- Grafana: `http://localhost:3000`

Для прогона стадий верификации в `lab07`–`lab09` в Jenkins должен быть создан Secret text credential с идентификатором `food-delivery-admin-secret`.

Инструкция по восстановлению локальных Git-репозиториев `lab04`–`lab09` из `.bundle`-архивов находится в отдельном файле [GIT_HISTORY.md](GIT_HISTORY.md).
