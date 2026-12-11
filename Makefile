.DEFAULT_GOAL := help
.NOTPARALLEL:

# ---------- config ----------
ROOT      := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
TF_DIR    := $(ROOT)
ANS_DIR   := $(ROOT)/ansible
ANS_INV   := $(ROOT)/inventory.ini
ANS_USER  ?= ubuntu
ANS_SSH   ?= $(HOME)/.ssh/sandbox
ANSFLAGS  ?=

# ---------- aws ----------
.PHONY: aws-login aws-check
aws-login:
	@aws sso login

aws-check:
	@echo "Checking AWS authentication..."
	@aws sts get-caller-identity

# ---------- terraform ----------
.PHONY: tf-init tf-fmt tf-validate tf-plan tf-apply tf-outputs tf-destroy
tf-init:
	@terraform -chdir=$(TF_DIR) init -input=false

tf-fmt:
	@terraform -chdir=$(TF_DIR) fmt -recursive

tf-validate:
	@terraform -chdir=$(TF_DIR) validate

tf-plan: tf-validate
	@terraform -chdir=$(TF_DIR) plan

tf-apply: tf-validate
	@terraform -chdir=$(TF_DIR) apply -auto-approve

tf-outputs:
	@terraform -chdir=$(TF_DIR) output

tf-destroy:
	@terraform -chdir=$(TF_DIR) destroy -auto-approve

# ---------- ansible ----------
.PHONY: ping bootstrap kubeadm helm ansible-all
ping:
	@ANSIBLE_HOST_KEY_CHECKING=False \
	ansible -i $(ANS_INV) all -m ping -u $(ANS_USER) --private-key $(ANS_SSH)

bootstrap:
	@ANSIBLE_HOST_KEY_CHECKING=False \
	ansible-playbook -i $(ANS_INV) $(ANS_DIR)/bootstrap.yml -u $(ANS_USER) --private-key $(ANS_SSH) $(ANSFLAGS)

kubeadm:
	@ANSIBLE_HOST_KEY_CHECKING=False \
	ansible-playbook -i $(ANS_INV) $(ANS_DIR)/kubeadm.yml -u $(ANS_USER) --private-key $(ANS_SSH) $(ANSFLAGS)

helm:
	@ANSIBLE_HOST_KEY_CHECKING=False \
	ansible-playbook -i $(ANS_INV) $(ANS_DIR)/helm.yml -u $(ANS_USER) --private-key $(ANS_SSH) $(ANSFLAGS)

ansible-all:
	@$(MAKE) bootstrap
	@$(MAKE) kubeadm
	@$(MAKE) helm

# ---------- orchestration ----------
.PHONY: up install nuke
up: aws-check
	@$(MAKE) tf-init
	@$(MAKE) tf-fmt
	@$(MAKE) tf-apply

install:
	@$(MAKE) ansible-all

nuke: aws-check
	@$(MAKE) tf-destroy

# ---------- help ----------
.PHONY: help
help:
	@echo "AWS Sandbox - Available commands:"
	@echo ""
	@echo "AWS:"
	@echo "  make aws-login    Authenticate using AWS SSO"
	@echo "  make aws-check    Verify AWS authentication"
	@echo ""
	@echo "Terraform:"
	@echo "  make tf-init      Initialize Terraform"
	@echo "  make tf-fmt       Format Terraform files"
	@echo "  make tf-validate  Validate Terraform configuration"
	@echo "  make tf-plan      Preview infrastructure changes"
	@echo "  make tf-apply     Apply infrastructure changes"
	@echo "  make tf-outputs   Display Terraform outputs"
	@echo "  make tf-destroy   Destroy infrastructure"
	@echo ""
	@echo "Ansible:"
	@echo "  make ping         Check SSH connectivity"
	@echo "  make bootstrap    Install system prerequisites"
	@echo "  make kubeadm      Configure Kubernetes cluster"
	@echo "  make helm         Run Helm setup playbook"
	@echo "  make ansible-all  Run all Ansible playbooks"
	@echo ""
	@echo "Orchestration:"
	@echo "  make up           Provision AWS infrastructure"
	@echo "  make install      Install Kubernetes and dependencies"
	@echo "  make nuke         Destroy AWS infrastructure"
