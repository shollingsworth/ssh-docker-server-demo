FROM ubuntu:24.04
ARG USERNAME
ARG HASH_PASSWORD

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssh-server \
        ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/sshd

# Create a demo user (no password needed)
RUN useradd \
        -m \
        -s /bin/bash \
        -p "${HASH_PASSWORD}" \
        "${USERNAME}" && \
    mkdir -p "/home/${USERNAME}/.ssh" && \
    chown -R "${USERNAME}:${USERNAME}" "/home/${USERNAME}/.ssh" && \
    chmod 700 "/home/${USERNAME}/.ssh"

# Keys-only SSH config
RUN sed -i \
    -e 's/^#\?LogLevel .*/LogLevel DEBUG/' \
    -e 's/^#\?PasswordAuthentication .*/PasswordAuthentication no/' \
    -e 's/^#\?PubkeyAuthentication .*/PubkeyAuthentication yes/' \
    -e 's/^#\?KbdInteractiveAuthentication .*/KbdInteractiveAuthentication no/' \
    -e 's/^#\?ChallengeResponseAuthentication .*/ChallengeResponseAuthentication no/' \
    -e 's/^#\?PermitRootLogin .*/PermitRootLogin no/' \
    -e 's/^#\?UsePAM .*/UsePAM no/' \
    /etc/ssh/sshd_config

CMD ["/bin/bash", "-lc", "ssh-keygen -A && exec /usr/sbin/sshd -D -e"]
