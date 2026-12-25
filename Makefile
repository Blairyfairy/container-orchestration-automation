IMAGE ?= container-automation
TAG ?= 1.0

.PHONY: build run inspect failure ansible ansible-check k8s watchtower

build:
	docker build -t $(IMAGE):$(TAG) ./docker

run:
	docker run -d --name $(IMAGE) -p 8080:8080 $(IMAGE):$(TAG)

inspect:
	./scripts/container-inspect.sh $(IMAGE)

failure:
	./scripts/failure-analysis.sh

ansible:
	ansible-playbook -i ansible/inventory.ini ansible/site.yml

ansible-check:
	ansible-playbook -i ansible/inventory.ini ansible/site.yml --check --diff

k8s:
	kubectl apply -f kubernetes/

watchtower:
	docker compose -f watchtower/docker-compose.yml up -d
