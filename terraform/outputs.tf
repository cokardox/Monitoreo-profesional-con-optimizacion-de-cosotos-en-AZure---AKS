output "subscription_id" {
  value = var.subscription_id
}

output "resource_group_name" {
  value = azurerm_resource_group.lab.name
}

output "disk_name" {
  value = azurerm_managed_disk.kuma_data_disk.name
}