#!/usr/bin/env bash
set -euo pipefail

echo "Check"
exit 1

IMG_DIR="$VAULT_ROOT/vault-images"
MNT="/mnt/agent-vault"
USER_NAME="$USER"
USER_UID=$(id -u "$USER_NAME")

stop_and_lock() {
  sudo -u "$USER_NAME" XDG_RUNTIME_DIR="/run/user/${USER_UID}" systemctl --user stop nanoclaw-2d8912a0 2>/dev/null || true
  docker ps -aqf "name=ncl-2d8912a0" | xargs -r docker rm -f >/dev/null
  if mountpoint -q "$MNT"; then
    umount "$MNT"
  fi
  for dev in /dev/mapper/vault_*; do
    [ -e "$dev" ] && cryptsetup close "$(basename "$dev")"
  done
}

case "${1:-}" in
  switch)
    TOPIC="${2:?Usage: sudo agent-vault switch <code|mail|...>}"
    stop_and_lock
    mkdir -p "$MNT"
    cryptsetup open "${IMG_DIR}/${TOPIC}.img" "vault_${TOPIC}"
    mount -o nosuid,nodev "/dev/mapper/vault_${TOPIC}" "$MNT"
    chown "${USER_NAME}:${USER_NAME}" "$MNT"
    chmod 700 "$MNT"
    sudo -u "$USER_NAME" XDG_RUNTIME_DIR="/run/user/${USER_UID}" systemctl --user start nanoclaw-2d8912a0
    echo "Isolated vault active: ${TOPIC} (all other vaults closed)"
    ;;
  lock)
    stop_and_lock
    echo "All vaults locked and unmounted."
    ;;
  *)
    echo "Usage: sudo agent-vault {switch <topic>|lock}"
    exit 1
    ;;
esac

