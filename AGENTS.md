# azure-infra-terraform

Terraform code of the Azure infrastructure of an Azure training: network, a Python track, a Java/Angular track (managed services or AKS), monitoring, and what the cohort shares. Java/Angular apps: `../azure-quiz-backend` and `../azure-quiz-frontend`. `../azure-infra-cli` creates similar resources with scripts.

## Language

- Everything in Git is in English: commit messages, code, identifiers, comments, docs.
- Conventional commits, small (`feat:`, `fix:`, `ci:`, `docs:`, `chore:`, `refactor:`), and signed.
- `main` is protected: work on a branch and open a pull request. Never commit, push or merge unless asked.
- Never add a `Co-Authored-By` trailer, a "Generated with" line or a session link to commits or pull requests.

## Stack

- Terraform 1.9 or later, `azurerm` provider. Its major version differs between directories: look at `providers.tf` before using an argument.
- HCP Terraform stores the state (organization `alderic-hoarau`, workspaces in local execution mode) and the private modules.
- GitHub Actions deploys with OIDC. tflint, Checkov, gitleaks and SonarCloud check the code.

## Commands

- `./scripts/init.sh`: installs the pre-commit hook, once per clone.
- `./scripts/validate-all.sh`: `fmt`, `init -backend=false` and `validate` in every directory. Needs `terraform login`, but neither Azure nor the state.
- `terraform fmt -check -recursive` and `tflint --recursive`: what CI also runs.
- `plan`, `apply` and `destroy` go through the `deploy-terraform.yml` workflow. Never run `apply`, `destroy`, a `terraform state` command that writes, or a deployment workflow unless asked: the resources are real, billed, and some are shared by a whole cohort.
- The required `automation_only` variable blocks local plans on purpose: do not give it a default.

## Architecture

One directory is one state, applied and destroyed on its own.

```text
terraform-core/              network, shared Storage Account, CI identity of the app repos: applied first
terraform-python/            Python track: App Service, Function App, container, observability
terraform-managed-services/  Java/Angular track: PostgreSQL, Redis, Key Vault, Web App, Static Web App
terraform-aks-app/           Java/Angular track on AKS: container registry and its roles
terraform-prometheus/        Prometheus VM and managed Grafana, optional and expensive
terraform-runner/            self-hosted GitHub Actions runner, owner only, prod only
terraform-shared-plan/       App Service Plan of the cohort, trainer only
terraform-shared-aks/        AKS clusters of the cohort, trainer only
scripts/                     local setup, AKS bootstrap, secrets of the app repos
```

- The learner directories read `terraform-core` with `terraform_remote_state`. Shared resources are looked up by name with a `data` source.
- The Resource Groups are created by the trainer: always a `data` source, never a resource.
- `nonprod` and `prod` are two Azure subscriptions with separate workspaces. `backend.tf` names the `nonprod` one; the workflow switches to the `prod` one.

## Rules of each part

The rules above and below are for the whole project. Before changing one of these parts, also read its file: GitHub Copilot adds it by itself, from its `applyTo`, and `CLAUDE.md` imports them all.

- `.github/instructions/terraform.instructions.md`: the Terraform code.
- `.github/instructions/workflows.instructions.md`: GitHub Actions, Dependabot, mirrors, scripts.
- `.github/instructions/docs.instructions.md`: the READMEs and their generated tables.

A rule is written once: here when it concerns everything, otherwise in the file of its part. `.github/copilot-instructions.md` only sends there the versions of Copilot that do not read this file.

## Security

- This repository is public. No secret, key, state file, plan file or personal data in Git, in a log or in an error.
- A generated password or key goes to Key Vault. An output that holds one is `sensitive = true`.
- Azure login is by OIDC, without a client secret.
- A security alert (Checkov, SonarCloud) is fixed or explained. Never hide one without asking.

## Before publishing

1. Run `./scripts/validate-all.sh`, or the same commands in the directories that changed.
2. Read the whole diff: no secret, no leftover, generated tables up to date.
3. Say what the change creates, replaces or destroys, and in which order the directories must be applied.
4. Say what was not tested: `validate` does not talk to Azure, and only an apply proves that roles and names are accepted.
