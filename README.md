# Sandbox Container

This is a general-purpose sandbox container based on Ubuntu 26.04, with SSH access enabled. It is intended for testing and development purposes, so make a mess and destroy it afterwards.

## Run the image

```sh
podman run --rm --replace --name sandbox \
  -p 127.0.0.1:2222:22 \
  --cpus=12 \
  --memory=24g \
  --memory-swap=48g \
  --pids-limit=2048 \
  -v sandbox-ssh-host-keys:/etc/ssh/host_keys \
  -e SSH_PUBLIC_KEY="$(cat ~/.ssh/id_ed25519.pub)" \
  ghcr.io/gian-reto/sandbox:latest
```

Omit the volume to generate fresh ephemeral host keys for each disposable container, or mount existing keys at `/etc/ssh/host_keys` to use a pre-existing SSH server identity (or mount an empty volume to persist keys across container recreations). If you omit the volume and recreate the container on the same host and port, your SSH client may report that the host key changed.
