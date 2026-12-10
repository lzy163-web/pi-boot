#!/bin/bash
# localhost.run (no -N) + pinggy fallback

pkill -f "localhost.run" >/dev/null 2>&1
sleep 1
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/kh3 \
  -o ServerAliveInterval=20 -R 80:localhost:8080 nokey@localhost.run > /root/lr2.log 2>&1 &
sleep 22
LR=$(grep -oE 'https://[a-z0-9-]+\.lhr\.life' /root/lr2.log | head -1)
echo "LR_URL=$LR"
if [ -z "$LR" ]; then grep -iE "tunnel|error|denied" /root/lr2.log | tail -3; fi

echo "== pinggy =="
pkill -f pinggy >/dev/null 2>&1
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/kh3 \
  -p 443 -R0:localhost:8080 a.pinggy.io > /root/pg.log 2>&1 &
sleep 22
PG=$(grep -oE 'https://[a-zA-Z0-9._-]*pinggy[^ ]*' /root/pg.log | head -1)
echo "PG_URL=$PG"
if [ -z "$PG" ]; then tail -5 /root/pg.log; fi

echo "==DONE4=="
