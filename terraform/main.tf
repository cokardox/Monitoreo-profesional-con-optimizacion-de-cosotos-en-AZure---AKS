terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
  client_id       = var.client_id
  client_secret   = var.client_secret
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

# Crear el disco persistente de 4GB
resource "azurerm_managed_disk" "kuma_data_disk" {
  name                 = "kuma-persistent-disk"
  # CORRECCIÓN: Cambiado 'rg' por 'lab' para que coincida con la línea 17
  location             = azurerm_resource_group.lab.location
  resource_group_name  = azurerm_resource_group.lab.name
  storage_account_type = "StandardSSD_LRS" 
  create_option        = "Empty"
  disk_size_gb         = 4

# AGREGAR ESTO: Fuerza al disco a estar en la Zona 1
  zone = "3"

  lifecycle {
    prevent_destroy = false    #  cambiar a true para evitar destrucción accidental
  }
}

output "persistent_disk_id" {
  value = azurerm_managed_disk.kuma_data_disk.id
}

# OPCIÓN 3: Generación automática de variables para Ansible
resource "local_file" "ansible_vars" {
  content  = <<-EOT
    sub_id: "${var.subscription_id}"
    rg_name: "${azurerm_resource_group.lab.name}"
    disk_name: "${azurerm_managed_disk.kuma_data_disk.name}"
    zone: "${azurerm_resource_group.lab.location}-${azurerm_managed_disk.kuma_data_disk.zone}"
  EOT
  filename = "${path.module}/../ansible/vars.yml"
}