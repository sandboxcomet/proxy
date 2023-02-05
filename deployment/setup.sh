#!/bin/bash

if [ $1 ];
then
	environment=${1}
else
	read -p "What is environment to deploy? " environment
fi

if [ $environment == "production" ]; 
then
	branch="master"
elif [ $environment == "uat" ]; 
then
	branch="uat"
elif [ $environment == "development" ]; 
then
	branch="development"
else
	tput setaf 1
	printf "Environment "\"${environment}"\" is not defined.\n\nDid you mean one of these?\n     production\n     uat\n     development" | boxes -d stone -p a2v1
	tput sgr0
	exit
fi

if [ $2 ];
then
	provider=${2}
else
	provider="traefik"
fi

cd ..
cd $provider

ls

# if [ $provider == "traefik" ]; then
#     touch traefik/acme.json
#     chmod 600 traefik/acme.json
# fi

# cp docker-compose.${environment}.yml docker-compose.yml
# CURRENT_UID=$(id -u):$(id -g) docker-compose up -d --build --remove-orphans