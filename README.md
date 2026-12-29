# 🖊️ gru-weather-Deployment
Производственная практика 14.12-31.12

# 🖊️ Описание проекта
GRU-Weather — прогноз риска обрыва проводов ЛЭП из-за гололёда.
[Код проекта gru-weather](https://github.com/mitsumiza/gru-weather).
Работа выполнялась в команде, моей задачей было создание конфигурации для контейнеризации.  

# 🛠️ Технологический стек развертки
- Docker
- Docker compose
- Lightweight Kubernetes (k3s)

# 🛠️ Описание файлов
- Dockerfile: конфигурация образа Docker
- docker-compose.yaml: конфигурация для запуска контейнера с помощью Docker Compose
- run_pipeline.sh: bash-скрипт, запускающий все этапы работы gru-weather в правильной последовательности
- k3s-job.yaml: манифест Kubernetes
- cronjob.yaml: манифест Kubernetes для создания CronJob, обеспечивает автоматический запуск приложения по расписанию

# 🛠️ Контейнеризация и развертка
Docker используется для создания изолированного окружения приложения, включающего Python и необходимые зависимости.
Docker Compose используется для управления конфигурацией и запуском контейнеризированного приложения (может быть использован при масштабировании приложения на несколько контейнеров).
K3s используется для автоматизации выполнения приложения на сервере Ubuntu.

# 🛠️ Автоматизация выполнения (Features)
Для периодического запуска приложения используется Kubernetes CronJob. Расписание выполнения задаётся в k8s/cronjob.yaml с помощью параметра schedule. В данной конфигурации прогноз выполняется каждый день в 8:30. Каждое задание (Job) запускает новый контейнер с приложением, выполняет процесс прогнозирования, записывает вывод в forecast.log и завершает работу.

# 📁 Структура проекта
```
gru-weather/
├── config.yaml
├── requirements.txt
├── README.md
│
├── data/
│   ├── forecasts/
│   │   └── forecast.log
│   ├── raw/
│   └── processed/
│
├── models/
│   └── best.pt
│
├── src/
│   ├── api.py
│   ├── features.py
│   ├── dataset.py
│   ├── model.py
│   └── train.py
│
├── scripts/
│   ├── download.py
│   └── forecast.py
│
├── tests/
│
├── cronjob.yaml
├── Dockerfile
├── docker-compose.yaml
├── .dockerignore
├── .gitignore
├── k3s-job.yaml
└── run_pipeline.sh
```

# 🛠️ Порядок запуска
## Установка Docker
Обновление списка пакетов и установка необходимых зависимостей
```
sudo apt update
sudo apt install -y ca-certificates curl
```
Создание каталога для GPG-ключей
```
sudo install -m 0755 -d /etc/apt/keyrings
```
Загрузка GPG-ключа Docker
```
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
-o /etc/apt/keyrings/docker.asc

sudo chmod a+r /etc/apt/keyrings/docker.asc
```
Добавление репозитория Docker
```
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```
Установка Docker и Docker Compose
```
sudo apt update

sudo apt install -y docker-ce docker-ce-cli containerd.io \
docker-buildx-plugin docker-compose-plugin
```

## Загрузка проекта
```
git clone https://github.com/mitsumiza/gru-weather.git
```
Далее все команды выполняются в корневой папке проекта gru-weather

## Подготовка Python-окружения и его активация
```
sudo apt install -y python3 python3-pip python3-venv
python3 -m venv venv
source venv/bin/activate
```
Для виртуальных машин с небольшим объемом памяти CPU версия PyTorch устанавливается отдельно, из-за чего исходный файл requirements.txt будет переписан
```
grep -v -i '^torch' requirements.txt > requirements-cpu.txt
python -m pip install -r requirements-cpu.txt
```
После этого в текущую директорию помещаются файлы из репозитория

## Сборка Docker-образа
```
sudo docker build -t gru-weather .
```

## Запуск через Docker compose
```
sudo docker compose up --build
```

## Установка Kubernetes
Установка
```
curl -sfL https://get.k3s.io | sh -
```
Развертывание
```
sudo docker save gru-weather:latest | sudo k3s ctr images import -
```
Применение ранее созданного Kubernetes-манифеста k3s-job.yaml
```
sudo k3s kubectl apply -f k3s-job.yaml
```
## Просмотр логов
```
cat data/forecasts/forecast.log
```
