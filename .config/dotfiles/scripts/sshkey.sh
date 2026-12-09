#!/usr/bin/env bash
set -euo pipefail

PUBKEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFlSzqV7Bu/ARTcSqjh3A4ND5OESYBmHtOMdRl1Tey8m"

mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
touch "$HOME/.ssh/authorized_keys"
chmod 600 "$HOME/.ssh/authorized_keys"

if ! grep -Fxq "$PUBKEY" "$HOME/.ssh/authorized_keys"; then
    echo "$PUBKEY" >> "$HOME/.ssh/authorized_keys"
    echo "Added SSH public key to ~/.ssh/authorized_keys."
else
    echo "SSH public key already present in ~/.ssh/authorized_keys."
fi
