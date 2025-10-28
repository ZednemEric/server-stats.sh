#!/usr/bin/env bash
# server-stats.sh (macOS-compatible)

set -euo pipefail

hr() { printf '%*s\n' "${COLUMNS:-80}" '' | tr ' ' '-'; }

# CPU usage (macOS)
cpu_usage() {
  top -l 2 -n 0 | grep "CPU usage" | tail -1 | awk '{print 100 - $7 "%"}'
}

# Memory usage (macOS)
mem_usage() {
  total=$(vm_stat | grep "Pages free" | awk '{print $3}' | sed 's/\.//')
  used=$(vm_stat | grep "Pages active" | awk '{print $3}' | sed 's/\.//')
  inactive=$(vm_stat | grep "Pages inactive" | awk '{print $3}' | sed 's/\.//')
  speculative=$(vm_stat | grep "Pages speculative" | awk '{print $3}' | sed 's/\.//')
  wired=$(vm_stat | grep "Pages wired down" | awk '{print $4}' | sed 's/\.//')
  page_size=$(vm_stat | head -1 | awk '{print $8}' | sed 's/\.//')
  
  total_mem=$(( (total + used + inactive + speculative + wired) * page_size / 1024 / 1024 ))
  used_mem=$(( (used + inactive + wired) * page_size / 1024 / 1024 ))
  used_pct=$(( used_mem * 100 / total_mem ))
  
  echo "${used_mem}MB used / ${total_mem}MB total (${used_pct}%)"
}

# Disk usage
disk_usage() {
  df -h / | awk 'NR==2 {print $3 " used / " $2 " total (" $5 " used)"}'
}

hr
echo "System Stats — $(date)"
hr
echo "CPU Usage:     $(cpu_usage)"
echo "Memory Usage:  $(mem_usage)"
echo "Disk Usage:    $(disk_usage)"
hr
echo "Top 5 processes by CPU:"
# macOS ps: sort by %CPU (field 3), skip header line
ps -arcwwwxo pid,comm,%cpu | head -6

hr
echo "Top 5 processes by Memory:"
# macOS ps: sort by %MEM (field 4), skip header line
ps -amcwwwxo pid,comm,%mem | head -6

hr

