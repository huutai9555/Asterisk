# Base image - Ubuntu 22.04
FROM ubuntu:22.04

# Metadata
LABEL maintainer="your-email@example.com"
LABEL description="Custom Asterisk PBX Server with PostgreSQL"

# Prevent interactive prompts during installation
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies, Asterisk và PostgreSQL client
RUN apt-get update && apt-get install -y --no-install-recommends \
    asterisk \
    asterisk-modules \
    asterisk-core-sounds-en-wav \
    asterisk-core-sounds-en-gsm \
    postgresql-client \
    vim \
    nano \
    net-tools \
    curl \
    wget \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

# Set timezone
ENV TZ=Asia/Ho_Chi_Minh
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Create directories
RUN mkdir -p /var/spool/asterisk/monitor \
    /var/log/asterisk \
    /var/lib/asterisk/sounds/custom

# Set permissions
RUN chown -R asterisk:asterisk /var/spool/asterisk \
    /var/log/asterisk \
    /var/lib/asterisk

# Expose ports
EXPOSE 5060/udp 5060/tcp 5038/tcp
EXPOSE 10000-10099/udp

# Working directory
WORKDIR /etc/asterisk

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD asterisk -rx "core show version" || exit 1

# Run Asterisk in foreground
CMD ["asterisk", "-f", "-vvvvv", "-c"]