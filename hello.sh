#!/bin/bash
a="Kirill"
b=$(date +"%d.%m.%Y")
c=$(uname -r)

echo "========================="
echo "Привет, $a!"
echo "Сегодня:$b"
echo "Kernel version: $c"
echo "========================="

echo ""
echo "Сободная память:" 
free -h | grep Mem
echo ""
echo "свободне место на диске"
df -h / | tail -1

