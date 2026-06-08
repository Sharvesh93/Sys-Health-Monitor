#!/bin/bash

export DISPLAY=:1
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus


THRESHOLD=80
LOGFILE="$HOME/cpu_alert.log"

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}' | cut -d'.' -f1)

if [ "$CPU_USAGE" -gt "$THRESHOLD" ]; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - CPU Usage: ${CPU_USAGE}%" >> "$LOGFILE"

    notify-send "CPU Alert" "CPU usage is ${CPU_USAGE}%"
fi

# Monitor the disk usage  
# gsub - global substitue , NR = number of record , perform operation on record 2 , 1st is Header 

DISK_USAGE=$(df / -h | awk 'NR==2 {gsub("%","")} ;{print $5}')
DISK_THRESHOLD=85
DISK_LOG="$HOME/disk_alert.log"
if [ $DISK_USAGE -gt DISK_THRESHOLD ]; then 
    echo "$(date '+%Y-%m-%d ') - Disk Usage reached the threshold ${DISK_USAGE}% " >> $DISK_LOG
    
    notify-send "Disk Usage Alert :) "
fi
