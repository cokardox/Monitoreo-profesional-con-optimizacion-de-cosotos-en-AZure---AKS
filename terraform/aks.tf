resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  dns_prefix          = "devopslab"

  default_node_pool {
    name       = "default"
    node_count = 1
    vm_size    = "Standard_B2s_v2"

  # AGREGAR ESTO: Alinea el nodo con la zona del disco
    zones = ["3"]

  }

  identity {
    type = "SystemAssigned"
  }
}

