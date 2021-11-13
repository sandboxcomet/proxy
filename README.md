# Deploy Proxy #
Container-Based Deployment - Reverse Proxy

- - -

# TL;DR #


```sh
git clone https://bitbucket.org/maqe/deploy-proxy.git /var/www/proxy && cd /var/www/proxy
sudo bash setup.sh nginx-proxy # OR sudo bash setup.sh traefik (config needed before use Traefik)
```

- - -

### Notes ###
* Right now there are two types of reverse proxy, simple nginx-proxy or Traefik for dynamic / wildcards Let's Encrypt supported for multisite / staging
* Simple Nginx Proxy
    * Every requests would pass through reverse proxy, it would be different from direct access with project Docker containers, feel free to discuss if something failed in between (eg. file upload issues) 
* Traefik
    * Config in this repository is ready for our staging instance (qa.maqe.com, uat.maqe.com)
    * You can edit Traefik AWS access key in `docker-compose.yml` (omitted if you didn't use AWS Route53) and `traefik/traefik.toml` when you need using for setup other than our staging
    * Traefik would expose port 8080 for Web UI, it should allow access only from developer machines 
* Let's Encrypt automate tasks would take some time (5-10 minutes), all projects using port 80 would be redirected to HTTPS automatically when it done

### How do I get set up? ###
* Git clone using deploy user: `git clone https://bitbucket.org/maqe/deploy-proxy.git /var/www/proxy && cd /var/www/proxy`
* Deploy Docker Compose as current user: `bash setup.sh nginx-proxy` or `sh bash setup.sh traefik`