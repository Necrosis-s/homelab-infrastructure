## Домашний сервер на Linux Ubuntu Server 
### О проекте
Развернула и настроила автономный домашний сервер на базе Ubuntu Server на ноутбуке для практики системного администрирования, безопасного удаленного доступа и запуска личных сервисов в контейнерах. Вместо аренды облака использовала локальное железо с настройкой круглосуточной работы с закрытой крышкой (systemd-logind).

### Структура репозитория
* `nextcloud/` - [docker-compose.yml](./nextcloud/docker-compose.yml) и `.env.example` для развертывания облака и PostgreSQL.
* `wireguard/` - [docker-compose.yml](./wireguard/docker-compose.yml) и `.env.example` для VPN-сервера `wg-easy`.
* `security/` - [ufw_rules.txt](./security/ufw_rules.txt) с правилами фаервола для интерфейса `tailscale0`.
* `scripts/` - [check_internet.sh](./scripts/check_internet.sh) bash-скрипт мониторинга доступности сети и автоматического перезапуска `NetworkManager`.
* `nginx/` - [nextcloud.conf](./nginx/nextcloud.conf) с конфигурацией reverse proxy и SSL/TLS для `Nextcloud`.

### Используемые технологии и навыки
* ОС и администрирование: Ubuntu Server, работа в CLI, управление правами доступа и пользователями, настройка systemd-служб и работы ноутбука с закрытой крышкой (`systemd-logind`).
* Сеть и удаленный доступ: Tailscale, WireGuard, SSH (ключи ed25519, проброс портов).
* Безопасность: UFW, Fail2ban.
* Контейнеризация и БД: Docker, Docker Compose, постоянные тома, Nextcloud, PostgreSQL (`postgres:15-alpine`).
* Веб-сервер и проксирование: Nginx (Reverse Proxy, SSL/TLS, редирект HTTP -> HTTPS).

### Что реализовано:
### 1. Сетевой доступ и туннелирование
*	Подключила сервер и удаленные устройства в единую сеть через Tailscale, не меняя настройки домашнего роутера.
*	Дополнительно подняла [WireGuard (wg-easy)](./wireguard/docker-compose.yml) в Docker для подключения клиентов.
*	Настроила вход по SSH-ключам ed25519, отключила вход по паролю в sshd_config, вынесла параметры подключения в ~/.ssh/config для быстрого входа по ssh homelab и настроила проброс порта через LocalForward.
```ssh-config
Host homelab
    HostName 100.x.x.x
    User user
    Port 22
    IdentityFile ~/.ssh/id_ed25519
    LocalForward 9000 127.0.0.1:8080   
```

### 2. Защита сервера
*	Закрыла входящий трафик по умолчанию в [UFW](./security/ufw_rules.txt) и разрешила доступ к SSH и нужным портам только через интерфейс tailscale0.
*	Включила Fail2ban для автоматической блокировки IP-адресов при неудачных попытках авторизации.

### 3. Личное облако Nextcloud + PostgreSQL в Docker
*   Собрала связку из контейнеров nextcloud и db (postgres:15-alpine) в [docker-compose.yml](./nextcloud/docker-compose.yml) с подключением по внутреннему имени сервиса db и сохранением данных в томах db_data и nextcloud_data.

### 4. Мониторинг сети
*   Написала Bash-скрипт мониторинга сетевой доступности [check_internet.sh](./scripts/check_internet.sh) для автоматического перезапуска NetworkManager при потере связи и логирования сбоев.

### 5. Обратный прокси Nginx и HTTPS
* Настроила [Nginx](./nginx/nextcloud.conf) в качестве reverse proxy перед контейнером Nextcloud с пробросом заголовков (`Host`, `X-Real-IP`, `X-Forwarded-For`, `X-Forwarded-Proto`).
* Выпустила доверенный TLS-сертификат Let's Encrypt через `tailscale cert`, настроила принудительный редирект с порта 80 на 443 и закрыла доступ к HTTPS только внутри интерфейса `tailscale0`.

### Что дальше развиваю в проекте
Планирую настроить регулярные бэкапы, а также продолжать практику с SQL и диагностикой в Linux.
