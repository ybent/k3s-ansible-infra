FROM python:3.12-slim-bookworm

WORKDIR /ansible

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-client && \
    rm -rf /var/lib/apt/lists/*

# Install ansible current running version 14.7.0
RUN pip install --no-cache-dir ansible==14.7.0 
