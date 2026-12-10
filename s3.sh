#!/bin/bash
# Retry cloudflared quick tunnel until we get a URL; fall back to keeping localhost.run alive.

for i in 1 2 3 4 5 6 7 8; do
  echo "-- cloudflared try $i --"
  pkill -f "cloudflared tunnel" >/dev/null 2>&1
  sleep 3
  nohup cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate > /root/cf3.log 2>&1 &
  sleep 22
  U=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /root/cf3.log | head -1)
  if [ -n "$U" ]; then
    echo "CF_URL=$U"
    echo "==READY=="
    exit 0
  fi
  echo "still 429, waiting..."
  tail -1 /root/cf3.log
  sleep 25
done

echo "CF_URL=none, trying localhost.run persistent"
pkill -f "localhost.run" >/dev/null 2>&1
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/kh2 \
  -o ServerAliveInterval=20 -o ServerAliveCountMax=3 -o ExitOnForwardFailure=yes \
  -N -R 80:localhost:8080 nokey@localhost.run > /root/lr.log 2>&1 &
sleep 20
grep -oE 'https://[a-zA-Z0-9._-]+' /root/lr.log | head -2
echo "==READY=="
