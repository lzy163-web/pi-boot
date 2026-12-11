#!/bin/bash
# Pinggy free tunnel for local xray WS on :8080
pkill -f "a.pinggy.io" >/dev/null 2>&1
sleep 1
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/k6 \
  -o ServerAliveInterval=20 \
  -p 443 -R0:localhost:8080 a.pinggy.io > /root/pg2.log 2>&1 &
sleep 25
echo "---- pg2.log ----"
grep -oE 'https://[a-zA-Z0-9._-]+' /root/pg2.log | head -3
echo "---- tail ----"
tail -8 /root/pg2.log
echo "==DONE6=="
