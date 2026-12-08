#!/bin/bash

# Resolve script directory and load environment variables (required for Cron)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/.env"

# Configuration
HOSTNAME=$(hostname)
CPU_THRESHOLD=80
RAM_THRESHOLD=80
DISK_THRESHOLD=80
SERVICE_NAME="cron"

# Function to send alerts to Discord
send_alert() {
    local message="$1"
    curl -s -H "Content-Type: application/json" \
         -X POST \
         -d "{\"content\": \"🚨 **ALERT on $HOSTNAME:** $message\"}" \
         "$DISCORD_WEBHOOK_URL" > /dev/null
    echo "[$(date)] ALERT SENT: $message"
}

# 1. Check CPU Usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d. -f1)
if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    send_alert "High CPU usage detected: **${CPU_USAGE}%** (Threshold: ${CPU_THRESHOLD}%)"
fi

# 2. Check RAM Usage
RAM_USAGE=$(free | awk '/Mem/{printf("%.0f"), $3/$2*100}')
if [ "$RAM_USAGE" -gt "$RAM_THRESHOLD" ]; then
    send_alert "High RAM usage detected: **${RAM_USAGE}%** (Threshold: ${RAM_THRESHOLD}%)"
fi

# 3. Check Disk Usage (Root '/')
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | sed 's/%//')
if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    send_alert "High Disk usage on /: **${DISK_USAGE}%** (Threshold: ${DISK_THRESHOLD}%)"
fi

# 4. Check Service Status
if ! systemctl is-active --quiet "$SERVICE_NAME"; then
    send_alert "Service **$SERVICE_NAME** is DOWN!"
fi

echo "[$(date)] Check completed. CPU: ${CPU_USAGE}%, RAM: ${RAM_USAGE}%, Disk: ${DISK_USAGE}%"
