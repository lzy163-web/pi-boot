#!/bin/bash
# One-shot bootstrap: xray VLESS+WS on 127.0.0.1:8080 + Cloudflare quick tunnel
set -e

echo "==STEP1 xray=="
bash -c "$(curl -fsSL https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install

UUID=$(cat /proc/sys/kernel/random/uuid)
mkdir -p /usr/local/etc/xray
cat > /usr/local/etc/xray/config.json <<EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "listen": "127.0.0.1",
      "port": 8080,
      "protocol": "vless",
      "settings": { "clients": [ { "id": "$UUID" } ], "decryption": "none" },
      "streamSettings": { "network": "ws", "wsSettings": { "path": "/ws" } }
    }
  ],
  "outbounds": [ { "protocol": "freedom" } ]
}
EOF

systemctl enable xray >/dev/null 2>&1 || true
systemctl restart xray
sleep 2
echo "xray_active=$(systemctl is-active xray)"

echo "==STEP2 cloudflared=="
curl -fsSL -o /usr/local/bin/cloudflared https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64
chmod +x /usr/local/bin/cloudflared
echo "cloudflared=$(/usr/local/bin/cloudflared --version 2>&1 | head -1)"

echo "==STEP3 tunnel=="
pkill -f "cloudflared tunnel" >/dev/null 2>&1 || true
nohup /usr/local/bin/cloudflared tunnel --url http://127.0.0.1:8080 --no-autoupdate > /root/cf.log 2>&1 &
sleep 25

URL=$(grep -oE 'https://[a-z0-9-]+\.trycloudflare\.com' /root/cf.log | head -1)
echo "TUNNEL_URL=$URL"
echo "UUID=$UUID"
echo "==DONE=="
