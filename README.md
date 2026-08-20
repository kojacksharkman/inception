# 🐳 Inception — Dockerized Infrastructure Stack

> A fully containerized microservices infrastructure hosting a secure **WordPress** web application backed by **MariaDB**, database administration via **Adminer**, and reverse-proxied through **NGINX with SSL/TLS**, built according to the 42 School System Administration specifications.

---

## 📌 Overview

**Inception** is a System Administration & DevOps project aimed at setting up a complete, production-grade web infrastructure using **Docker** and **Docker Compose**. Each service runs in its own custom container built from dedicated Dockerfiles, communicating over an isolated virtual network with persistent volume storage.

### Core & Bonus Stack Components

| Service | Image | Internal / External Port | Description |
| :--- | :--- | :--- | :--- |
| **NGINX** | `nginx:inception` | `443` (Exposed to Host) | HTTPS Reverse Proxy with TLS v1.3 support. Acts as the single primary entry point. |
| **WordPress** | `wordpress:inception` | `9000` (Internal) | Runs WordPress core via **PHP-FPM** (FastCGI) listening on port 9000. |
| **MariaDB** | `mariadb:inception` | `3306` (Internal) | Relational database storing WordPress tables, users, and content. |
| **Adminer** 🌟 | `adminer:inception` | `8080` (Internal, proxied) | Lightweight web-based database management tool for MariaDB. |

---

## 📐 Architecture & Network Flow

```
                      [ Client / Web Browser ]
                                 │
                                 │ HTTPS (Port 443)
                                 ▼
                      ┌───────────────────────┐
                      │     NGINX Container   │
                      │  (SSL/TLS Encryption) │
                      └──────────┬────────────┘
                                 │
            ┌────────────────────┴────────────────────┐
            │ FastCGI (Port 9000)                     │ HTTP Proxy (Port 8080)
            ▼                                         ▼
 ┌───────────────────────┐                 ┌───────────────────────┐
 │  WordPress Container  │                 │   Adminer Container   │
 │      (PHP-FPM)        │                 │  (Database Manager)   │
 └──────────┬────────────┘                 └───────────┬───────────┘
            │                                          │
            └────────────────────┬─────────────────────┘
                                 │ MySQL Connection (Port 3306)
                                 ▼
                     ┌───────────────────────┐
                     │   MariaDB Container   │
                     │  (Database Storage)   │
                     └───────────┬───────────┘
                                 │
                   ┌─────────────┴─────────────┐
                   │  Persistent Volume Binds  │
                   │  /home/hoel-mos/data/...  │
                   └───────────────────────────┘
```

- **Network Isolation:** All containers communicate via a private bridge network (`inception_network`). Only port **443** (NGINX) is exposed to the host machine.
- **Data Persistence:** Dedicated named volumes maintain database state and WordPress core files across container restarts:
  - `/home/hoel-mos/data/mariadb` ➔ `/var/lib/mysql`
  - `/home/hoel-mos/data/wordpress` ➔ `/var/www/html`
- **Secrets Management:** Passwords and sensitive credentials are isolated using **Docker Secrets** mounted at runtime under `/run/secrets/`.

---

## 📂 Repository Structure

```
.
├── Makefile                     # Automation script for building, starting, and cleaning
├── DEV_DOC.md                   # Detailed Developer & Architecture Documentation
├── USER_DOC.md                  # User & Operations Manual
├── secrets/                     # Plaintext secrets for Docker Secrets (ignored by git)
│   ├── db_password.txt
│   ├── db_root_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs/                        # Infrastructure source files
    ├── .env                     # Non-sensitive environment variables
    ├── docker-compose.yml       # Multi-container orchestration definition
    └── requirements/            # Docker build contexts per service
        ├── Bonus/               # Additional bonus services
        │   └── adminer/         # Adminer Dockerfile & entrypoint
        ├── mariadb/             # MariaDB Dockerfile, entrypoint & configs
        ├── nginx/               # NGINX Dockerfile & TLS configuration
        └── wordpress/           # WordPress Dockerfile, FastCGI & setup scripts
```

---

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
   Verify or customize non-sensitive parameters in `srcs/.env`:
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
| `make fclean` | **Destructive reset:** Removes containers, images, networks, and wipes `/home/hoel-mos/data/*`. |
| `make re` | Full purge (`fclean`) followed by a complete rebuild (`make`). |

### Direct Docker Compose Commands

```bash
# Launch the stack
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
