#!/bin/bash

cd $1
if [ $1 == "traefik" ]; then
    touch traefik/acme.json
    chmod 600 traefik/acme.json
fi

CURRENT_UID=$(id -u):$(id -g) docker-compose up -d --build --remove-orphans