#!/bin/bash
set -euo pipefail

# =============================================
# Мониторинг всех разделов диска
# =============================================

THRESHOLD=80
PROBLEMS=0

echo "======================================="
echo "  Мониторинг всех разделов"
echo "  Дата: $(date +"%d.%m.%Y %H:%M:%S")"
echo "======================================="

df -h | tail -n +2 | while read -r line; do

    PARTITION=$(echo "$line" | awk '{print $1}')
    SIZE=$(echo "$line" | awk '{print $2}')
    USAGE=$(echo "$line" | awk '{print $5}' | tr -d '%')
    MOUNT=$(echo "$line" | awk '{print $6}')

    # Пропустить виртуальные файловые системы
    if [[ "$PARTITION" == tmpfs* ]] || [[ "$PARTITION" == devtmpfs* ]]; then
        continue
    fi

    # Проверить заполненность
    if [[ $USAGE -ge $THRESHOLD ]]; then
        echo "  ❌ $MOUNT ($PARTITION) — $USAGE% КРИТИЧНО!"
        PROBLEMS=$((PROBLEMS + 1))
    elif [[ $USAGE -ge 60 ]]; then
        echo "  ⚠️  $MOUNT ($PARTITION) — $USAGE% Предупреждение"
    else
        echo "  ✅ $MOUNT ($PARTITION) — $USAGE% Норма"
    fi

done

echo "======================================="
