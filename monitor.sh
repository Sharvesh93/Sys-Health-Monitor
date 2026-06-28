
set -euo pipefail

# ---------------------- Environment ------------------------

export DISPLAY="${DISPLAY:-:0}"
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"

# ---------------------- Constants --------------------------

readonly LOGFILE="$HOME/system-monitor.log"
readonly MAX_LOG_SIZE=$((1024 * 1024))   # 1 MB

readonly CPU_THRESHOLD=80
readonly RAM_THRESHOLD=80
readonly DISK_THRESHOLD=85

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

CURRENT_TIME=$(date '+%Y-%m-%d %H:%M:%S')

# ---------------------- Functions --------------------------

rotate_log() {
    if [[ -f "$LOGFILE" ]]; then
        local size
        size=$(stat -c%s "$LOGFILE")
        if (( size >= MAX_LOG_SIZE )); then
            mv "$LOGFILE" "${LOGFILE}.old"
            touch "$LOGFILE"
        fi
    fi
}

log_message() {
    local level="$1"
    local message="$2"

    printf "%s [%s] %s\n" \
        "$(date '+%Y-%m-%d %H:%M:%S')" \
        "$level" \
        "$message" >> "$LOGFILE"
}

print_terminal() {
    local color="$1"
    local message="$2"

    printf "%b%s%b\n" "$color" "$message" "$NC"
}

send_alert() {
    local title="$1"
    local body="$2"

    if command -v notify-send >/dev/null 2>&1; then
        notify-send "$title" "$body"
    fi
}

check_cpu() {

    local cpu_usage

    cpu_usage=$(top -bn1 | awk -F',' '/Cpu\(s\)/{
        for(i=1;i<=NF;i++)
            if($i ~ /id/)
                {gsub(/[^0-9.]/,"",$i); printf "%.0f",100-$i}
    }')

    if (( cpu_usage > CPU_THRESHOLD )); then
        log_message "WARNING" "CPU Usage: ${cpu_usage}%"

        print_terminal "$RED" "CPU Usage exceeded: ${cpu_usage}%"

        send_alert "CPU Alert" "CPU usage is ${cpu_usage}%"
    fi

    CPU_USAGE="$cpu_usage"
}

check_disk() {

    local disk_usage

    disk_usage=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

    if (( disk_usage > DISK_THRESHOLD )); then
        log_message "WARNING" "Disk Usage: ${disk_usage}%"

        print_terminal "$RED" "Disk Usage exceeded: ${disk_usage}%"

        send_alert "Disk Alert" "Disk usage is ${disk_usage}%"
    fi

    DISK_USAGE="$disk_usage"
}

check_ram() {

    local ram_usage

    ram_usage=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')

    if (( ram_usage > RAM_THRESHOLD )); then
        log_message "WARNING" "RAM Usage: ${ram_usage}%"

        print_terminal "$RED" "RAM Usage exceeded: ${ram_usage}%"

        send_alert "RAM Alert" "RAM usage is ${ram_usage}%"
    fi

    RAM_USAGE="$ram_usage"
}

cleanup() {
    log_message "INFO" "System monitor finished."
}

trap cleanup EXIT

# ---------------------- Main Program -----------------------

rotate_log

log_message "INFO" "System monitor started."

check_cpu
check_disk
check_ram

log_message \
    "INFO" \
    "Status: CPU=${CPU_USAGE}% | DISK=${DISK_USAGE}% | RAM=${RAM_USAGE}%"

print_terminal "$GREEN" \
    "Status -> CPU=${CPU_USAGE}% | DISK=${DISK_USAGE}% | RAM=${RAM_USAGE}%"
