# Setting up proxy on production server
1. Clone the repository
2. create `certs` folder in the root directory
3. paste the `cert.crt` (certificate) and `cert.key` (private key) in the `certs` folder
4. run `npm run deploy`

`scripts/setup.sh` asks for the `.env` values on the first run and writes the file itself (see
`.env.example` for what each one means), creates the `NETWORK_NAME` docker network if it is
missing, and builds `tls.yml` from the certificates in `certs`.

If `certs` is empty it asks whether to continue: answering yes starts Traefik with its own
self-signed certificate, which only makes sense when TLS is terminated upstream (a
Cloudflare proxy, for instance). Otherwise it stops, since an empty `certs` folder is
usually just a forgotten copy.

# Dashboard
The dashboard is served over HTTPS on `DASHBOARD_HOST` and protected by BasicAuth.
Port 8080 is not published and the API is never exposed unauthenticated.

Set the login in `.env`:
```sh
DASHBOARD_HOST=traefik.example.com
DASHBOARD_USER=admin
DASHBOARD_PASSWORD=your-password
```
`scripts/setup.sh` bcrypt-hashes the password before passing it to Traefik (Traefik rejects
plaintext passwords), so `npm run deploy` is all you need to run after editing `.env`.
Changing the password means re-running `npm run deploy`.

`DASHBOARD_HOST` must be covered by one of the certificates in `certs`.

# Stop the proxy
1. run `npm run stop` to stop the proxy

# In case have multiple domains
1. paste the `<domain>.crt` and `<domain>.key` in the `certs` folder (both files must share the same name)
2. run `npm run deploy`

`scripts/setup.sh` scans `certs/` and regenerates `tls.yml` from what it finds, so certificates are
never listed by hand. `tls.yml` is gitignored — each server has its own set of certificates
and updating them must not show up as a change in the repo.

The certificate served to clients whose SNI matches nothing is `cert.crt` if it exists,
otherwise the first pair alphabetically.

## Example of `label` of docker-compose.yml
The `http` entrypoint already redirects everything to `https`, so a proxied service only
needs an `https` router:
```yml
    labels:
        - "traefik.enable=true"
        - "traefik.docker.network=default"
        - "traefik.http.routers.app.entrypoints=https"
        - "traefik.http.routers.app.rule=Host(`example.com`) || Host(`www.example.com`)"
        - "traefik.http.routers.app.tls=true"
        - "traefik.http.routers.app.priority=100"
        - "traefik.http.services.app.loadbalancer.server.port=1234"
```

# Logs
Access logs are written to one file per day, in the `TZ` timezone from `.env`:
```
logs/access/2026-07-14.log
logs/access/current.log   -> hard link to today's file
```
The `log-rotator` service links a fresh file at each date change and signals Traefik to
reopen it, so no restart is needed. Files older than `LOG_RETENTION_DAYS` are deleted.
Timestamps inside the log follow `TZ` as well, so they agree with the file they are in.

Traefik's own (non-access) log stays on stdout, rotated by Docker (3 x 10MB):
```sh
docker logs -f proxy
```