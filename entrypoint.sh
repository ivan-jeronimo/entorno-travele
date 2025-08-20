#!/bin/bash
set -e

# Set password for ftpuser
echo "ftpuser:password" | chpasswd
echo "ftpuser" >> /etc/vsftpd.userlist

# Start vsftpd and Apache
service vsftpd start
apache2-foreground