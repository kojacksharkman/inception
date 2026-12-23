# Inception

My solo 42 infrastructure project. Four containers run a WordPress site and its database tools. I wrote the Dockerfiles, connected the services over a private bridge and configured storage so the site survives a rebuild.

```mermaid
flowchart LR
    Browser -->|HTTPS 443| NGINX
    NGINX -->|FastCGI 9000| WP[WordPress / PHP-FPM]
    NGINX -->|/adminer on port 8080| Adminer
    WP -->|SQL| MariaDB
    Adminer -->|SQL| MariaDB
    MariaDB --- DB[(Database files)]
    WP --- Files[(Site files)]
    NGINX --- Files
```

Only NGINX publishes a host port. This is a local lab with a self-signed certificate. Keep the administration interface off the public internet.

## Storage

The default is `$HOME/data` on the Docker host. To choose another absolute path, run `export DATA_DIR=/absolute/path` before using Make or Compose. For an existing installation, point this at your original data directory. Docker keeps the old mount paths until you recreate the volume definitions. Back up both directories before migrating.

## 🚀 Getting Started

### 1. Prerequisites

- **Docker Engine** (with `docker compose` v2 plugin)
- **Make** utility
- Linux operating system or VM environment
- Domain mapping in `/etc/hosts`:
  ```bash
  127.0.0.1   hoel-mos.42.fr
  ```

### 2. Configuration Setup

1. **Environment Variables (`srcs/.env`):**
   Copy `srcs/.env.example` to `srcs/.env`. Review non-sensitive parameters in `srcs/.env`:
   ```env
   DOMAIN_NAME=hoel-mos.42.fr
   MYSQL_DATABASE=wordpress
   MYSQL_USER=wp_user
   WP_TITLE=My Inception Site
   WP_ADMIN_USER=admin
   WP_ADMIN_EMAIL=admin@example.com
   WP_USER=author1
   WP_EMAIL=author1@example.com
   ```

2. **Docker Secrets (`secrets/*.txt`):**
   Ensure password secrets exist in `secrets/` (create if necessary):
   - `secrets/db_password.txt` — Password for WordPress MySQL user
   - `secrets/db_root_password.txt` — Password for MariaDB root user
   - `secrets/wp_admin_password.txt` — Password for WordPress admin user
   - `secrets/wp_user_password.txt` — Password for regular WordPress user

---

## ⚙️ Building & Running

### Using the `Makefile` (Recommended)

| Command | Action |
| :--- | :--- |
| `make` / `make up` | Prepares volume directories, builds Docker images, and launches containers in detached mode. |
| `make build` | Builds or rebuilds images defined in `docker-compose.yml`. |
| `make down` | Stops and removes containers and networks (**retains persistent volume data**). |
| `make clean` | Stops containers and removes built Docker images. |
| `make fclean` | Also removes Docker volume definitions. Files stay on the host. |
| `make re` | Clean rebuild (`fclean`) followed by a complete rebuild (`make`). |

### Direct Docker Compose Commands

```bash
# Launch the stack
make prepare
docker compose -f srcs/docker-compose.yml up -d --build

# Inspect running services
docker compose -f srcs/docker-compose.yml ps

# View live service logs
docker compose -f srcs/docker-compose.yml logs -f [service_name]

# Stop the stack
docker compose -f srcs/docker-compose.yml down
```

---

## 🌐 Accessing the Applications

Once launched (`make`):

- **Main Website:** [https://hoel-mos.42.fr](https://hoel-mos.42.fr)
- **WordPress Admin Panel:** [https://hoel-mos.42.fr/wp-admin](https://hoel-mos.42.fr/wp-admin)
- **Adminer Database Manager:** [https://hoel-mos.42.fr/adminer](https://hoel-mos.42.fr/adminer)
  - *Server:* `mariadb` | *Username:* `wp_user` (or `root`) | *Database:* `wordpress`

> 💡 **Note:** Since NGINX uses a self-signed SSL certificate, your browser will display a security warning on first visit. You can safely bypass this warning during local development.

---

## 📖 Additional Documentation

For more in-depth operational and architectural details, check out the specialized guides:

- 📘 **[USER_DOC.md](USER_DOC.md)** — Guide for starting, stopping, credentials location, and status verification.
- 🛠️ **[DEV_DOC.md](DEV_DOC.md)** — Technical deep-dive on container initialization, entrypoint logic, volume management, and debugging workflows.

---

## 🛡️ License & Compliance

This repository was created as part of the **42 School** curriculum. Built according to strict containerization guidelines, avoiding pre-built DockerHub stack images in favor of custom Dockerfiles.
