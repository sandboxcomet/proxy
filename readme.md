# Setting up proxy on production server
1. Clone the repository
2. create `certs` folder in the root directory
3. paste the `cert.crt` (certificate) and `cert.key` (private key) in the `certs` folder
4. run `sudo bash deployment/setup.sh` to setup the proxy

# Stop the proxy
1. run `sudo bash deployment/stop.sh`


## Example of `label` of docker-compose.yml
```yml
    labels:
        - "traefik.enable=true"
        - "treakfik.docker.network=default"
        - "traefik.http.routers.app-http.entrypoints=http"
        - "traefik.http.routers.app-http.rule=Host(`example.com`) || Host(`www.example.com`)"
        - "traefik.http.routers.app-http.middlewares=app-https"
        - "traefik.http.middlewares.app-https.redirectscheme.scheme=https"
        - "traefik.http.routers.app.entrypoints=https"
        - "traefik.http.routers.app.rule=Host(`example.com`) || Host(`www.example.com`)"
        - "traefik.http.routers.app.tls=true"
        - "traefik.http.services.app.loadbalancer.server.port=1234"
        - "traefik.http.routers.app-http.priority=100"
        - "traefik.http.routers.app.priority=100"
```