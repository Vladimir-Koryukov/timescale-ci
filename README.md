# TimescaleWebApi

Учебный проект по CI/CD на основе [TimescaleWebApi](https://github.com/Vladimir-Koryukov/TimescaleWebApi). API принимает CSV с датой, временем выполнения и значением. Сохраняет строки в PostgreSQL и считает статистику по файлу.

[Документация](https://vladimir-koryukov.github.io/timescale-ci/) · [Запуски](https://github.com/Vladimir-Koryukov/timescale-ci/actions) · [Релизы](https://github.com/Vladimir-Koryukov/timescale-ci/releases)

## Проверки

```bash
dotnet test Tests/Tests.csproj
export DB_PASSWORD=$(openssl rand -hex 24)
docker compose up -d --build --wait
bash scripts/smoke.sh
docker compose down
```

Для запуска нужны .NET 8, Docker Compose, curl и jq. Сохрани пароль для повторного запуска с тем же томом БД. Для проверки CSV скрипт использует имя ci.csv. Повторная загрузка заменяет строки этого файла.

## GitHub Actions

- `ci.yml` вызывает `checks.yml`, собирает образ и передаёт его в следующие задачи как артефакт `api`. При изменениях только в документации сборка образа пропускается.
- Ветки кроме master запускают xUnit. В PR доступны отчёт анализаторов C# и замечания по строкам. CodeQL проверяет код, Gitleaks — историю Git.
- Ветка feature/* запускает dev, master — dev и test, тег vX.Y.Z — prod. Вручную можно выбрать один контур. Каждый понедельник в 06:15 UTC запускается проверка ветки по умолчанию.
- На временной машине GitHub проверяется контрольная сумма, запускаются API и PostgreSQL. После проверки контейнеры и тестовый том удаляются.
- Для тега после успешной проверки создаётся релиз с архивом, SHA256SUMS и списком коммитов. Для master и тегов ntfy пересылает статусы задач и ссылку на запуск на основной подтверждённый адрес аккаунта. В GitHub Actions нужны секреты NTFY_TOPIC (имя темы) и NTFY_TOKEN (токен доступа ntfy).
- `pages.yml` собирает Docusaurus. В настройках Pages нужно выбрать GitHub Actions.

## Установка релиза на Ubuntu

На машине с Docker, Compose, curl и OpenSSL из каталога проекта запусти

```bash
sudo bash scripts/deploy.sh dev v1.0.0
```

Скрипт загружает образ из Releases, проверяет SHA256 и запускает его через Compose. Для test и prod замени первый аргумент. Для каждого контура создаётся свой том и пароль. Порты 8081, 8082 и 8083 доступны только на локальном интерфейсе. Пример проверки dev

```bash
curl http://127.0.0.1:8081/api/results
```
