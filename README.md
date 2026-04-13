# MyApp Service Templates (systemd & init.d)

## 1. Introduction

This repository provides reusable templates for running web applications (Node/React + Python) as services on Linux systems.

It supports two approaches:

### 🔹 `systemd/` (modern systems)
- Designed for modern Linux distributions (Ubuntu, Debian, RHEL, etc.)
- Uses native `systemd` service units
- Recommended for production and enterprise environments
- Supports process supervision, restart policies, logging via `journald`, etc.

### 🔹 `init.d/` (legacy / embedded systems)
- Compatible with SysV init systems
- Still useful in environments like OpenWrt or older Linux systems
- Provides a portable fallback when `systemd` is not available

---

## 2. Scripts Configuration

The repository provides flexible script templates to support different deployment architectures.

### 🔸 Option A — Single start/stop scripts

```bash
scripts/start.sh
scripts/stop.sh
```

Backend and frontend processes are started from a single script:
- Suitable for simple deployments or development environments
- Used with systemd/myapp.service and init.d/myapp

### 🔸 Option B — Separate backend and frontend scripts

```bash
scripts/backend-start.sh
scripts/backend-stop.sh
scripts/frontend-start.sh
scripts/frontend-stop.sh
```

Backend and frontend are run as independent services.
- Recommended approach for production environments
- Used with systemd/myapp-backend.service and systemd/myapp-frontend.service

Advantages:

- Independent restart
- Better observability
- Cleaner logs
- Easier debugging

### 🔸 Option C — Backend only (nginx serving frontend)

In production, React applications are typically built and served as static files via nginx.

```bash
npm run build
```

No frontend service is required
nginx serves static files from build/ or dist/
Only backend runs as a service

Recommended setup:

- Backend → systemd
- Frontend → static build + nginx
- Reverse proxy → /api → backend

## 3. Installation for systemd

### 3.1 Copy files


```bash
npm run build
```

### 3.2 Create application user
```bash
sudo systemctl start myapp
```

### 3.3 Install services & reload systemd

```bash
sudo cp systemd/myapp-backend.service /etc/systemd/system/
sudo cp systemd/myapp-frontend.service /etc/systemd/system/
```

```bash
sudo systemctl daemon-reload
```

### 3.5 Enable at boot and start services

```bash
sudo systemctl enable myapp-backend
sudo systemctl enable myapp-frontend
```

```bash
sudo systemctl start myapp-backend
sudo systemctl start myapp-frontend
```


### 3.5 Check status and logs

```bash
sudo systemctl status myapp-backend
sudo systemctl status myapp-frontend
```

```bash
journalctl -u myapp-backend -f
journalctl -u myapp-frontend -f
```