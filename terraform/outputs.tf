output "resource_group" {
  value = azurerm_resource_group.main.name
}

output "acr_login_server" {
  value = azurerm_container_registry.main.login_server
}

output "aks_cluster_name" {
  value = azurerm_kubernetes_cluster.main.name
}

output "keyvault_uri" {
  value     = azurerm_key_vault.main.vault_uri
  sensitive = true
}

output "github_oidc_client_id" {
  value       = azuread_application.github_oidc.client_id
  description = "Set as AZURE_CLIENT_ID in GitHub Actions secrets"
}

output "tenant_id" {
  value       = data.azurerm_client_config.current.tenant_id
  description = "Set as AZURE_TENANT_ID in GitHub Actions secrets"
}

output "subscription_id" {
  value       = data.azurerm_subscription.current.subscription_id
  description = "Set as AZURE_SUBSCRIPTION_ID in GitHub Actions secrets"
}
