# User Documentation — Inception Project

This document explains how to use the deployed stack: what services it provides, how to start/stop it, how to access the website and bonus applications (Adminer), where credentials live, and how to verify everything is running correctly.

---

## 1. What services this stack provides

This project runs a full WordPress website behind an HTTPS reverse proxy, backed by a dedicated database, with Adminer database administration — all isolated in separate Docker containers.

| Service | Role |
|---|---|
| **NGINX** | The single primary entry point to the web stack. Serves the site over HTTPS and forwards dynamic requests to WordPress and Adminer. |
| **WordPress (PHP-FPM)** | Runs the actual website — pages, posts, admin panel. |
| **MariaDB** | The database storing all site content (posts, users, settings). |
| **Adminer** | Web-based database management interface for exploring and managing MariaDB tables. |

---

## 2. Starting and stopping the project

From the root of the repository:

**Start the stack:**
```bash
make
```
or, if not using the Makefile:
```bash
docker compose -f srcs/docker-compose.yml up -d
```

**Stop the stack** (containers are removed, your data is kept):
```bash
make down
```
or:
```bash
docker compose -f srcs/docker-compose.yml down
```

> Data (your posts, users, uploaded files, database content) is stored in persistent volumes and survives stopping/restarting the stack. It is only erased if you explicitly remove the volumes (see the Developer Documentation).

---

## 3. Accessing the website and administration panel

**Main Website:**
```
https://hoel-mos.42.fr
```

**WordPress Administration Panel:**
```
https://hoel-mos.42.fr/wp-admin
```
Log in using the WordPress admin credentials described below.

**Adminer Database Management Panel:**
```
https://hoel-mos.42.fr/adminer
```
- **System:** `MySQL` / `MariaDB`
- **Server:** `mariadb`
- **Username:** `wp_user` (or `root`)
- **Password:** found in `secrets/db_password.txt` (or `secrets/db_root_password.txt`)
- **Database:** `wordpress`

---

## 4. Locating and managing credentials

All sensitive credentials (passwords) are kept out of the codebase and stored as **Docker Secrets** — plain text files that are only readable by the containers that need them, never committed to version control.

**Where to find them:**
```
secrets/
├── db_password.txt          # WordPress database user password
├── db_root_password.txt     # MariaDB root password
├── wp_admin_password.txt    # WordPress administrator password
└── wp_user_password.txt     # WordPress regular (author) user password
```

**Accounts available:**

| Account | Where used | Password file |
|---|---|---|
| WordPress admin | `/wp-admin` login | `wp_admin_password.txt` |
| WordPress author | `/wp-admin` login (limited privileges) | `wp_user_password.txt` |
| Database root | Direct MariaDB or Adminer login | `db_root_password.txt` |
| Database app user | WordPress internal & Adminer login | `db_password.txt` |

**Never commit the `secrets/` directory to a public repository.**

---

## 5. Checking that services are running correctly

**1. Check all containers are up:**
```bash
docker compose -f srcs/docker-compose.yml ps
```
All four services (`mariadb`, `wordpress`, `nginx`, `adminer`) should show a status of `Up`, not `Restarting` or `Exited`.

**2. Check the website loads:**
Open `https://hoel-mos.42.fr` in a browser — the homepage should load without connection errors.

**3. Check Adminer:**
- Open `https://hoel-mos.42.fr/adminer` and verify the Adminer login form loads.

**4. If something looks wrong, check the logs:**
```bash
docker compose -f srcs/docker-compose.yml logs
```

---

## Summary

| Task | Command / Location |
|---|---|
| Start the stack | `make` |
| Stop the stack | `make down` |
| Visit the site | `https://hoel-mos.42.fr` |
| Visit WP Admin | `https://hoel-mos.42.fr/wp-admin` |
| Visit Adminer DB Manager | `https://hoel-mos.42.fr/adminer` |
| Find credentials | `secrets/` |
| Check container status | `docker compose ps` |
| Check logs | `docker compose logs [service]` |
