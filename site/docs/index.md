---
slug: /
title: Запуск API
sidebar_position: 1
---

Сервис принимает CSV, считает статистику по файлу и сохраняет строки в PostgreSQL. При повторной загрузке файла с тем же именем старые данные заменяются.

Нужны Docker и Compose. Из корня проекта в Linux:

```bash
export DB_PASSWORD=$(openssl rand -hex 16)
docker compose up -d --build --wait
curl http://127.0.0.1:8080/api/results
```

Сохрани пароль для следующих запусков. При первом старте API применяет миграции. Порт базы доступен только в сети Compose. Чтобы остановить сервис и сохранить данные, выполни `docker compose down`.

## Пример

```bash
printf '2025-01-01T10:00:00Z;1.5;10\n2025-01-01T11:00:00Z;2.5;20\n' > sample.csv
curl -F file=@sample.csv http://127.0.0.1:8080/api/files/upload
curl http://127.0.0.1:8080/api/files/sample.csv/values/latest
curl 'http://127.0.0.1:8080/api/results?fileName=sample.csv'
```

В ответе на загрузку должно быть `rowsInserted: 2`. Среднее и медиана значений равны 15. Последние значения идут от новых к старым.
