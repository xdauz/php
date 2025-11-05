# PHP Docker Images for Laravel

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen.svg)](https://gitlab.com/)
[![PHP Versions](https://img.shields.io/badge/PHP-8.2|8.3-blue.svg)](https://www.php.net/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Оптимизированные PHP-FPM Docker-образы для Laravel проектов. Предлагает полную настройку, поддержку нескольких версий PHP, базовых ОС и окружений разработки/продакшена.

## Особенности

- **Поддерживаемые версии PHP**: 8.2, 8.3
- **Базовые ОС**: Alpine, Debian
- **Окружения**: Разработка (dev), Продакшен (prod)
- **Multi-arch поддержка**: linux/arm/v7, linux/arm64/v8, linux/amd64
- **Оптимизация для Laravel**: настроены для наилучшей производительности Laravel
- **Предустановленные расширения**:
  - MySQL (pdo, pdo_mysql, mysqli)
  - Redis
  - XML, GD, Zip
  - Calendar, BCMath, PCNTL
  - Intl, Exif, и другие
- **Настройка через переменные окружения**
- **Xdebug для dev-образов**
- **OpCache для prod-образов**

## Быстрый старт

### Использование с Docker Compose

Создайте `docker-compose.yml` файл:

```yaml
services:
  php:
    image: registry.gitlab.com/php:8.3-fpm-alpine-dev
    volumes:
      - ./:/var/www:delegated
    environment:
      PHP_MEMORY_LIMIT: "512M"
      PHP_UPLOAD_MAX_FILESIZE: "100M"
      PHP_POST_MAX_SIZE: "100M"
      PHP_FPM_PM: "dynamic"
      PHP_FPM_PM_MAX_CHILDREN: "10"
      XDEBUG_MODE: "debug,develop"
      XDEBUG_CONFIG: "client_host=host.docker.internal"
    extra_hosts:
      - "host.docker.internal:host-gateway"

  nginx:
    image: nginx:alpine
    volumes:
      - ./:/var/www:delegated
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
    ports:
      - "8080:80"
    depends_on:
      - php
```

Полный пример настройки можно найти в директории [example/](example/).

### Доступные образы

Образы доступны в следующих вариантах:

| PHP Версия | ОС      | Окружение  | Тег |
|------------|---------|------------|-----|
| 8.2        | Alpine  | Разработка | `8.2-fpm-alpine-dev` |
| 8.2        | Alpine  | Продакшен  | `8.2-fpm-alpine-prod` |
| 8.2        | Debian  | Разработка | `8.2-fpm-debian-dev` |
| 8.2        | Debian  | Продакшен  | `8.2-fpm-debian-prod` |
| 8.3        | Alpine  | Разработка | `8.3-fpm-alpine-dev` |
| 8.3        | Alpine  | Продакшен  | `8.3-fpm-alpine-prod` |
| 8.3        | Debian  | Разработка | `8.3-fpm-debian-dev` |
| 8.3        | Debian  | Продакшен  | `8.3-fpm-debian-prod` |

## Настройка через переменные окружения

| Переменная | Значение по умолчанию | Описание |
|------------|------------------------|----------|
| `PHP_MEMORY_LIMIT` | `128M` | Лимит памяти PHP |
| `PHP_MAX_EXECUTION_TIME` | `30` | Максимальное время выполнения скрипта |
| `PHP_UPLOAD_MAX_FILESIZE` | `20M` | Максимальный размер загружаемого файла |
| `PHP_POST_MAX_SIZE` | `20M` | Максимальный размер POST-данных |
| `PHP_EXPOSE_PHP` | `Off` | Показывать PHP в заголовках |
| `PHP_FPM_USER` | `www-data` | Пользователь PHP-FPM |
| `PHP_FPM_GROUP` | `www-data` | Группа PHP-FPM |
| `PHP_FPM_LISTEN` | `9000` | Порт прослушивания PHP-FPM |
| `PHP_FPM_PM` | `dynamic` | Режим менеджера процессов |
| `PHP_FPM_PM_MAX_CHILDREN` | `5` | Максимальное количество дочерних процессов |
| `PHP_FPM_PM_START_SERVERS` | `2` | Количество процессов при запуске |
| `PHP_FPM_PM_MIN_SPARE_SERVERS` | `1` | Минимальное количество процессов в резерве |
| `PHP_FPM_PM_MAX_SPARE_SERVERS` | `3` | Максимальное количество процессов в резерве |

## Сборка образов

### Предварительные требования

- Docker с включенным buildx
- Make

### Сборка с Makefile

Клонируйте репозиторий и используйте команды Makefile:

```bash
# Показать доступные команды
make help

# Собрать конкретный образ
make build PHP=8.3 BASE=alpine TARGET=dev

# Собрать все образы
make build-all

# Протестировать образ
make test PHP=8.3 BASE=alpine TARGET=prod

# Отправить в registry
make push PHP=8.3 BASE=alpine TARGET=dev

# Просканировать образ на уязвимости
make scan PHP=8.3 BASE=alpine TARGET=prod
```

## Структура проекта

```
.
├── 8.2/                   # Dockerfile для PHP 8.2
│   ├── Dockerfile.alpine  # Версия на Alpine
│   └── Dockerfile.debian  # Версия на Debian 
├── 8.3/                   # Dockerfile для PHP 8.3
│   ├── Dockerfile.alpine
│   └── Dockerfile.debian
├── _shared/               # Общие файлы для всех образов
│   ├── conf/              # Шаблоны конфигурации
│   │   ├── php-overrides.ini
│   │   └── www.conf.template
│   └── docker-entrypoint.sh
├── example/               # Пример использования
├── Makefile               # Команды для сборки и управления
├── .gitlab-ci.yml         # Настройка CI/CD
└── README.md
```

## Внесение изменений и развитие проекта

### Как внести свой вклад

1. Форкните репозиторий
2. Создайте ветку с вашей фичей/исправлением (`git checkout -b feature/amazing-feature`)
3. Закоммитьте изменения (`git commit -m 'Add some amazing feature'`)
4. Отправьте ветку (`git push origin feature/amazing-feature`)
5. Откройте Pull Request

### Добавление поддержки новой версии PHP

Чтобы добавить поддержку новой версии PHP (например, PHP 8.4):

1. Создайте директорию `8.4/` в корне проекта
2. Скопируйте и адаптируйте Dockerfile из существующей версии:
   ```bash
   cp -r 8.3/ 8.4/
   ```
3. Обновите версии в файлах `Dockerfile.alpine` и `Dockerfile.debian`
4. Добавьте новую версию в `PHP_VERSIONS` в Makefile
5. Обновите `.gitlab-ci.yml` для включения новой версии в CI/CD

### Добавление/обновление расширений PHP

Чтобы добавить новое расширение PHP:

1. Для образов на Debian:
   - Найдите соответствующий блок установки расширений в `Dockerfile.debian`
   - Добавьте новое расширение, используя `docker-php-ext-install` или `pecl install`

2. Для образов на Alpine:
   - Найдите блок `apk add` в `Dockerfile.alpine`
   - Добавьте новое расширение в формате `php${PHP_NAME}-[extension-name]`

3. Обновите список функций в README.md

### Модификация конфигурации PHP

Настройки PHP хранятся в двух местах:
- Основные настройки в `_shared/conf/php-overrides.ini`
- Настройки PHP-FPM в `_shared/conf/www.conf.template`

Все изменения в этих файлах повлияют на все образы.

### Тестирование изменений

После внесения изменений рекомендуется:

1. Собрать образы:
   ```bash
   make build PHP=8.3 BASE=alpine TARGET=dev
   ```

2. Запустить тесты:
   ```bash
   make test PHP=8.3 BASE=alpine TARGET=dev
   ```

3. Проверить образы на уязвимости:
   ```bash
   make scan PHP=8.3 BASE=alpine TARGET=dev
   ```

## Лицензия

Этот проект распространяется под лицензией MIT. Подробности в файле [LICENSE](LICENSE).

## Контакты

Вопросы и предложения отправляйте через Issues на GitLab/GitHub.
