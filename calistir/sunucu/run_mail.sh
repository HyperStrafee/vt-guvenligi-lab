#!/bin/bash
# Sahte SMTP sunucusu (Database Mail uyarisini yakalar) - 127.0.0.1:25
cd /root/lab/host
pkill -f mail_server.py 2>/dev/null
exec /usr/bin/python3 /root/lab/host/mail_server.py
