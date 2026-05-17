#!/bin/bash
set -euo pipefail
THRESHOLD=80

USAGE=$(df -h / | tail -1 | awk '{print $5}' | tr -d '%')
FREE=$(df -h / | tail -1 | awk '{print $4}')
TOTAL=$(df -h / | tail -1 | awk '{print $2}')

echo "======================================="
echo "  Мониторинг дискового пространства"
echo "======================================="
echo "  Диск:      /"
echo "  Всего:     $TOTAL"
echo "  Свободно:  $FREE"
echo "  Занято:    $USAGE%"
echo "======================================="

if [[ $USAGE -ge $THRESHOLD ]]; then
    echo "  ⚠️  ВНИМАНИЕ! Диск заполнен на $USAGE%"
    echo "  Порог: $THRESHOLD%"
    echo "  Требуется очистка!"
elif [[ $USAGE -ge 60 ]]; then
    echo "  ℹ️  Диск заполнен на $USAGE% — следите за ростом"
else
    echo "  ✅ Диск в норме — занято $USAGE%"
fi

echo "======================================="
