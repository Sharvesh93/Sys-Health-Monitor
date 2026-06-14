#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'

export DISPLAY=${DISPLAY:-:0}
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus

# -------------------- CPU ------------------------------

THRESHOLD=80
LOGFILE="$HOME/system-monitor.log"

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1)
if [ "$CPU_USAGE" -gt "$THRESHOLD" ]; then
    echo -e "${RED} $(date '+%Y-%m-%d %H:%M:%S') - CPU Usage: ${CPU_USAGE}%" >> "$LOGFILE"

    notify-send "CPU Alert" "CPU usage is ${CPU_USAGE}%"
fi

# -------------------- DISK ------------------------------
# gsub - global substitue , NR = number of record , perform operation on record 2 , 1st is Header 

DISK_USAGE=$(df / -h | awk 'NR==2 {gsub("%","",$5); print $5}')
DISK_THRESHOLD=85
DISK_LOG="$HOME/disk_alert.log"


if [ $DISK_USAGE -gt $DISK_THRESHOLD ]; then 
   
 echo -e "${RED}$(date '+%Y-%m-%d %H:%M:%S ') - Disk Usage reached the threshold ${DISK_USAGE}% " >> "$LOGFILE"
  
    notify-send "Disk Usage Alert ${DISK_USAGE}%"
fi

# ---------------------- RAM -------------------------------
RAM_THRESHOLD=80
USED=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
if [ $USED -gt $RAM_THRESHOLD ]; then 
   
 echo -e "${RED}$(date '+%Y-%m-%d %H:%M:%S') - RAM Usage: ${USED}%">>"$LOGFILE"
   
   notify-send "RAM Usage Alert" "RAM usage : ${USED}%"
fi 

# --------------------- INFO ---------------------------------
echo "$(date '+%Y-%m-%d %H:%M:%S') - Info - Status : CPU=${CPU_USAGE}% | DISK=${DISK_USAGE}% | RAM=${USED}% ">>"$LOGFILE"
