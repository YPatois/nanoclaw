#!/bin/bash

# truncate -s 20G $VAULT_ROOT/vault-images/core.img
# cryptsetup luksFormat $VAULT_ROOT/vault-images/core.img

echo "Check"
exit 1

for name in core; do
  cryptsetup open "$VAULT_ROOT/vault-images/${name}.img" "vault_${name}"
  mkfs.ext4 -q "/dev/mapper/vault_${name}"
  mkdir -p "/mnt/agent-vaults/${name}"
  mount "/dev/mapper/vault_${name}" "/mnt/agent-vaults/${name}"
  chown -R $USER:$USER "/mnt/agent-vaults/${name}"
  chmod 700 "/mnt/agent-vaults/${name}"
  umount "/mnt/agent-vaults/${name}"
  cryptsetup close "vault_${name}"
done
