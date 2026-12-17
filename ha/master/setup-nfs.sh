#!/bin/bash
# Usage: ./setup-nfs.sh <client> [<client> ...]
#   <client> = IP address or CIDR of every server that mounts the share (the slave servers and this server),
#              e.g. ./setup-nfs.sh 10.0.0.12 10.0.0.13
# The share is exported ONLY to the listed clients. (It used to be exported to every host: '*'.)
# Also allow TCP/UDP 2049 in the firewall only from those clients.

NFS_DIR="/mnt/nfs_share"

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <client-ip-or-cidr> [<client-ip-or-cidr> ...]" >&2
  echo "Give the IP (or CIDR) of every server that mounts $NFS_DIR; it is not exported to anyone else." >&2
  exit 1
fi

for c in "$@"; do
  case "$c" in
    '*'|0.0.0.0|0.0.0.0/0|'') echo "[Error] '$c' would open the share to everyone. Give the real client IP/CIDR." >&2; exit 1 ;;
  esac
  if ! [[ "$c" =~ ^[0-9A-Za-z.:/_-]+$ ]]; then
    echo "[Error] Invalid client: $c" >&2; exit 1
  fi
done

echo "install nfs server"
sudo apt update
sudo apt install -y nfs-kernel-server

echo "create nfs folder: $NFS_DIR"
sudo mkdir -p $NFS_DIR
sudo chown nobody:nogroup $NFS_DIR
sudo chmod 777 $NFS_DIR

echo "configure nfs server (clients: $*)"
line="$NFS_DIR"
for c in "$@"; do
  line="$line $c(rw,sync,no_subtree_check,no_root_squash)"
done
# Replace an earlier export of this directory instead of appending a duplicate (and drop the old '*' export).
sudo sed -i "\|^$NFS_DIR[[:space:]]|d" /etc/exports
echo "$line" | sudo tee -a /etc/exports
sudo exportfs -ra
sudo systemctl restart nfs-kernel-server

echo "NFS server setup complete : $NFS_DIR (exported to: $*)"
