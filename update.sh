#!/usr/bin/env bash
[ -f .offline ] || aws ecr get-login-password --region ap-northeast-2 | docker login --username AWS --password-stdin 873379329511.dkr.ecr.ap-northeast-2.amazonaws.com

. ./_tls.sh
ensure_tls_cert

# node-vm-service needs a JWT public key and ai-service a matching token: created once if missing, existing values are kept.
. ./_node_vm_auth.sh
ensure_node_vm_auth .

export METEOR_SETTINGS=$(cat ./settings.json)
if [ -f .offline ]; then echo "[offline] skip docker compose pull (images come from the offline bundle)"; else docker compose pull; fi
PREVIOUS_CONTAINER=$(docker ps --format "table {{.ID}}  {{.Names}}  {{.CreatedAt}}" | grep webapp | awk -F  "  " '{print $1}')
docker compose up -d --no-deps --scale webapp=2 --no-recreate webapp
echo "Wait for 30 seconds for the startup"
sleep 30
mkdir -p ./data/logs
docker compose logs > ./data/logs/sclab-compose-logs-$(date +%F_%H%M).log
docker kill -s SIGTERM $PREVIOUS_CONTAINER
sleep 1
docker rm -f $PREVIOUS_CONTAINER
docker compose up -d --no-deps --scale webapp=1 --no-recreate webapp
# New node-vm authentication settings were just written: restart node-vm-service and ai-service together so both use them.
if [ "${NODE_VM_AUTH_CHANGED:-0}" = "1" ]; then
  NV_SVCS=$(docker compose config --services 2>/dev/null | grep -E '^(node-vm-service|ai-service)$' | tr '\n' ' ')
  [ -z "$NV_SVCS" ] || docker compose up -d --no-deps $NV_SVCS
fi
docker compose stop sclab-proxy 
docker compose up -d --no-deps --build sclab-proxy
