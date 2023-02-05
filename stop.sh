#!/bin/bash

if [ $1 ];
then
	provider=${1}
else
	provider="traefik"
fi

cd $provider

if [ $provider == "traefik" ]; then
    chmod 777 traefik/acme.json
fi

CURRENT_UID=$(id -u):$(id -g) docker-compose down --rmi all -v --remove-orphans