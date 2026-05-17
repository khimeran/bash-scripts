#!/bin/bash
set -euo pipefail

# =============================================
# Скрипт деплоя приложения
# Использование: ./deploy.sh [start|stop|restart|status|logs]
# =============================================

# Настройки
APP_NAME="study-app"
APP_DIR="$HOME/etr_study_api"
COMPOSE_FILE="$APP_DIR/docker-compose.yml"
LOG_FILE="/tmp/deploy.log"

# =============================================
# ФУНКЦИИ
# =============================================

# Функция логирования
# Принимает аргументы: уровень и сообщение
log() {
    local level=$1    # local — переменная видна только внутри функции
    local message=$2
    local timestamp=$(date +"%Y-%m-%d %H:%M:%S")
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
    # tee -a — вывести на экран И записать в файл
}

# Функция проверки что Docker запущен
check_docker() {
    if ! docker info > /dev/null 2>&1; then
        log "ERROR" "Docker не запущен!"
        exit 1    # выйти с кодом ошибки
    fi
    log "INFO" "Docker работает"
}

# Функция проверки что файл compose существует
check_compose_file() {
    if [[ ! -f "$COMPOSE_FILE" ]]; then
        log "ERROR" "Файл не найден: $COMPOSE_FILE"
        exit 1
    fi
    log "INFO" "Compose файл найден: $COMPOSE_FILE"
}

# Функция запуска приложения
start_app() {
    log "INFO" "Запускаю $APP_NAME..."
    docker compose -f "$COMPOSE_FILE" up -d
    log "INFO" "$APP_NAME запущен"
}

# Функция остановки приложения
stop_app() {
    log "INFO" "Останавливаю $APP_NAME..."
    docker compose -f "$COMPOSE_FILE" down
    log "INFO" "$APP_NAME остановлен"
}

# Функция статуса
status_app() {
    log "INFO" "Статус $APP_NAME:"
    docker compose -f "$COMPOSE_FILE" ps
}

# Функция логов
logs_app() {
    log "INFO" "Логи $APP_NAME (последние 50 строк):"
    docker compose -f "$COMPOSE_FILE" logs --tail 50
}

# Функция healthcheck
health_check() {
    log "INFO" "Проверяю доступность приложения..."

    # Попытки подключиться — 5 раз с паузой 3 секунды
    local attempts=5
    local count=0

    while [[ $count -lt $attempts ]]; do
        if curl -s http://localhost:80/live > /dev/null; then
            log "INFO" "✅ Приложение отвечает!"
            return 0    # выйти из функции успешно
        fi
        count=$((count + 1))
        log "INFO" "Попытка $count/$attempts — жду 3 секунды..."
        sleep 3
    done

    log "ERROR" "❌ Приложение не отвечает после $attempts попыток!"
    return 1    # выйти из функции с ошибкой
}

# =============================================
# ГЛАВНАЯ ЛОГИКА — обработка аргументов
# =============================================

# $1 — первый аргумент скрипта
# Если аргумент не передан — показать справку
if [[ $# -eq 0 ]]; then
    echo "Использование: $0 [start|stop|restart|status|logs]"
    echo ""
    echo "  start   — запустить приложение"
    echo "  stop    — остановить приложение"
    echo "  restart — перезапустить приложение"
    echo "  status  — показать статус контейнеров"
    echo "  logs    — показать логи"
    exit 0
fi

# case — как switch в других языках
# Выбирает действие в зависимости от аргумента
case "$1" in
    start)
        check_docker
        check_compose_file
        start_app
        health_check
        ;;
    stop)
        check_docker
        check_compose_file
        stop_app
        ;;
    restart)
        check_docker
        check_compose_file
        stop_app
        sleep 2
        start_app
        health_check
        ;;
    status)
        check_docker
        check_compose_file
        status_app
        ;;
    logs)
        check_docker
        check_compose_file
        logs_app
        ;;
    *)
        # * — любой другой аргумент
        echo "Неизвестная команда: $1"
        echo "Используйте: start | stop | restart | status | logs"
        exit 1
        ;;
esac
