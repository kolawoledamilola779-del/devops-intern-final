#!/bin/sh

set -eu

echo "=================================="
echo "       SYSTEM INFORMATION"
echo "=================================="

echo ""
echo "Current User:"
whoami

echo ""
echo "Effective User ID:"
id -u

echo ""
echo "Hostname:"
hostname

echo ""
echo "Kernel Release:"
uname -r

echo ""
echo "Current Date:"
date '+%Y-%m-%dT%H:%M:%S%z'

echo ""
echo "Disk Usage:"
df -h /

echo ""
echo "Memory Usage:"

if command -v free >/dev/null 2>&1; then
    free -h
else
    echo "Memory information command 'free' is unavailable."
fi

echo ""
echo "Docker Daemon Status:"

if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    echo "Docker is running."
else
    echo "Docker is not running or is unavailable."
fi

echo ""
echo "=================================="
echo "       END OF SYSTEM REPORT"
echo "=================================="