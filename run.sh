#!/usr/bin/env bash
[ -f .offline ] || aws ecr get-login-password --region ap-northeast-2 | docker login --username AWS --password-stdin 873379329511.dkr.ecr.ap-northeast-2.amazonaws.com

. ./_tls.sh
ensure_tls_cert

# node-vm-service needs a JWT public key and ai-service a matching token: created once if missing, existing values are kept.
. ./_node_vm_auth.sh
ensure_node_vm_auth .

export METEOR_SETTINGS=$(cat ./settings.json)
docker compose up -d --remove-orphans
