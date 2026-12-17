#!/bin/bash

echo "Rewrite"
exit 1

for name in core; do
  cryptsetup open "$VAULT_ROOT/vault-images/${name}.img" "vault_${name}"
  mount "/dev/mapper/vault_${name}" "/mnt/agent-vaults/${name}"
  chown -R $USER:$USER "/mnt/agent-vaults/${name}"
  chmod 700 "/mnt/agent-vaults/${name}"
done

