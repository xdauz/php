#!/bin/sh
set -e

# Определение переменных в зависимости от типа образа (Alpine или Debian)
if [ -f "/etc/alpine-release" ]; then
    PHP_VERSION=$(php -r "echo PHP_MAJOR_VERSION.'.'.PHP_MINOR_VERSION;")
    PHP_INI_DIR="/etc/php${PHP_VERSION}"
    PHP_FPM_CONF="/etc/php${PHP_VERSION}/php-fpm.d/www.conf"
    PHP_FPM_TEMPLATE="/etc/php${PHP_VERSION}/php-fpm.d/www.conf.template"
    PHP_OVERRIDES_TEMPLATE="/etc/php${PHP_VERSION}/conf.d/99-overrides.ini.template"
    PHP_OVERRIDES_CONF="/etc/php${PHP_VERSION}/conf.d/99-overrides.ini"
    EXEC_CMD="su-exec"
else
    PHP_INI_DIR="/usr/local/etc/php"
    PHP_FPM_CONF="/usr/local/etc/php-fpm.d/www.conf"
    PHP_FPM_TEMPLATE="/usr/local/etc/php-fpm.d/www.conf.template"
    PHP_OVERRIDES_TEMPLATE="/usr/local/etc/php/conf.d/99-overrides.ini.template"
    PHP_OVERRIDES_CONF="/usr/local/etc/php/conf.d/99-overrides.ini"
    EXEC_CMD="gosu"
fi

# Подготовка директорий
if [ ! -d "/var/www" ]; then
    mkdir -p /var/www
    chown www-data:www-data /var/www
fi

# Создание конфигурационного файла PHP-FPM из шаблона
if [ -f "$PHP_FPM_TEMPLATE" ]; then
    envsubst < $PHP_FPM_TEMPLATE > "${PHP_FPM_CONF}.tmp"
    mv "${PHP_FPM_CONF}.tmp" "$PHP_FPM_CONF"
    echo "Настроен файл конфигурации PHP-FPM: $PHP_FPM_CONF"
fi

# Создание файла конфигурации PHP из шаблона
if [ -f "$PHP_OVERRIDES_TEMPLATE" ]; then
    envsubst < $PHP_OVERRIDES_TEMPLATE > "${PHP_OVERRIDES_CONF}.tmp"
    mv "${PHP_OVERRIDES_CONF}.tmp" "$PHP_OVERRIDES_CONF"
    echo "Настроен файл конфигурации PHP: $PHP_OVERRIDES_CONF"
fi

# Настройка разрешений для томов
if [ -n "$APP_PATH" ] && [ -d "$APP_PATH" ] && [ "$APP_PATH" != "/var/www" ]; then
    echo "Настройка каталога приложения: $APP_PATH"
    
    # Если APP_PATH отличается от рабочей директории, создаем симлинк
    if [ ! -L "/var/www" ]; then
        rm -rf /var/www
        ln -sf $APP_PATH /var/www
    fi
fi

# Настройка прав на каталог для проекта
if [ -d "/var/www" ]; then
    chown -R www-data:www-data /var/www
    # Поддержка группового доступа для совместной работы с volume
    chmod -R 775 /var/www
    
    # Убедимся, что директория storage имеет правильные разрешения
    if [ -d "/var/www/storage" ]; then
        chmod -R 775 /var/www/storage
        find /var/www/storage -type d -exec chmod 775 {} \;
        find /var/www/storage -type f -exec chmod 664 {} \;
    fi
fi

# Запуск от имени root или www-data
if [ "$(id -u)" = '0' ]; then
    # Первый аргумент с опцией -
    if [ "${1#-}" != "$1" ]; then
        set -- php-fpm "$@"
    fi
    
    # Если первый аргумент это команда php или php-fpm
    if [ "$1" = 'php-fpm' ]; then
        echo "Запуск PHP-FPM от имени www-data..."
        exec $EXEC_CMD www-data "$@"
    fi
fi

# Выполнение переданной команды
echo "Выполнение команды: $@"
exec "$@"