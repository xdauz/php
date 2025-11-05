# PHP Docker Images for Laravel

[![Build Status](https://img.shields.io/badge/build-passing-brightgreen.svg)](https://gitlab.com/)
[![PHP Versions](https://img.shields.io/badge/PHP-8.2|8.3-blue.svg)](https://www.php.net/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![IonCube](https://img.shields.io/badge/IonCube-Supported-orange.svg)](https://www.ioncube.com/)

Оптимизированные PHP-FPM Docker-образы для Laravel проектов. Предлагает полную настройку, поддержку нескольких версий PHP, базовых ОС, окружений разработки/продакшена, а также вариантов с IonCube Loader.

## Особенности

- **Поддерживаемые версии PHP**: 8.2, 8.3
- **Базовые ОС**: Alpine Linux, Debian
- **Окружения**: Разработка (dev), Продакшен (prod)
- **Варианты**: Стандартный, с IonCube Loader
- **Multi-arch поддержка**: linux/arm/v7, linux/arm64/v8, linux/amd64
- **Оптимизация для Laravel**: настроены для наилучшей производительности Laravel
- **Предустановленные расширения**:
  - MySQL (pdo, pdo_mysql, mysqli)
  - Redis, Memcached
  - XML, GD (с поддержкой WebP), Zip
  - Calendar, BCMath, PCNTL
  - Intl, Exif, Opcache, и другие
- **IonCube Loader**: автоматическое определение архитектуры (x86_64, ARM64, ARMv7)
- **Настройка через переменные окружения**
- **Xdebug для dev-образов**
- **OpCache для prod-образов**
- **Безопасность**: минимальные права доступа, проверка подписи Composer

## Быстрый старт

### Использование с Docker Compose

Создайте `docker-compose.yml` файл:

```yaml
# Пример с стандартным образом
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

# Пример с образом IonCube для продакшена
services:
  php:
    image: registry.gitlab.com/php:8.3-fpm-debian-prod-ioncube
    volumes:
      - ./:/var/www:ro
    environment:
      PHP_MEMORY_LIMIT: "512M"
      PHP_OPCACHE_ENABLE: "1"
      PHP_OPCACHE_VALIDATE_TIMESTAMPS: "0"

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

#### Стандартные образы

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

#### Образы с IonCube Loader

| PHP Версия | ОС      | Окружение  | Тег |
|------------|---------|------------|-----|
| 8.2        | Alpine  | Разработка | `8.2-fpm-alpine-dev-ioncube` |
| 8.2        | Alpine  | Продакшен  | `8.2-fpm-alpine-prod-ioncube` |
| 8.2        | Debian  | Разработка | `8.2-fpm-debian-dev-ioncube` |
| 8.2        | Debian  | Продакшен  | `8.2-fpm-debian-prod-ioncube` |
| 8.3        | Alpine  | Разработка | `8.3-fpm-alpine-dev-ioncube` |
| 8.3        | Alpine  | Продакшен  | `8.3-fpm-alpine-prod-ioncube` |
| 8.3        | Debian  | Разработка | `8.3-fpm-debian-dev-ioncube` |
| 8.3        | Debian  | Продакшен  | `8.3-fpm-debian-prod-ioncube` |

## Настройка через переменные окружения

### Основные настройки PHP

| Переменная | Значение по умолчанию | Описание |
|------------|------------------------|----------|
| `PHP_MEMORY_LIMIT` | `256M` | Лимит памяти PHP |
| `PHP_MAX_EXECUTION_TIME` | `60` | Максимальное время выполнения скрипта |
| `PHP_UPLOAD_MAX_FILESIZE` | `100M` | Максимальный размер загружаемого файла |
| `PHP_POST_MAX_SIZE` | `100M` | Максимальный размер POST-данных |
| `PHP_EXPOSE_PHP` | `Off` | Показывать PHP в заголовках |

### Настройки PHP-FPM

| Переменная | Значение по умолчанию | Описание |
|------------|------------------------|----------|
| `PHP_FPM_USER` | `www-data` | Пользователь PHP-FPM |
| `PHP_FPM_GROUP` | `www-data` | Группа PHP-FPM |
| `PHP_FPM_LISTEN` | `9000` | Порт прослушивания PHP-FPM |
| `PHP_FPM_PM` | `dynamic` | Режим менеджера процессов |
| `PHP_FPM_PM_MAX_CHILDREN` | `20` | Максимальное количество дочерних процессов |
| `PHP_FPM_PM_START_SERVERS` | `3` | Количество процессов при запуске |
| `PHP_FPM_PM_MIN_SPARE_SERVERS` | `2` | Минимальное количество процессов в резерве |
| `PHP_FPM_PM_MAX_SPARE_SERVERS` | `5` | Максимальное количество процессов в резерве |

### Настройки OpCache

| Переменная | Значение по умолчанию | Описание |
|------------|------------------------|----------|
| `PHP_OPCACHE_ENABLE` | `1` | Включить OpCache |
| `PHP_OPCACHE_MEMORY_CONSUMPTION` | `256` | Память для OpCache (MB) |
| `PHP_OPCACHE_MAX_ACCELERATED_FILES` | `10000` | Максимальное количество файлов |
| `PHP_OPCACHE_MAX_WASTED_PERCENTAGE` | `10` | Максимальный процент потерянной памяти |
| `PHP_OPCACHE_VALIDATE_TIMESTAMPS` | `0` | Проверка временных меток (prod: 0) |

## Сборка образов

### Предварительные требования

- Docker с включенным buildx
- Make

### Сборка с Makefile

Клонируйте репозиторий и используйте команды Makefile:

```bash
# Показать доступные команды
make help

# Собрать конкретный стандартный образ
make build PHP=8.3 BASE=alpine TARGET=dev

# Собрать образ с IonCube
make build-with-ioncube PHP=8.3 BASE=alpine TARGET=dev

# Собрать все образы (стандартные и IonCube)
make build-all

# Собрать только стандартные образы
make build-standard

# Собрать только образы с IonCube
make build-ioncube

# Протестировать образ
make test PHP=8.3 BASE=alpine TARGET=prod

# Отправить в registry
make push PHP=8.3 BASE=alpine TARGET=dev

# Просканировать образ на уязвимости
make scan PHP=8.3 BASE=alpine TARGET=prod

# Просканировать образ с IonCube
make scan PHP=8.3 BASE=alpine TARGET=prod IONCUBE=true

# Показать список всех доступных образов
make list-images
```

## Использование IonCube

### Что такое IonCube Loader?

IonCube Loader — это расширение PHP, которое позволяет запускать скрипты, закодированные с помощью IonCube Encoder. Это популярное решение для защиты коммерческого PHP-кода.

### Архитектуры

Образы с IonCube поддерживают следующие архитектуры:
- **x86_64** (AMD64) - для серверов Intel/AMD
- **ARM64** (AArch64) - для современных ARM серверов
- **ARMv7** - для старых ARM устройств

### Проверка IonCube

Чтобы убедиться, что IonCube Loader загружен:

```bash
# Через docker
docker run --rm registry.gitlab.com/php:8.3-fpm-debian-prod-ioncube php -m | grep -i ioncube

# Внутри контейнера
php -m | grep -i ioncube
php --version  # IonCube версия будет показана в выводе
```

### Особенности IonCube образов

- IonCube Loader загружается первым (конфиг `00-ioncube.ini`)
- Автоматическое определение архитектуры процессора
- Совместим со всеми стандартными расширениями
- Healthcheck включает проверку IonCube Loader
- Поддержка multi-arch сборки

## Структура проекта

```
.
├── 8.2/                          # Dockerfile для PHP 8.2
│   ├── Dockerfile.alpine         # Версия на Alpine
│   ├── Dockerfile.alpine-ioncube # Версия на Alpine с IonCube
│   ├── Dockerfile.debian         # Версия на Debian
│   └── Dockerfile.debian-ioncube # Версия на Debian с IonCube
├── 8.3/                          # Dockerfile для PHP 8.3
│   ├── Dockerfile.alpine
│   ├── Dockerfile.alpine-ioncube
│   ├── Dockerfile.debian
│   └── Dockerfile.debian-ioncube
├── _shared/                      # Общие файлы для всех образов
│   ├── conf/                     # Шаблоны конфигурации
│   │   ├── php-overrides.ini
│   │   └── www.conf.template
│   └── docker-entrypoint.sh
├── example/                      # Пример использования
├── Makefile                      # Команды для сборки и управления
├── .gitlab-ci.yml                # Настройка CI/CD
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
3. Обновите версии в файлах:
   - `Dockerfile.alpine`
   - `Dockerfile.debian`
   - `Dockerfile.alpine-ioncube`
   - `Dockerfile.debian-ioncube`
4. Добавьте новую версию в `PHP_VERSIONS` в Makefile
5. Обновите `.gitlab-ci.yml` для включения новой версии в CI/CD
6. Убедитесь, что IonCube Loader поддерживает новую версию PHP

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
   # Стандартный образ
   make scan PHP=8.3 BASE=alpine TARGET=dev
   
   # Образ с IonCube
   make scan PHP=8.3 BASE=alpine TARGET=dev IONCUBE=true
   ```

## Лицензия

Этот проект распространяется под лицензией MIT. Подробности в файле [LICENSE](LICENSE).

**Примечание**: IonCube Loader распространяется под собственной лицензией IonCube Ltd. Использование IonCube Loader регулируется их условиями лицензии.

## Контакты

Вопросы и предложения отправляйте через Issues на GitLab/GitHub.