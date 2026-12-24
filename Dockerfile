FROM python:3.12-slim

WORKDIR /ansible

RUN apt-get update && apt-get install -y --no-install-recommends \
    openssh-client && \
    rm -rf /var/lib/apt/lists/*

# Install ansible
RUN pip install --no-cache-dir ansible
