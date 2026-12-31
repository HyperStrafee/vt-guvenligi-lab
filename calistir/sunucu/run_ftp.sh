#!/bin/bash
# Saldirganin FTP sunucusu (sizdirilan yedekleri yakalar) - 127.0.0.1:21
cd /root/lab/host
pkill -f ftp_server.py 2>/dev/null
exec /usr/bin/python3 /root/lab/host/ftp_server.py
