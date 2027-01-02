---
description: GitHub Actions, Dependabot, GitLab and Bitbucket mirrors, scripts
applyTo: ".github/workflows/**,.github/dependabot.yml,.gitlab-ci.yml,.gitlab/**,bitbucket-pipelines.yml,scripts/**,.pre-commit-config.yaml"
---

# Workflows and scripts

## GitHub Actions

- Every step has a name saying what it does, and each file starts with a comment saying why it exists.
- Actions are pinned by version tag (`@v7`), not by commit SHA. Dependabot updates them every week.
- Azure login goes through `alderichoarau/gha-azure-login`, never `azure/login` directly, and Terraform is installed by `alderichoarau/gha-setup-terraform`. A fix there is published as a new version, not copied here.
- Least `permissions`. `id-token: write` only for a job that logs in to Azure.
- Never put an input, a secret, a branch name or a title directly in a `run:`: pass it through `env:` and quote it (script injection, reported by Sonar). Some older lines still do it with inputs limited to a list of choices: do not copy them.
- `deploy-terraform.yml` and `deploy-terraform-self-hosted.yml` do the same thing: change both together.
- Variables are passed as `TF_VAR_*`, which Terraform ignores in the directories that do not declare them.
- Directories run one after the other, in dependency order, since some read the state of others. Destroying goes the other way round.
- `actionlint` must report nothing.

## Dependabot

An `azurerm` major version is for a human: read its upgrade guide, look for what the directory uses of it, and ask for a plan before merging. Do not approve or merge unless asked.

## Mirrors

GitLab and Bitbucket are read-only copies pushed by the `mirror-*.yml` workflows. Their pipelines only check the code: no Azure access, no deployment there.

## Scripts

- `set -euo pipefail`, `[[ ]]` for tests, quotes around every variable. ShellCheck must report nothing.
- Each script starts with a comment: what it does, who runs it, what it needs. It can be run again safely.
- `bootstrap-aks-namespace` and `setup-cert-manager` exist as a script and as a workflow: change both together.
