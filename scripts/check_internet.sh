#!/bin/bash

# Адрес для проверки
TARGET="77.88.8.8"

# Пингуем 3 раза. Если ответа нет, перезапускается сеть
if ! ping -c 3 $TARGET > /dev/null 2>&1; then
    echo "$(date): Интернет упал. Перезапуск NetworkManager..." >> /var/log/net_watchdog.log
    systemctl restart NetworkManager
else
    echo "Интернет работает"
fi
