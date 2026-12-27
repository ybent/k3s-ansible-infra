# k3s-ansible-infra
This project uses Ansible to automate and configure a local homelab environment, it provisions Ubuntu with security hardening, Docker, Tailscale VPN, and K3s lightweight Kubernetes.
GitHub Actions provides continuous integration to validate YAML formating, Ansible playbooks, and secret hygiene.


[![CI](https://github.com/ybent/k3s-ansible-infra/actions/workflows/ci.yml/badge.svg)](https://github.com/ybent/k3s-ansible-infra/actions/workflows/ci.yml)


## How it fits together

```mermaid
flowchart LR
    subgraph Control["Control Node (WSL2)"]
        Make["Makefile + Docker<br/>ansible-control (Ansible 14.7.0)"]
        Vault["Ansible Vault<br/>(group_vars/all/vault.yml)"]
        Vault --> Make
    end

    subgraph Homelab["Homelab Infrastructure"]
        subgraph Servers["k3s_servers"]
            M75q["master-node (ThinkCentre M75q)<br/>Ubuntu 24.04 · amd64<br/>common · docker · tailscale · k3s"]
        end

        subgraph Agents["k3s_agents (Planned)"]
            Pi["worker-node (Raspberry Pi 4)<br/>arm64<br/>common · docker · tailscale · k3s-agent"]
        end
    end

    subgraph CI["GitHub Actions CI (Push / PR to main)"]
        Lint["lint job<br/>yamllint · ansible-lint · syntax-check"]
        Secrets["secrets job<br/>gitleaks"]
    end

    Make -->|"SSH (key-only) + UFW"| M75q
    Make -.->|"Planned"| Pi
    Pi -.->|"Planned join"| M75q
    Control -->|"git push / PR"| CI
```

## What is in the repository

Four Ansible roles for configuring the homelab:

| File | What it does |
|---|---|
| [`roles/common/tasks/main.yml`](roles/common/tasks/main.yml) | Configures the timezone, apt cache, base packages, UFW firewall, and SSH hardening. |
| [`roles/docker/tasks/main.yml`](roles/docker/tasks/main.yml) | Configures Docker's apt repository, installs Docker packages, starts Docker, and adds the configured user to the Docker group. |
| [`roles/tailscale/tasks/main.yml`](roles/tailscale/tasks/main.yml) | Configures the Tailscale apt repository, installs Tailscale, starts the service, and authenticates it with the stored auth key. |
| [`roles/k3s/tasks/main.yml`](roles/k3s/tasks/main.yml) | Opens required firewall ports, installs K3s, starts the service, and configures kubeconfig access for the server user. |

CI workflow:

| File or path | Job | What it does |
|---|---|---|
| [`.github/workflows/ci.yml`](.github/workflows/ci.yml) | **lint** | Checks out the repository, installs Ansible and lint tools, validate YAML formatting, Ansible playbooks, and playbook syntax. |
| [`.github/workflows/ci.yml`](.github/workflows/ci.yml) | **secrets** | Checks out the full Git history and uses Gitleaks to scan for accidentally committed secrets. |

## Prerequisites & Vault Setup

- **Control machine:** Docker, `make`, and SSH key-based access (`~/.ssh`) to target hosts.
- **Target hosts:** Ubuntu Server 24.04 LTS with OpenSSH enabled and a `sudo`-capable user matching [`inventory/hosts.yml`](inventory/hosts.yml).
- **Ansible Vault:** Secrets are stored encrypted in `group_vars/all/vault.yml`. Before running playbooks locally:
  1. Create a local vault password file (gitignored):
     ```bash
     echo "your-vault-password" > .vault_pass
     chmod 600 .vault_pass
     ```
  2. Add `vault_tailscale_auth_key` to `group_vars/all/vault.yml` and encrypt it inside the control container:
     ```bash
     make shell
     ansible-vault encrypt group_vars/all/vault.yml
     ```

## Usage

All Ansible commands run inside the pinned `ansible-control` Docker container (`python:3.12-slim-bookworm`, `ansible==14.7.0`) via the [`Makefile`](Makefile):

| Command | What it does |
|---|---|
| `make build` | Builds the `ansible-control` Docker image. |
| `make ping` | Verifies SSH connectivity and Python availability across inventory hosts. |
| `make check` | Runs `site.yml` in dry-run (`--check --diff`) mode without applying changes. |
| `make deploy` | Converges the target hosts by running `site.yml` (prompts for `sudo` password). |
| `make shell` | Opens an interactive shell inside the `ansible-control` container (useful for `ansible-vault`). |

## Roadmap

- [x] Single-node `k3s` control plane (`m75q-node1`) with hardened SSH, UFW, Docker, and Tailscale
- [x] Architecture-aware roles (`amd64` / `arm64`) and pinned control-node container
- [x] GitHub Actions CI (`yamllint`, `ansible-lint`, `--syntax-check`, `gitleaks`)
- [ ] Join Raspberry Pi 4 (`arm64`) as a `k3s_agents` worker node
- [ ] Deploy initial `k3s` workloads (e.g., internal SearXNG for Open WebUI, DevSecOps & observability stack)
- [ ] Replicate the same topology across cloud providers with Terraform

