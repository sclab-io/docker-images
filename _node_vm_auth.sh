#!/usr/bin/env bash
# node-vm-service (code execution sandbox) only starts with a JWT public key, and ai-service must send a token signed with the
# matching private key (CODE_EXECUTOR_API_KEY). ensure_node_vm_auth creates that key pair once and wires both sides:
#   node-vm-key/node-vm.key      private key (mode 600, never mounted into a container; only used here to sign the token)
#   node-vm-key/node-vm.key.pub  public key
#   node-vm-service.env          JWT_PUBLIC_KEY_STRING=<base64 of the public key>      (public key only, no secret)
#   ai-service.env               CODE_EXECUTOR_API_KEY=<RS256 token>                    (only if CODE_EXECUTOR_TYPE is node-vm)
# Existing values are NEVER changed: a key pair, a JWT_PUBLIC_KEY_* setting or a CODE_EXECUTOR_API_KEY that is already there stays.
# Sets NODE_VM_AUTH_CHANGED=1 when it wrote something (the callers then recreate node-vm-service and ai-service).
# Usage: . ./_node_vm_auth.sh; ensure_node_vm_auth [install-dir]
NODE_VM_AUTH_CHANGED=0

_nva_get() { # file key -> value without quotes ("" when missing)
  [ -f "$1" ] || return 0
  awk -v k="$2" 'index($0, k "=") == 1 { v = substr($0, length(k) + 2); gsub(/^["'\'']|["'\'']$/, "", v); print v; exit }' "$1"
}

_nva_set() { # file key value: replace the line (even if empty) or append it; the file keeps its owner and mode
  local file="$1" key="$2" value="$3" tmp
  tmp="$(mktemp "${file}.XXXXXX")" || return 1
  if grep -q "^${key}=" "$file"; then
    KEY="$key" VALUE="$value" awk 'BEGIN { k = ENVIRON["KEY"]; v = ENVIRON["VALUE"] } index($0, k "=") == 1 { print k "=" v; next } { print }' "$file" > "$tmp"
  else
    cat "$file" > "$tmp"
    [ -z "$(tail -c1 "$file")" ] || echo >> "$tmp"
    printf '%s=%s\n' "$key" "$value" >> "$tmp"
  fi
  cat "$tmp" > "$file"
  rm -f "$tmp"
}

_nva_b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }

ensure_node_vm_auth() {
  local dir="${1:-.}" nv="$1" ai kdir priv pub pubb64 type cur_key cur_pub cur_path h p s token
  nv="$dir/node-vm-service.env"; ai="$dir/ai-service.env"; kdir="$dir/node-vm-key"; priv="$kdir/node-vm.key"; pub="$kdir/node-vm.key.pub"
  [ -f "$nv" ] || return 0
  # node-vm-service not installed (service-manage.sh disable): nothing to do (run again after enabling it)
  if [ -f "$dir/docker-compose.yml" ] && ! grep -Eq '^  node-vm-service:[[:space:]]*$' "$dir/docker-compose.yml"; then return 0; fi
  command -v openssl >/dev/null 2>&1 || { echo "[Warning] openssl not found: cannot create the node-vm-service authentication key (node-vm-service will not start without it)." >&2; return 0; }

  cur_pub="$(_nva_get "$nv" JWT_PUBLIC_KEY_STRING)"; cur_path="$(_nva_get "$nv" JWT_PUBLIC_KEY_PATH)"

  # 1. public key for node-vm-service (only when nothing is configured yet)
  if [ -z "$cur_pub" ] && [ -z "$cur_path" ]; then
    if [ ! -s "$priv" ] || [ ! -s "$pub" ]; then
      ( umask 077; mkdir -p "$kdir"; chmod 700 "$kdir" 2>/dev/null || true
        openssl genrsa -out "$priv" 2048 >/dev/null 2>&1 && openssl rsa -in "$priv" -pubout -out "$pub" >/dev/null 2>&1 ) \
        || { echo "[Warning] Could not generate the node-vm-service key pair in $kdir." >&2; rm -f "$priv" "$pub"; return 0; }
      chmod 600 "$priv"; chmod 644 "$pub"
      echo " - node-vm-key/: generated the node-vm-service key pair."
    fi
    pubb64="$(base64 < "$pub" | tr -d '\n')"
    _nva_set "$nv" JWT_PUBLIC_KEY_STRING "$pubb64" || return 0
    cur_pub="$pubb64"
    NODE_VM_AUTH_CHANGED=1
    echo " - node-vm-service.env: set JWT_PUBLIC_KEY_STRING (public key only)."
  fi

  # 2. token for ai-service (only when it uses node-vm, has no key yet, and the configured public key is ours)
  type="$(_nva_get "$ai" CODE_EXECUTOR_TYPE)"
  [ -f "$ai" ] || return 0
  if [ -n "$type" ] && [ "$type" != "node-vm" ]; then return 0; fi
  cur_key="$(_nva_get "$ai" CODE_EXECUTOR_API_KEY)"
  [ -z "$cur_key" ] || return 0
  if [ ! -s "$priv" ] || [ ! -s "$pub" ] || [ "$cur_pub" != "$(base64 < "$pub" | tr -d '\n')" ]; then
    echo "[Warning] ai-service.env has no CODE_EXECUTOR_API_KEY and the node-vm-service public key is not the one in $kdir: set CODE_EXECUTOR_API_KEY to a token signed (RS256) with the matching private key." >&2
    return 0
  fi
  h="$(printf '%s' '{"alg":"RS256","typ":"JWT"}' | _nva_b64url)"
  p="$(printf '{"id":"sclab-node-vm-service","iat":%s}' "$(date +%s)" | _nva_b64url)"
  s="$(printf '%s.%s' "$h" "$p" | openssl dgst -sha256 -sign "$priv" -binary | _nva_b64url)"
  [ -n "$s" ] || { echo "[Warning] Could not sign the node-vm-service token." >&2; return 0; }
  token="$h.$p.$s"
  _nva_set "$ai" CODE_EXECUTOR_API_KEY "$token" || return 0
  NODE_VM_AUTH_CHANGED=1
  echo " - ai-service.env: set CODE_EXECUTOR_API_KEY (token for node-vm-service)."
  return 0
}
