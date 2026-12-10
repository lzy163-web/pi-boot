#!/bin/bash
# Try several free tunnel providers against local xray WS port 8080
# Prints whichever public URL comes up.

PORT=8080

echo "==A cloudflared retry=="
pkill -f cloudflared >/dev/null 2>&1
sleep 2
nohup cloudflared tunnel --url http://127.0.0.1:$PORT --no-autoupdate > /root/cf2.log 2>&1 &
sleep 18
A=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /root/cf2.log | head -1)
if [ -n "$A" ]; then
  echo "URL_A=$A"
else
  echo "URL_A=none"
  tail -2 /root/cf2.log
fi

echo "==B localhost.run=="
pkill -f "localhost.run" >/dev/null 2>&1
sleep 1
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/known_hosts2 -o ServerAliveInterval=30 -R 80:localhost:$PORT nokey@localhost.run > /root/lr.log 2>&1 &
sleep 20
B=$(grep -oE 'https://[a-zA-Z0-9._-]+' /root/lr.log | head -1)
echo "URL_B=$B"
tail -3 /root/lr.log

echo "==C serveo=="
pkill -f "serveo.net" >/dev/null 2>&1
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/known_hosts2 -o ServerAliveInterval=30 -R 80:localhost:$PORT serveo.net > /root/sv.log 2>&1 &
sleep 18
C=$(grep -oE 'https://[a-zA-Z0-9._-]+' /root/sv.log | head -1)
echo "URL_C=$C"
tail -3 /root/sv.log

echo "==DONE2=="
