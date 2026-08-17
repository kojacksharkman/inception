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

### 1.2 Repository structure (typical layout)

```
.
├── Makefile
├── secrets/
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
├── srcs/
│   ├── docker-compose.yml
│   ├── .env
│   └── requirements/
│       ├── mariadb/
│       │   ├── Dockerfile
│       │   ├── conf/
│       │   └── tools/docker-entrypoint.sh
│       ├── wordpress/
│       │   ├── Dockerfile
│       │   ├── conf/www.conf
│       │   └── tools/docker-entrypoint.sh
│       └── nginx/
│           ├── Dockerfile
│           └── conf/nginx.conf
└── USER_DOC.md / DEV_DOC.md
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

**`secrets/*.txt`** — sensitive values, mounted via Docker Secrets, never committed to version control (add `secrets/` to `.gitignore`):
```
secrets/db_password.txt
secrets/db_root_password.txt
secrets/wp_admin_password.txt
secrets/wp_user_password.txt
```
Each file should contain a single line with the plaintext password — no quotes, no trailing newline issues.

> These `.txt` files are read at container startup by the entrypoint scripts (`cat /run/secrets/...`) — see each service's `docker-entrypoint.sh` for exactly how they're consumed.

---

## 2. Building and launching the project

### 2.1 Using the Makefile (preferred)

Typical Makefile targets for this kind of project:

| Target | Effect |
|---|---|
| `make` / `make up` | Builds images (if needed) and starts all containers, detached |
| `make down` | Stops and removes containers + network, **keeps volumes** |
| `make clean` | `down` + removes built images |
| `make fclean` | `clean` + removes volumes (destructive — wipes all data) |
| `make re` | `fclean` followed by `make up` — full rebuild from scratch |

```bash
make            # first-time build and start
make re         # nuke everything and rebuild fresh
```

### 2.2 Using Docker Compose directly

```bash
# Build and start, detached
docker compose -f srcs/docker-compose.yml up -d --build

# Stop and remove containers (volumes kept)
docker compose -f srcs/docker-compose.yml down

# Stop and remove containers AND volumes (destructive)
docker compose -f srcs/docker-compose.yml down -v

# Rebuild a single service after editing its Dockerfile/entrypoint
docker compose -f srcs/docker-compose.yml up --build wordpress
```

> Compose caches image layers — a rebuild after a small config change is usually fast, since only the changed layer (and everything after it) is rebuilt.

---

## 3. Managing containers and volumes

### 3.1 Container management

```bash
docker compose ps                          # status of all services
docker compose logs -f <service>           # live logs for one service
docker compose exec <service> bash         # shell into a running container
docker compose restart <service>           # restart without full recreation
docker compose exec mariadb mariadb -u root -p          # open a DB shell
docker compose exec wordpress wp <command> --allow-root  # run WP-CLI commands
```

### 3.2 Volume management

```bash
docker volume ls                           # list all volumes
docker volume inspect srcs_mariadb_data     # inspect a specific volume
docker volume rm srcs_mariadb_data          # remove one volume (destructive)
```

### 3.3 Network management

```bash
docker network ls
docker network inspect srcs_default         # confirm services can resolve each other by name
```

### 3.4 Common debugging flow

1. `docker compose ps` — is everything `Up`?
2. `docker compose logs <service>` — what's the actual error?
3. `docker compose exec <service> bash` — inspect the container's filesystem/permissions directly
4. `docker volume inspect <volume>` — confirm data is persisting where expected
5. Fix the issue, then `docker compose up --build <service>` to apply changes

---

## 4. Where project data is stored and how it persists

### 4.1 Named volumes

| Volume | Mounted at | Contains |
|---|---|---|
| `mariadb_data` | `/var/lib/mysql` (in the `mariadb` container) | All database content — WordPress tables (`wp_posts`, `wp_users`, etc.), MariaDB's own system tables |
| `wordpress_data` | `/var/www/html` (in the `wordpress` container) | WordPress core files, themes, plugins, uploaded media, `wp-config.php` |

Both are declared as **named volumes** in `docker-compose.yml`, managed by Docker independently of any single container's lifecycle.

### 4.2 Why data survives container recreation

Containers are ephemeral — their own filesystem layer is destroyed on removal. Data that must persist is deliberately written into these mounted volumes instead of the container's own layer, so `docker compose down` followed by `docker compose up` (without `-v`) leaves all data intact.

### 4.3 Idempotent initialization

Both the `mariadb` and `wordpress` entrypoint scripts check for existing data before running setup logic, so re-running the container doesn't reinitialize (and doesn't overwrite) existing data:

```bash
# mariadb entrypoint
if [ ! -d "/var/lib/mysql/mysql" ]; then
    # run mariadb-install-db, bootstrap SQL, create users, etc.
fi

# wordpress entrypoint
if [ ! -f "wp-config.php" ]; then
    # wp core download, wp config create, wp core install, etc.
fi
```

On a fresh volume, this block runs and performs first-time setup. On a container restart with an existing volume, it's skipped entirely, and the script proceeds straight to launching the real daemon (`mariadbd`, `php-fpm8.2 -F`).

### 4.4 Verifying persistence manually

```bash
docker compose down
docker compose up -d
docker compose exec wordpress wp post list --allow-root
docker compose exec mariadb mariadb -u root -p wordpress -e "SELECT user_login FROM wp_users;"
```
If your previously created posts/users are still listed, persistence is working correctly.

### 4.5 Fully resetting data (development only)

```bash
docker compose down -v
docker compose up -d --build
```
This deletes both volumes entirely, forcing both entrypoint scripts to run their full first-time initialization again on the next start. **This is destructive and irreversible** — only use it intentionally, during development.
