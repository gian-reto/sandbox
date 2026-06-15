FROM docker.io/ubuntu:resolute-20260421@sha256:f3d28607ddd78734bb7f71f117f3c6706c666b8b76cbff7c9ff6e5718d46ff64

ARG DEBIAN_FRONTEND=noninteractive

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    bash \
    bzip2 \
    build-essential \
    ca-certificates \
    curl \
    dnsutils \
    file \
    git \
    gnupg \
    iproute2 \
    jq \
    less \
    nano \
    netcat-openbsd \
    openssh-client \
    openssh-server \
    procps \
    psmisc \
    sudo \
    tar \
    unzip \
    vim-tiny \
    wget \
    xz-utils \
    zip \
 && rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub \
 && rm -rf /var/lib/apt/lists/*

COPY --chown=0:0 entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod 0755 /usr/local/bin/entrypoint.sh \
 && mkdir -p /run/sshd /root/.ssh /etc/ssh/host_keys /etc/ssh/sshd_config.d \
 && chmod 0755 /run/sshd \
 && chmod 0700 /root/.ssh \
 && printf '%s\n' \
    'Port 22' \
    'HostKey /etc/ssh/host_keys/ssh_host_ed25519_key' \
    'PermitRootLogin prohibit-password' \
    'AuthenticationMethods publickey' \
    'PubkeyAuthentication yes' \
    'PasswordAuthentication no' \
    'KbdInteractiveAuthentication no' \
    'PermitEmptyPasswords no' \
    'HostbasedAuthentication no' \
    'GSSAPIAuthentication no' \
    'DisableForwarding yes' \
    'X11Forwarding no' \
    'PermitTunnel no' \
    'PermitUserEnvironment no' \
    'PermitUserRC no' \
    'UsePAM no' \
    'PrintMotd no' \
    'PrintLastLog no' \
    > /etc/ssh/sshd_config.d/10-sandbox.conf

USER 0:0

EXPOSE 22/tcp

STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D", "-e"]
