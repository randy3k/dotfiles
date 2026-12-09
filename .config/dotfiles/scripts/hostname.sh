#!/usr/bin/env bash
set -euo pipefail

CURRENT_HOSTNAME="${HOSTNAME:-$(hostname)}"
read -r -p 'New hostname: ' NEWHOSTNAME
sudo hostnamectl hostname "$NEWHOSTNAME"
sudo sed -i "s/\\(127.*\\s*\\)$CURRENT_HOSTNAME/\\1$NEWHOSTNAME/g" /etc/hosts
