# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.2.0] - 2026-12-11

### Added

- AWS CLI and SSO configuration documentation for Linux and WSL.
- AWS authentication and session verification Makefile targets.
- `.gitignore` to exclude Terraform state files, generated files, local configurations and sensitive data.
- `CHANGELOG.md` to track project changes.

### Changed

- AWS authentication now relies on the standard `AWS_PROFILE` environment variable.
- Makefile project paths are dynamically resolved.
- Ansible connection parameters are configurable through Makefile variables.
- Improved Makefile execution sequencing.

### Removed

- Hardcoded `sandbox-sso` AWS profile.
- Hardcoded project workspace path.
- Redundant Terraform validation during infrastructure provisioning.

## [0.1.0]

### Added

- AWS infrastructure provisioning using Terraform.
- Kubernetes cluster with one control plane and two worker nodes.
- Automated Kubernetes installation and configuration using Ansible.
- Container runtime and Kubernetes prerequisites installation.
- Makefile targets for infrastructure provisioning, cluster installation and destruction.
- Initial project documentation.