cd ..
CURRENT_UID=$(id -u):$(id -g) docker compose up -d --build --remove-orphans