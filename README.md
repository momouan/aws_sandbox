# aws_sandbox

Production-like AWS lab built with **Infrastructure as Code (IaC)**. **Terraform** provisions the cloud resources, **Ansible** bootstraps the hosts and Kubernetes, and **Helm** manages add-ons and application deployments.  
Default cluster topology: 1 control plane + 2 workers. Node counts are configurable.

---

## 🧭 Overview
This project provides a reproducible AWS environment for experimentation, testing, or training on production-like setups.

---

### 🧱 Stack
- **Terraform** — Infrastructure provisioning (VPC, networking, EC2 instances, security groups, etc.)
- **Ansible** — OS configuration, Kubernetes installation (via kubeadm), and cluster initialization.
- **Helm** — Deployment of Kubernetes add-ons and example workloads.

---

## ⚙️ Prerequisites
- An active AWS account with valid authentication (SSO or credentials).
- CLI tools:
  - Terraform ≥ **1.6**
  - Ansible ≥ **2.15**
  - kubectl
  - Helm ≥ **3.13**
- SSH key configured for the target EC2 instances (defaults to `~/.ssh/sandbox`).
- Network access to AWS APIs.

---

## 🔐 AWS Authentication (SSO)

This project relies on the standard AWS credential provider chain. No AWS credentials or profile names are hardcoded in the Terraform configuration.

### 1. Install AWS CLI v2

Install AWS CLI v2 on your local environment (Linux or WSL) by following the official AWS documentation:

- [Installing or updating the AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)

### 2. Configure AWS IAM Identity Center (SSO)

Follow the official AWS documentation to configure your SSO session:

- [Configuring the AWS CLI to use AWS IAM Identity Center](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-sso.html)

```bash
aws configure sso
```

Choose a profile name that suits your local environment.

### 3. Set your AWS profile

Export the AWS profile as an environment variable:

```bash
export AWS_PROFILE=<your-profile-name>
```

For persistent configuration on Bash (optional):

```bash
echo 'export AWS_PROFILE=<your-profile-name>' >> ~/.bashrc
source ~/.bashrc
```

### 4. Authenticate and verify your session

```bash
aws sso login
aws sts get-caller-identity
```

Make sure the returned AWS account matches your intended target account before provisioning or destroying infrastructure.

Terraform will automatically use the configured AWS authentication.

If your SSO session expires, run `aws sso login` again.

---

## 🧩 Cluster Topology

| Role            | Default Count | Notes                                         |
|-----------------|----------------|-----------------------------------------------|
| Control plane   | 1              | Deployed via Terraform + Ansible              |
| Worker nodes    | 2              | Scalable using `worker_count` Terraform var   |

Adjust topology by updating the Terraform variable `worker_count`.

---

## 🧾 Configuration

To disable SSH host key checking globally, edit your Ansible configuration:

```bash
sudo nano /etc/ansible/ansible.cfg
```
Add the following:
```ini
[defaults]
host_key_checking = False
```

---

## 🚀 Usage

### 1. Provision the infrastructure
Run Terraform tasks (`init`, `fmt`, `validate`, `apply`) to create the AWS environment:

```bash
make up
```

### 2. Configure and install the Kubernetes cluster
Run all Ansible playbooks to bootstrap the nodes, initialize Kubernetes, and install Helm add-ons:

```bash
make install
```

### 3. Destroy the infrastructure
Tear down everything that Terraform created:

```bash
make nuke
```

---

## 👤 Author
Maintained by **Mouad** — DevOps / SRE experimenting with AWS, Kubernetes, and IaC automation.
