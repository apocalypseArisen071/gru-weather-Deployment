#!/bin/bash

set -e

LOG_FILE="data/forecasts/forecast.log"

mkdir -p data/forecasts
touch "$LOG_FILE"

{
    echo ""
    echo "========================================"
    echo "Дата запуска: $(date '+%d.%m.%Y %H:%M:%S')"
    echo "========================================"

    echo "=== 1. Загрузка данных ==="
    python -m scripts.download

    echo "=== 2. Подготовка признаков ==="
    python -m src.features

    echo "=== 3. Обучение модели ==="
    python -m src.train

    echo "=== 4. Прогнозирование ==="
    python -m scripts.forecast

    echo "=== Работа приложения завершена ==="

} >> "$LOG_FILE" 2>&1

echo "Прогноз завершен."
echo "Результаты вычислений записаны в файл: $LOG_FILE"
