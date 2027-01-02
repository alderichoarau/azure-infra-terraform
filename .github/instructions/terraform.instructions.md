---
description: Terraform code of every directory
applyTo: "terraform-*/**"
---

# Terraform

## Layout

- `backend.tf`, `providers.tf`, `variables.tf`, `outputs.tf`, `main.tf` for the locals and data sources, then one file per subject (`database.tf`, `keyvault.tf`).
- A resource goes in the directory of the track that uses it, not in `terraform-core`, unless several tracks need it.
- No dependency between two tracks: each can be created or destroyed alone. A new one on `terraform-core` goes through its outputs.
- A new directory is added to the lists of `ci.yml`, both deploy workflows, `validate-all.sh`, `bitbucket-pipelines.yml`, `.gitlab/ci/validate.yml` and `dependabot.yml`, and to the README.
- The `app.terraform.io/alderic-hoarau/*` modules each have their own repository: a fix there is published as a new version, not copied here.

## Names and tags

- Names end in `-tf`, or `tf` without hyphens, and are built from `local.resource_suffix`, or `local.resource_suffix_compact` when limited to 24 characters, in the directories that define them. Renaming a resource destroys it.
- Every resource that accepts tags has `tags = local.tags`, which holds `managed_by = "terraform"`. The app repos find some resources by tag: do not change those tags without changing the workflows over there.

## Variables

- Each variable and output has a type (variables) and a description. `environment` only accepts `nonprod` or `prod`.
- A name specific to the cohort (`shared_rg_name`, `cohort`) has no default: the workflow gives it.
- A new variable without a default must be passed as `TF_VAR_*` by `ci.yml` and both deploy workflows.

## Roles

- The narrowest role on the narrowest scope: a resource rather than the Resource Group. No Contributor or Owner for an application, a CI or a runbook: use a built-in role that covers just the need, otherwise a custom role.
- Managed identities rather than keys. When a key cannot be avoided, it goes to Key Vault.
- Moving a role from one directory to another: grant the new one before removing the old one, and write the apply order in the pull request.

## Network

- Subnets are in `10.0.0.0/16`, one per use, since a delegated subnet only accepts one service. Look for the ranges already taken in every directory before adding one.
- On one NSG, either inline `security_rule` blocks or `azurerm_network_security_rule` resources, never both.
- SSH is only open to the address given in a variable, never to `0.0.0.0/0`.
