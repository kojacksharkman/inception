# Developer Documentation — Inception Project

This document describes how to set up, build, run, and manage this project's Docker-based infrastructure from a developer's perspective.

---

## 1. Setting up the environment from scratch

### 1.1 Prerequisites

- Docker Engine (with Docker Compose v2, i.e. the `docker compose` command, not the legacy `docker-compose`)
- Make
- A Linux environment (or a VM, per project constraints)
- A local domain entry pointing at your machine, e.g. in `/etc/hosts`:
  ```
  127.0.0.1   hoel-mos.42.fr
  ```

### 1.2 Repository structure

```
.
├── Makefile
├── DEV_DOC.md / USER_DOC.md / README.md
├── secrets/
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs/
    ├── docker-compose.yml
    ├── .env
    └── requirements/
        ├── Bonus/
        │   └── adminer/
        │       ├── Dockerfile
        │       └── tools/docker-entrypoint.sh
        ├── mariadb/
        │   ├── Dockerfile
        │   ├── conf/50-server.cnf
        │   └── tools/docker-entrypoint.sh
        ├── nginx/
        │   ├── Dockerfile
        │   ├── conf/nginx.conf
        │   └── tools/docker-entrypoint.sh
        └── wordpress/
            ├── Dockerfile
            ├── conf/www.conf
            └── tools/docker-entrypoint.sh
```

### 1.3 Configuration files to set up before first run

**`.env`** (in `srcs/`) — non-sensitive configuration, referenced by `docker-compose.yml`:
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

**`secrets/*.txt`** — sensitive values, mounted via Docker Secrets, never committed to version control (`secrets/` listed in `.gitignore`):
```
secrets/db_password.txt
secrets/db_root_password.txt
secrets/wp_admin_password.txt
secrets/wp_user_password.txt
```
Each file contains a single line with the plaintext password.

---

## 2. Building and launching the project

### 2.1 Using the Makefile (preferred)

| Target | Effect |
|---|---|
| `make` / `make up` | Builds images (if needed) and starts all 4 containers (`mariadb`, `wordpress`, `nginx`, `adminer`), detached |
| `make down` | Stops and removes containers + network, **keeps persistent volumes** |
| `make clean` | `down` + removes built images |
| `make fclean` | `clean` + removes volume definitions but retains host files |
| `make re` | `fclean` followed by `make up` — full rebuild from scratch |

```bash
make            # first-time build and start
make re         # nuke everything and rebuild fresh
```

### 2.2 Using Docker Compose directly

```bash
# Build and start all services, detached
docker compose -f srcs/docker-compose.yml up -d --build

# Stop and remove containers (volumes kept)
docker compose -f srcs/docker-compose.yml down

# Rebuild a single service after editing its Dockerfile/entrypoint
docker compose -f srcs/docker-compose.yml up --build adminer
```

---

## 3. Managing containers and volumes

### 3.1 Container management

```bash
docker compose -f srcs/docker-compose.yml ps                          # status of all services
docker compose -f srcs/docker-compose.yml logs -f <service>           # live logs for one service
docker compose -f srcs/docker-compose.yml exec <service> bash         # shell into a running container
docker compose -f srcs/docker-compose.yml restart <service>           # restart without full recreation
```

### 3.2 Volume management

```bash
docker volume ls                           # list all volumes
docker volume inspect mariadb_data         # inspect MariaDB volume
```

### 3.3 Network management

```bash
docker network ls
docker network inspect inception_network   # confirm services can resolve each other by name
```

---

## 4. Where project data is stored and how it persists

### 4.1 Named volumes

The volumes bind to the wordpress and mariadb directories inside DATA_DIR (default $HOME/data). Run make prepare before using Compose directly.

| Volume | Mounted at | Contains |
|---|---|---|
| `mariadb_data` | `/var/lib/mysql` (in `mariadb`) | All database content (WordPress tables, users, system tables) |
| `wordpress_data` | `/var/www/html` (in `wordpress` and `nginx`) | WordPress core files, themes, plugins, uploads, `wp-config.php` |

---

## 5. Bonus Service Implementation Details

### 5.1 Adminer Service
- **Build Context:** `srcs/requirements/Bonus/adminer`
- **Base Image:** `debian:bookworm` with PHP 8.2 CLI and `mysqli` extension.
- **Entrypoint:** `php -S 0.0.0.0:8080 -t /var/www/adminer`
- **Routing:** Proxied by NGINX under `location /adminer` -> `http://adminer:8080/`.
