#!/bin/bash
# Enable BBR + fq and common cross-border tuning on the VPS
set -e
cp /etc/sysctl.conf /etc/sysctl.conf.bak.$(date +%s)

grep -q "tcp_congestion_control=bbr" /etc/sysctl.conf || cat >> /etc/sysctl.conf <<'EOF'
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_slow_start_after_idle=0
net.ipv4.tcp_mtu_probing=1
net.core.somaxconn=4096
net.ipv4.tcp_max_syn_backlog=8192
net.netfilter.nf_conntrack_max=262144
EOF

sysctl -p >/dev/null 2>&1 || sysctl -p

echo "=====CHECK====="
sysctl net.ipv4.tcp_congestion_control
sysctl net.core.default_qdisc
echo "==DONE8=="
