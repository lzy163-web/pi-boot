#!/bin/bash
echo "=====VERSION====="
xray version | head -2
echo "=====CONFIG====="
cat /usr/local/etc/xray/config.json
echo "=====LISTEN====="
ss -tlnp | grep 8080
echo "=====END7====="
