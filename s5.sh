#!/bin/bash
# Download mihomo on the VPS and expose it via a temporary localhost.run tunnel on :8081
mkdir -p /root/dl
cd /root/dl
rm -f mihomo.zip
echo "downloading..."
wget -q -O mihomo.zip https://github.com/MetaCubeX/mihomo/releases/download/v1.19.34/mihomo-windows-amd64-v1.19.34.zip
ls -lh /root/dl/mihomo.zip

pkill -f "http.server 8081" >/dev/null 2>&1
sleep 1
nohup python3 -m http.server 8081 > /root/dl.log 2>&1 &
sleep 2

pkill -f "localhost.run" >/dev/null 2>&1
sleep 2
nohup ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/root/.ssh/k4 \
  -o ServerAliveInterval=20 -R 80:localhost:8081 nokey@localhost.run > /root/lr3.log 2>&1 &
sleep 25
echo -n "DL_URL="
grep -oE 'https://[a-z0-9.]+\.app\.lhr\.life' /root/lr3.log | head -1
echo "==DONE5=="
