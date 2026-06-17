# convenience wrappers so I don't have to remember the -backend-config dance
# usage: make plan ENV=dev

ENV ?= dev
DIR = environments/$(ENV)

.PHONY: init plan apply fmt validate destroy

init:
	cd $(DIR) && terraform init -backend-config=../../backend.hcl

plan:
	cd $(DIR) && terraform plan

apply:
	cd $(DIR) && terraform apply

fmt:
	terraform fmt -recursive

validate:
	cd $(DIR) && terraform init -backend=false && terraform validate

destroy:
	cd $(DIR) && terraform destroy
