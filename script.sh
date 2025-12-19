#!/bin/bash

USER_HOME=$(eval echo "~$(logname)")
export PATH="$PATH:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:$USER_HOME/go/bin:$USER_HOME/.local/bin"

if [ "$EUID" -ne 0 ]; then
    echo "Run this script as root"
    exit 1
fi

DOMAIN=$1
HOST_FILE="/etc/hosts"
BACKUP_FILE="/etc/hosts.bak_"
TEMP_LIST="/tmp/subdomain.txt"

if [ -z "$DOMAIN" ]; then
    echo "Please enter some domain "
fi

echo "Backing up current configuration into $BACKUP_FILE"
cp $HOST_FILE $BACKUP_FILE

echo "Resolving all the subdomains of the website"

(
    subfinder -d "$DOMAIN" -silent
    assetfinder --subs-only "$DOMAIN"
) | grep "$DOMAIN" | sort -u >"/subdomain.txt"

COUNT=$(wc -l <TEMP_LIST)
echo "Found $COUNT subdomains"

if [ "$COUNT" -eq 0 ]; then
    echo "No subdomains to block .... exiting"
    rm $TEMP_LIST
    exit 1
fi

echo "Writing to host file "

cat "$TEMP_LIST"
