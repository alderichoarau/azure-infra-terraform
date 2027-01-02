# ──────────────────────────────────────────────────────────────────────────────
# ci-app-deploy-roles.tf — what the app repos' CI (ci_app_deploy, ../terraform-core)
# may do on this track's resources. Its Key Vault role lives in keyvault.tf.
#
# One role per deployment step, scoped to the one resource that step touches,
# rather than Contributor on the whole Resource Group: a compromised app
# workflow can redeploy the app, not delete Postgres or read every key.
# ──────────────────────────────────────────────────────────────────────────────

# azure-quiz-backend/asp-deploy.yml — `az webapp deploy`.
resource "azurerm_role_assignment" "ci_app_deploy_java_app" {
  scope                = azurerm_linux_web_app.java_app.id
  role_definition_name = "Website Contributor"
  principal_id         = data.terraform_remote_state.core.outputs.ci_app_deploy_principal_id
}

# azure-quiz-frontend/swa-deploy.yml — `az staticwebapp secrets list`. No
# built-in role covers Static Web Apps (Website Contributor stops at
# Microsoft.Web/sites), hence a custom one. Role names are unique per Entra
# tenant, hence the suffix.
resource "azurerm_role_definition" "swa_deployer" {
  name        = "Static Web App Deployer (${local.resource_suffix})"
  scope       = data.azurerm_resource_group.rg.id
  description = "Read a Static Web App and its deployment token."

  permissions {
    actions = [
      "Microsoft.Web/staticSites/read",
      "Microsoft.Web/staticSites/listsecrets/action",
    ]
  }

  assignable_scopes = [data.azurerm_resource_group.rg.id]
}

resource "azurerm_role_assignment" "ci_app_deploy_static_web_app" {
  scope              = azurerm_static_web_app.angular_frontend.id
  role_definition_id = azurerm_role_definition.swa_deployer.role_definition_resource_id
  principal_id       = data.terraform_remote_state.core.outputs.ci_app_deploy_principal_id
}

# azure-quiz-backend/aks-deploy.yml — user delegation SAS on java-uploads. Two
# roles: the delegation key is issued at the account level, and the SAS can
# never do more than the identity that signed it can do on the container.
resource "azurerm_role_assignment" "ci_app_deploy_blob_delegator" {
  scope                = data.terraform_remote_state.core.outputs.storage_account_id
  role_definition_name = "Storage Blob Delegator"
  principal_id         = data.terraform_remote_state.core.outputs.ci_app_deploy_principal_id
}

resource "azurerm_role_assignment" "ci_app_deploy_java_uploads" {
  scope                = "${data.terraform_remote_state.core.outputs.storage_account_id}/blobServices/default/containers/${azurerm_storage_container.java_uploads.name}"
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.terraform_remote_state.core.outputs.ci_app_deploy_principal_id
}
