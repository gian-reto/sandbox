#!/usr/bin/env bash
set -Eeuo pipefail

if [[ -z "${SSH_PUBLIC_KEY:-}" || -z "${SSH_PUBLIC_KEY//[[:space:]]/}" ]]; then
  printf '%s\n' 'ERROR: SSH_PUBLIC_KEY is required.' >&2
  exit 64
fi

mkdir -p /run/sshd /root/.ssh
chmod 0755 /run/sshd
chmod 0700 /root/.ssh

printf '%s\n' "${SSH_PUBLIC_KEY}" | tr -d '\r' > /root/.ssh/authorized_keys
chown root:root /root/.ssh /root/.ssh/authorized_keys
chmod 0600 /root/.ssh/authorized_keys

host_key_dir=/etc/ssh/host_keys
mkdir -p "${host_key_dir}"
chown root:root "${host_key_dir}"
chmod 0700 "${host_key_dir}"

ensure_host_key() {
  local key_type="$1"
  local key_path="$2"
  shift 2

  if [[ ! -f "${key_path}" ]]; then
    ssh-keygen -q -t "${key_type}" "$@" -N '' -f "${key_path}"
  fi

  if [[ ! -f "${key_path}.pub" ]]; then
    ssh-keygen -y -f "${key_path}" > "${key_path}.pub"
  fi

  chown root:root "${key_path}" "${key_path}.pub"
  chmod 0600 "${key_path}"
  chmod 0644 "${key_path}.pub"
}

ensure_host_key ed25519 "${host_key_dir}/ssh_host_ed25519_key"
/usr/sbin/sshd -t

exec "$@"
