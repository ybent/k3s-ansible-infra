IMAGE := ansible-control
DOCKER_RUN := docker run --rm -it \
	-v "$(CURDIR):/ansible" \
	-v "$(HOME)/.ssh:/root/.ssh:ro" \
	$(IMAGE)

.PHONY: build ping check deploy shell
build:
	docker build -t $(IMAGE) .
ping:
	$(DOCKER_RUN) ansible all -m ping -i inventory/hosts.yml
check:
	$(DOCKER_RUN) ansible-playbook site.yml -K --check --diff
deploy:
	$(DOCKER_RUN) ansible-playbook site.yml -K
shell:
	$(DOCKER_RUN) bash
