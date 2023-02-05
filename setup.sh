#!/bin/bash

if [ $1 ];
then
	provider=${1}
else
	provider="traefik"
fi

cd $provider

if [ $provider == "traefik" ]; then
    touch traefik/acme.json
    chmod 600 traefik/acme.json
fi

CURRENT_UID=$(id -u):$(id -g) docker-compose up -d --build --remove-orphans