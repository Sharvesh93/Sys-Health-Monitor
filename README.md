# Linux System Health Monitor

A lightweight Bash script that monitors CPU, RAM, and disk usage on Linux. Sends desktop notifications when usage crosses defined thresholds and logs all alerts to a file. Designed to run automatically via cron every 5 minutes.

---

## What it does

- Monitors **CPU usage** — alerts if usage exceeds 80%
- Monitors **RAM usage** — alerts if usage exceeds 80%
- Monitors **Disk usage** — alerts if root partition (`/`) exceeds 85%
- Sends a **desktop notification** for each alert using `notify-send`
- Writes every alert and a periodic stats summary to a **single log file**

---

## Project structure

```
system-monitor/
├── monitor.sh       # Main monitoring script
├── README.md        # This file
└── .gitignore       # Excludes log files from git
```

---

## Requirements

| Tool | Purpose | Install (Arch) |
|------|---------|----------------|
| `bash` | Script runtime | Pre-installed |
| `top` | CPU usage reading | Pre-installed |
| `free` | RAM usage reading | Pre-installed |
| `df` | Disk usage reading | Pre-installed |
| `notify-send` | Desktop notifications | `sudo pacman -S libnotify` |

---

## Setup

**1. Clone the repository**
```bash
git clone https://github.com/Sharvesh93/system-monitor.git
cd system-monitor
```

**2. Make the script executable**
```bash
chmod +x monitor.sh
```

**3. Run it manually to test**
```bash
./monitor.sh
```

Check the log file to confirm it ran:
```bash
cat ~/system_monitor.log
```

You should see a line like:
```
2025-06-01 14:23:01 - INFO  - Stats: CPU=12% | RAM=45% | Disk=38%
```

**4. Schedule with cron (runs every 5 minutes)**
```bash
crontab -e
```

Add this line — replace `/home/yourusername` with your actual home path:
```
*/5 * * * * /home/yourusername/system-monitor/monitor.sh
```

Verify cron picked it up:
```bash
crontab -l
```

---

## Customising thresholds

Edit the threshold values at the top of `monitor.sh`:

```bash
CPU_THRESHOLD=80    # Alert if CPU exceeds 80%
RAM_THRESHOLD=80    # Alert if RAM exceeds 80%
DISK_THRESHOLD=85   # Alert if disk exceeds 85%
```

---

## Sample log output

```
2025-06-01 14:23:01 - INFO  - Stats: CPU=12% | RAM=45% | Disk=38%
2025-06-01 14:28:01 - INFO  - Stats: CPU=23% | RAM=46% | Disk=38%
2025-06-01 14:33:01 - ALERT - CPU Usage: 87% (threshold: 80%)
2025-06-01 14:33:01 - INFO  - Stats: CPU=87% | RAM=52% | Disk=38%
```

View live log:
```bash
tail -f ~/system_monitor.log
```

---

## How it works

```
cron (every 5 min)
      │
      ▼
 monitor.sh
      │
      ├── Read CPU  → top -bn1 | awk
      ├── Read RAM  → free -m | awk
      └── Read Disk → df / | awk
            │
            ├── Above threshold? → notify-send + log ALERT
            └── Always           → log INFO summary
```

---

## Skills demonstrated

- Bash scripting — variables, conditionals, arithmetic
- Linux system commands — `top`, `free`, `df`, `awk`, `grep`
- Task scheduling — cron jobs
- Logging — append-only log files with timestamps
- Desktop notifications — `notify-send` via DBus

---

## Author

**Sharvesh R V** — [github.com/Sharvesh93](https://github.com/Sharvesh93) · [linkedin.com/in/sharvesh-r-v-sp0506](https://linkedin.com/in/sharvesh-r-v-sp0506)
