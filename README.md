# Automated Server Health Monitoring & Alerting System

[![CI Pipeline - Health Monitor](https://github.com/nohelislam/server-health-monitor/actions/workflows/ci.yml/badge.svg)](https://github.com/nohelislam/server-health-monitor/actions/workflows/ci.yml)

A lightweight, production-ready Linux server health monitoring and alerting solution built with **Bash**, **Docker**, **Ansible**, and **GitHub Actions**. It tracks CPU, RAM, Disk usage, and critical system services, sending real-time alerts to **Discord** via Webhooks while keeping credentials isolated outside version control.

---

## Key Features

- **Resource & Service Monitoring:** Tracks CPU, Memory, Root (`/`) Disk utilization against configurable thresholds (default `80%`), and verifies `cron` service health via `systemctl`.
- **Real-Time Discord Alerting:** Sends formatted webhook alerts immediately when any threshold is breached or a monitored service goes down.
- **Container-Ready:** Packaged in a lightweight `ubuntu:22.04` Docker image with runtime secret injection (`--env-file`) and graceful handling when `systemd` is unavailable.
- **Idempotent Ansible Deployment:** Automates dependency installation, directory provisioning (`/opt/health-monitor`), secure file permissions (`0600` for `.env`), and Cron scheduling.
- **Automated CI Pipeline:** Validates every push and pull request to `main` using **ShellCheck**, Docker build verification, and Ansible syntax checks.

---

## Architecture

```text
+-----------------------+       Push / PR        +-----------------------------+
|   Developer Machine   | ---------------------> |     GitHub Actions (CI)     |
|  (Git / Ubuntu VM)    |                        | - ShellCheck (Bash Linting) |
+-----------+-----------+                        | - Docker Image Build Test   |
            |                                    | - Ansible Syntax Check      |
            | Ansible Playbook / Docker          +-----------------------------+
            v
+---------------------------------------+
|         Target Linux Server           |
|  /opt/health-monitor/                 |
|  ├── health_monitor.sh (Cron: */5)    | -----> Local Logs (monitor.log)
|  └── .env (0600 - Webhook Secret)     |
+-------------------+-------------------+
                    | Threshold Breached / Service Down
                    v
         +---------------------+
         |   Discord Webhook   |
         |   (#server-alerts)  |
         +---------------------+
```

---

## Repository Structure

```text
server-health-monitor/
├── .github/
│   └── workflows/
│       └── ci.yml           # GitHub Actions CI pipeline
├── .gitignore               # Excludes .env and monitor.log from Git
├── Dockerfile               # Container definition for health_monitor.sh
├── deploy_monitor.yml       # Ansible playbook for automated deployment
├── health_monitor.sh        # Core Bash monitoring & alerting script
├── inventory.ini            # Ansible target host inventory
└── README.md                # Project documentation
```

---

## Prerequisites

- **Linux (Ubuntu/Debian)** with `curl`, `bc`, and `cron`
- **Discord Webhook URL** from your target alert channel
- **Docker** (optional, for containerized execution)
- **Ansible** (optional, for automated deployment)

---

## Configuration

Create a `.env` file in the project root with your Discord Webhook URL. Avoid wrapping the URL in quotes so it works cleanly in both Bash and Docker `--env-file`:

```env
DISCORD_WEBHOOK_URL=[https://discord.com/api/webhooks/YOUR_WEBHOOK_ID/YOUR_WEBHOOK_TOKEN](https://discord.com/api/webhooks/YOUR_WEBHOOK_ID/YOUR_WEBHOOK_TOKEN)
```

> **Security Note:** `.env` is listed in `.gitignore` and must never be committed to version control.

---

## Usage & Deployment

### Option 1: Run Locally (Bash & Cron)

1. Make the script executable and run a manual check:
   ```bash
   chmod +x health_monitor.sh
   ./health_monitor.sh
   ```
2. Schedule it via `crontab -e` to run every 5 minutes:
   ```cron
   */5 * * * * /path/to/server-health-monitor/health_monitor.sh >> /path/to/server-health-monitor/monitor.log 2>&1
   ```

### Option 2: Run with Docker

1. Build the Docker image:
   ```bash
   docker build -t health-monitor:v1 .
   ```
2. Run the container with your `.env` file:
   ```bash
   docker run --rm --env-file .env health-monitor:v1
   ```

### Option 3: Automated Deployment with Ansible

Deploy the script, `.env` file, dependencies, and 5-minute Cron job to `/opt/health-monitor` automatically:

```bash
ansible-playbook -i inventory.ini deploy_monitor.yml -K
```

---

## CI/CD Pipeline

The GitHub Actions workflow (`.github/workflows/ci.yml`) runs automatically on every `push` and `pull_request` targeting `main`:

1. **ShellCheck:** Lints `health_monitor.sh` for Bash best practices and syntax issues.
2. **Docker Build:** Confirms the `Dockerfile` builds cleanly without errors.
3. **Ansible Syntax Check:** Validates `deploy_monitor.yml` against `inventory.ini`.
