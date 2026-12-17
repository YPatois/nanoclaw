#!/bin/bash

for name in core; do
  umount "/mnt/agent-vaults/${name}"
  cryptsetup close "vault_${name}"
done

