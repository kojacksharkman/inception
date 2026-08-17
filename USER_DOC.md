# User Documentation — Inception Project

This document explains how to use the deployed stack: what it provides, how to start/stop it, how to access it, where credentials live, and how to verify everything is running correctly.

---

## 1. What services this stack provides

This project runs a full WordPress website behind an HTTPS reverse proxy, backed by a dedicated database — all isolated in separate Docker containers.

| Service | Role |
|---|---|
| **Nginx** | The single entry point to the whole stack. Serves the site over HTTPS and forwards dynamic requests to WordPress. |
| **WordPress (PHP-FPM)** | Runs the actual website — pages, posts, admin panel. |
| **MariaDB** | The database storing all site content (posts, users, settings). |

Nothing else is reachable from outside the machine — MariaDB and WordPress are only accessible internally, through Nginx.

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

> Data (your posts, users, uploaded files) is stored in persistent volumes and survives stopping/restarting the stack. It is only erased if you explicitly remove the volumes (see the Developer Documentation for that).

---

## 3. Accessing the website and the administration panel

**Website:**
```
https://hoel-mos.42.fr
```
> Replace `hoel-mos.42.fr` with your actual configured domain if different. Your browser may warn about the certificate since it's self-signed — this is expected in this project and safe to proceed past.

**Administration panel (WordPress dashboard):**
```
https://hoel-mos.42.fr/wp-admin
```
Log in there with the admin account described below.

---

## 4. Locating and managing credentials

All sensitive credentials (passwords) are kept out of the codebase and stored as **Docker Secrets** — plain text files that are only readable by the containers that need them, never committed to version control.

**Where to find them:**
```
srcs/secrets/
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
| Database root | Direct database administration | `db_root_password.txt` |
| Database app user | Used internally by WordPress (not for manual login) | `db_password.txt` |

**To change a password:** update the relevant secret file, then re-apply it through the database/WordPress tools directly — simply editing the file does **not** retroactively change an already-created account (see the Developer Documentation for the exact procedure).

**Never commit the `secrets/` directory to a public repository.**

---

## 5. Checking that services are running correctly

**1. Check all containers are up:**
```bash
docker compose -f srcs/docker-compose.yml ps
```
All three services (`mariadb`, `wordpress`, `nginx`) should show a status of `Up`, not `Restarting` or `Exited`.

**2. Check the website loads:**
Open `https://hoel-mos.42.fr` in a browser — the homepage should load without connection errors.

**3. Check the admin panel is reachable:**
Open `https://hoel-mos.42.fr/wp-admin` and confirm you can log in with the admin credentials.

**4. If something looks wrong, check the logs:**
```bash
docker compose -f srcs/docker-compose.yml logs
```
Or for a single service:
```bash
docker compose -f srcs/docker-compose.yml logs wordpress
```
Look for lines containing `error` or `fatal` — these usually point directly to the problem (e.g. a failed database connection, a permissions issue).

**5. Quick health check without a browser:**
```bash
curl -Ik https://hoel-mos.42.fr
```
A response starting with `HTTP/2 200` (or a redirect) confirms the site is reachable and responding.

---

## Summary

| Task | Command / Location |
|---|---|
| Start the stack | `make` |
| Stop the stack | `make down` |
| Visit the site | `https://hoel-mos.42.fr` |
| Visit the admin panel | `https://hoel-mos.42.fr/wp-admin` |
| Find credentials | `srcs/secrets/` |
| Check container status | `docker compose ps` |
| Check logs | `docker compose logs [service]` |
